const durum=document.querySelector('#durum'), izin=()=>yetkiliMi('Resepsiyon','Yonetici');
const para=v=>v==null?'—':Number(v).toLocaleString('tr-TR',{style:'currency',currency:'TRY'});
function satir(tbody,hucreler) {
    const tr=document.createElement('tr');
    hucreler.forEach(v=>{const td=document.createElement('td');if(v instanceof Node)td.append(v);else td.textContent=v??'—';tr.append(td);});
    tbody.append(tr);
}
function bos(tbody,n,metin='Kayıt bulunamadı.') {const tr=document.createElement('tr'),td=document.createElement('td');td.colSpan=n;td.textContent=metin;tr.append(td);tbody.append(tr);}
function buton(metin,fn) { const b=document.createElement('button');b.type='button';b.textContent=metin;b.onclick=fn;return b; }
function alan(form,isim,deger) {document.querySelector('#'+form).elements[isim].value=deger;}
function misafir(k){const m=k.rezervasyon?.misafir;return [m?.ad,m?.soyad].filter(Boolean).join(' ');}
async function yenile(){
    if(!izin())return;
    try{
        const [gunluk,konaklamalar,hizmetler,odemeler]=await Promise.all([apiIstek('/viewler/bugun-giris-cikis'),apiIstek('/konaklamalar'),apiIstek('/ek-hizmetler'),apiIstek('/odemeler')]);
        const g=document.querySelector('#gunluk');g.replaceChildren();
        gunluk.forEach(r=>satir(g,[r.RezervasyonID,[r.Ad,r.Soyad].join(' '),r.OdaNumarasi,new Date(r.GirisTarihi).toLocaleDateString('tr-TR',{timeZone:'Europe/Istanbul'}),new Date(r.CikisTarihi).toLocaleDateString('tr-TR',{timeZone:'Europe/Istanbul'}),r.Durum,r.Islem==='Bugün Giriş'&&r.Durum==='Onayli'?buton('Check-in',()=>{alan('checkin','rezervasyonId',r.RezervasyonID);document.querySelector('#checkin').scrollIntoView({behavior:'smooth'});}):r.Islem]));
        if(!gunluk.length)bos(g,7);
        const liste = document.querySelector('#bekleyenler');
liste.replaceChildren();

const bugun = new Intl.DateTimeFormat('sv-SE', {
    timeZone: 'Europe/Istanbul'
}).format(new Date());

const kayitlar = await apiIstek('/rezervasyonlar');
const bekleyenler = kayitlar.filter(r =>
    r.durum === 'Beklemede' && r.cikisTarihi > bugun
);

if (!bekleyenler.length)
    bos(liste, 6, 'Onay bekleyen rezervasyon yok.');

for (const r of bekleyenler) {
    const id = r.rezervasyonId;

    const onay = buton('Onayla', async () => {
        if (!confirm('Rezervasyon #' + id + ' onaylansın mı?')) return;

        onay.disabled = true;
        try {
            await apiIstek('/rezervasyonlar/' + id + '/onayla', {
                method: 'PUT'
            });
            panelMesaj(durum, 'Rezervasyon #' + id + ' onaylandı.', 'success');
            await yenile();
        } catch (h) {
            onay.disabled = false;
            panelMesaj(durum, hataMetni(h), 'error');
        }
    });

    satir(liste, [
        id, misafir({rezervasyon: r}), r.oda?.odaNumarasi,
        r.girisTarihi, r.cikisTarihi, onay
    ]);
}
        const a=document.querySelector('#aktif');a.replaceChildren();
        const aktif=konaklamalar.filter(k=>k.gercekGiris&&!k.gercekCikis);
        aktif.forEach(k=>satir(a,[k.konaklamaId,misafir(k),k.rezervasyon?.oda?.odaNumarasi,k.gercekGiris,buton('İşlem Seç',()=>{alan('hizmet','konaklamaId',k.konaklamaId);alan('checkout','konaklamaId',k.konaklamaId);document.querySelector('#hizmet').scrollIntoView({behavior:'smooth'});})]));
        if(!aktif.length)bos(a,5);
        const secim=document.querySelector('#hizmet select'),eski=secim.value;secim.replaceChildren(new Option('Seçiniz',''));hizmetler.forEach(h=>secim.add(new Option(h.hizmetAdi+' · '+para(h.birimFiyat),h.ekHizmetId)));secim.value=eski;
        const o=document.querySelector('#odemeler');o.replaceChildren();odemeler.forEach(p=>satir(o,[p.odemeId,p.konaklama?.konaklamaId,para(p.tutar),p.odemeTuru,p.tarih]));if(!odemeler.length)bos(o,5);
        const odalar = await apiIstek('/viewler/oda-durum-son-temizlik');
const odaSec = document.querySelector('#temizlik select');
const temizlenecekler = odalar.filter(oda => oda.Durum === 'Temizlikte');

odaSec.replaceChildren(new Option(
    temizlenecekler.length ? 'Oda seçin' : 'Temizlikte oda yok', ''
));

for (const oda of temizlenecekler) {
    odaSec.add(new Option(oda.OdaNumarasi, oda.OdaID));
}
    }catch(h){panelMesaj(durum,hataMetni(h),'error');}
}
async function islem(form,fn,mesaj){
    if(!izin())return;
    const btn=form.querySelector('button[type=submit]')||form.querySelector('button:not([type])');btn.disabled=true;
    try{await fn(Object.fromEntries(new FormData(form)));panelMesaj(durum,mesaj,'success');await yenile();}
    catch(h){panelMesaj(durum,hataMetni(h),'error');}
    finally{btn.disabled=false;durum.scrollIntoView({behavior:'smooth',block:'nearest'});}
}
document.querySelector('#yenile').onclick=yenile;
document.querySelector('#checkin').onsubmit=e=>{e.preventDefault();islem(e.target,v=>apiIstek('/konaklamalar/giris?'+new URLSearchParams(v),{method:'POST'}),'Check-in tamamlandı.');};
document.querySelector('#hizmet').onsubmit=e=>{e.preventDefault();islem(e.target,v=>apiIstek('/konaklama-hizmetleri',{method:'POST',body:JSON.stringify({konaklama:{konaklamaId:+v.konaklamaId},ekHizmet:{ekHizmetId:+v.ekHizmetId},adet:+v.adet})}),'Ek hizmet eklendi.');};
function sonucGoster(veri){const hedef=document.querySelector('#tutar');hedef.replaceChildren();Object.entries(veri||{}).forEach(([k,v])=>{const d=document.createElement('div');d.className='metric';const s=document.createElement('span'),b=document.createElement('strong');s.textContent=k;b.textContent=/tutar|fiyat/i.test(k)?para(v):v??'—';d.append(b,s);hedef.append(d);});}
document.querySelector('#hesapla').onclick=async()=>{const input=document.querySelector('#checkout').elements.konaklamaId;if(!izin()||!input.reportValidity())return;try{sonucGoster(await apiIstek('/prosedurler/toplam-tutar/'+input.value));}catch(h){panelMesaj(durum,hataMetni(h),'error');}};
document.querySelector('#checkout').onsubmit=e=>{e.preventDefault();if(!confirm('Çıkış ve ödeme kaydı oluşturulsun mu?'))return;islem(e.target,async v=>sonucGoster(await apiIstek('/konaklamalar/'+v.konaklamaId+'/cikis?'+new URLSearchParams({odemeTuru:v.odemeTuru}),{method:'POST'})),'Check-out ve ödeme tamamlandı.');};
if(izin())yenile();else{panelMesaj(durum,'Resepsiyon hesabıyla giriş yapmalısınız.','error');document.querySelectorAll('main button,main input,main select').forEach(e=>e.disabled=true);['gunluk','aktif','odemeler'].forEach((id,i)=>bos(document.getElementById(id),[7,5,5][i],'Giriş yapıldığında veriler gösterilecek.'));}
document.querySelector('#temizlik').onsubmit = e => {
    e.preventDefault();
    if (!confirm('Seçilen odanın temizliği tamamlandı mı?')) return;

    islem(e.target, v => apiIstek(
        '/temizlik-kayitlari/tamamla?' + new URLSearchParams(v),
        { method: 'POST' }
    ), 'Temizlik kaydedildi. Oda artık boş.');
};
