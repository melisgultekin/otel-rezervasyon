const izin=()=>yetkiliMi('Yonetici'),durum=document.querySelector('#durum'),form=document.querySelector('#kayitForm');
const tanimlar={
    'odalar':{ad:'Oda',cogul:'Odalar',id:'odaId',alan:[['odaNumarasi','Oda Numarası','text'],['kat','Kat','number'],['odaTipi','Oda Tipi','odaTipi'],['durum','Durum',['Bos','Dolu','Temizlikte','Bakimda']]]},
    'oda-tipleri':{ad:'Oda Tipi',cogul:'Oda Tipleri',id:'odaTipiId',alan:[['tipAdi','Tip Adı','text'],['kapasite','Kapasite','pozitif'],['temelFiyat','Temel Fiyat','para'],['aciklama','Açıklama','optional']]},
    'sezon-fiyatlari':{ad:'Sezon Fiyatı',cogul:'Sezon Fiyatları',id:'sezonFiyatiId',alan:[['odaTipi','Oda Tipi','odaTipi'],['baslangicTarihi','Başlangıç Tarihi','date'],['bitisTarihi','Bitiş Tarihi','date'],['gecelikFiyat','Gecelik Fiyat','para']]},
    'ek-hizmetler':{ad:'Ek Hizmet',cogul:'Ek Hizmetler',id:'ekHizmetId',alan:[['hizmetAdi','Hizmet Adı','text'],['birimFiyat','Birim Fiyat','para']]},
    'personeller':{ad:'Personel',cogul:'Personeller',id:'personelId',alan:[['ad','Ad','text'],['soyad','Soyad','text'],['gorev','Görev',['Resepsiyon','Kat Gorevlisi','Yonetici']],['iseGirisTarihi','İşe Giriş Tarihi','date']]}
};
let tur='odalar',duzenlenen=null,tipler=[],surum=0;
const para=v=>v==null?'—':Number(v).toLocaleString('tr-TR',{style:'currency',currency:'TRY'});
function alanDeger(kayit,k,t){if(t==='odaTipi')return kayit?.[k]?.odaTipiId??'';return kayit?.[k]??'';}
function formKur(kayit=null){
    const t=tanimlar[tur];duzenlenen=kayit?.[t.id]??null;
    document.querySelector('#formBaslik').textContent=t.ad+(duzenlenen!==null?' Düzenle':' Ekle');
    document.querySelector('#listeBaslik').textContent=t.cogul;
    document.querySelector('#vazgec').hidden=duzenlenen===null;
    const alanlar=document.querySelector('#alanlar');alanlar.replaceChildren();
    t.alan.forEach(([k,ad,tip])=>{
        const l=document.createElement('label');l.textContent=ad;let i;
        if(Array.isArray(tip)||tip==='odaTipi'){i=document.createElement('select');if(tip==='odaTipi'){i.add(new Option('Seçiniz',''));tipler.forEach(x=>i.add(new Option(x.tipAdi,x.odaTipiId)));}else tip.forEach(x=>i.add(new Option(x,x)));}
        else{i=document.createElement('input');i.type=['pozitif','para','number'].includes(tip)?'number':tip==='optional'?'text':tip;if(tip==='pozitif')i.min=1;if(tip==='para'){i.min=0;i.step='0.01';}}
        i.required=tip!=='optional';i.name=k;i.disabled=!izin();
        if(kayit)i.value=alanDeger(kayit,k,tip);
        l.append(i);alanlar.append(l);
    });
    document.querySelector('#kaydet').disabled=!izin();
}
function tabloKur(veri,mesaj){
    const t=tanimlar[tur],bas=document.querySelector('#tabloBaslik'),icerik=document.querySelector('#tabloIcerik');bas.replaceChildren();icerik.replaceChildren();
    const tr=document.createElement('tr');['ID',...t.alan.map(a=>a[1]),'İşlem'].forEach(x=>{const th=document.createElement('th');th.textContent=x;tr.append(th);});bas.append(tr);
    if(!veri.length){const r=document.createElement('tr'),td=document.createElement('td');td.colSpan=t.alan.length+2;td.textContent=mesaj||'Kayıt bulunamadı.';r.append(td);icerik.append(r);return;}
    veri.forEach(kayit=>{const r=document.createElement('tr');[kayit[t.id],...t.alan.map(([k,ad,tip])=>tip==='odaTipi'?kayit[k]?.tipAdi:tip==='para'?para(kayit[k]):kayit[k])].forEach(v=>{const td=document.createElement('td');td.textContent=v??'—';r.append(td);});const td=document.createElement('td');const edit=document.createElement('button'),sil=document.createElement('button');edit.type=sil.type='button';edit.textContent='Düzenle';edit.className='secondary';sil.textContent='Sil';sil.className='danger';edit.onclick=()=>{formKur(kayit);form.scrollIntoView({behavior:'smooth'});};sil.onclick=async()=>{if(!confirm(t.ad+' silinsin mi?'))return;sil.disabled=true;try{await apiIstek('/'+tur+'/'+kayit[t.id],{method:'DELETE'});panelMesaj(durum,'Kayıt silindi.','success');await yukle(tur);}catch(h){panelMesaj(durum,hataMetni(h),'error');}finally{sil.disabled=false;}};td.append(edit,sil);r.append(td);icerik.append(r);});
}
async function yukle(yeni){
    const s=++surum;tur=yeni;document.querySelectorAll('#sekme button').forEach(b=>b.classList.toggle('active',b.dataset.tur===tur));
    document.querySelector('#yonetim').hidden=tur==='rapor';document.querySelector('#rapor').hidden=tur!=='rapor';
    if(tur==='rapor')return;
    formKur();tabloKur([],izin()?'Yükleniyor…':'Yönetici hesabıyla giriş yapılmalıdır.');
    if(!izin())return;
    try{const [veri,tips]=await Promise.all([apiIstek('/'+yeni),['odalar','sezon-fiyatlari'].includes(yeni)?apiIstek('/oda-tipleri'):Promise.resolve([])]);if(s!==surum)return;tipler=tips;formKur();tabloKur(veri);}
    catch(h){if(s!==surum)return;tabloKur([],'Veriler alınamadı.');panelMesaj(durum,hataMetni(h),'error');}
}
document.querySelectorAll('#sekme button').forEach(b=>b.onclick=()=>yukle(b.dataset.tur));
document.querySelector('#vazgec').onclick=()=>formKur();
form.onsubmit=async e=>{
    e.preventDefault();if(!izin())return;
    const secim=tur,t=tanimlar[tur],veri={};const raw=Object.fromEntries(new FormData(form));
    t.alan.forEach(([k,ad,tip])=>veri[k]=tip==='odaTipi'?{odaTipiId:+raw[k]}:['number','para','pozitif'].includes(tip)?+raw[k]:raw[k]);
    if(secim==='sezon-fiyatlari'&&veri.bitisTarihi<veri.baslangicTarihi){panelMesaj(durum,'Tarih aralığı geçersiz.','error');return;}
    const btn=document.querySelector('#kaydet');btn.disabled=true;
    try{await apiIstek('/'+secim+(duzenlenen!==null?'/'+duzenlenen:''),{method:duzenlenen!==null?'PUT':'POST',body:JSON.stringify(veri)});panelMesaj(durum,'Kayıt başarıyla kaydedildi.','success');if(tur===secim)await yukle(secim);}catch(h){panelMesaj(durum,hataMetni(h),'error');}finally{btn.disabled=!izin();}
};
const raporForm=document.querySelector('#raporForm');
const aylar=['Ocak','Şubat','Mart','Nisan','Mayıs','Haziran','Temmuz','Ağustos','Eylül','Ekim','Kasım','Aralık'];aylar.forEach((a,i)=>raporForm.elements.ay.add(new Option(a,i+1)));
const simdi=new Date();raporForm.elements.yil.value=simdi.getFullYear();raporForm.elements.ay.value=simdi.getMonth()+1;
raporForm.onsubmit=async e=>{
    e.preventDefault();if(!izin())return;const btn=raporForm.querySelector('button');btn.disabled=true;
    try{const r=await apiIstek('/prosedurler/aylik-rapor?'+new URLSearchParams(new FormData(raporForm)));const div=document.querySelector('#raporSonuclari');div.replaceChildren();[['ToplamOda','Toplam oda'],['GunSayisi','Ayın gün sayısı'],['DoluGeceSayisi','Dolu gece'],['DolulukOrani','Doluluk oranı'],['ToplamGelir','Toplam gelir']].forEach(([k,l])=>{const d=document.createElement('div');d.className='metric';const b=document.createElement('strong'),s=document.createElement('span');b.textContent=r[k]==null?'—':k==='ToplamGelir'?para(r[k]):k==='DolulukOrani'?'%'+r[k]:r[k];s.textContent=l;d.append(b,s);div.append(d);});}
    catch(h){panelMesaj(durum,hataMetni(h),'error');}finally{btn.disabled=!izin();}
};
if(!izin()){panelMesaj(durum,'Yönetici hesabıyla giriş yapmalısınız.','error');raporForm.querySelectorAll('input,select,button').forEach(x=>x.disabled=true);}
yukle('odalar');
