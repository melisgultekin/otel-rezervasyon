const durum=document.querySelector('#durum'),liste=document.querySelector('#rezListe');
let rezervasyonlar=[],filtre='hepsi';
const durumAdlari={Beklemede:'Onay Bekliyor',Onayli:'Onaylı',Tamamlandi:'Tamamlandı',Iptal:'İptal Edildi'};
function elem(tag,cls,txt){const el=document.createElement(tag);if(cls)el.className=cls;if(txt!=null)el.textContent=txt;return el;}
function goster(){
    const secilen=rezervasyonlar.filter(r=>filtre==='hepsi'||(filtre==='aktif'&&['Beklemede','Onayli'].includes(r.durum))||(filtre==='gecmis'&&r.durum==='Tamamlandi')||(filtre==='iptal'&&r.durum==='Iptal'));
    liste.replaceChildren();
    if(!secilen.length){liste.append(elem('div','rez-bos','Bu kategoride rezervasyon bulunamadı.'));return;}
    secilen.forEach(r=>{
        const kart=elem('article','misafir-kart rez-satir'),img=elem('img'),bilgi=elem('div');
        img.src=misafirFoto(r.oda?.odaTipi?.tipAdi);img.alt='Oda temsili görseli';
        bilgi.append(elem('span','rez-durum '+(r.durum==='Iptal'?'iptal':r.durum==='Beklemede'?'beklemede':''),durumAdlari[r.durum]||r.durum),elem('h2','', (r.oda?.odaTipi?.tipAdi||'Oda')+' · '+(r.oda?.odaNumarasi||'—')),elem('p','','Rezervasyon #'+r.rezervasyonId+' · '+misafirTarih(r.girisTarihi)+' – '+misafirTarih(r.cikisTarihi)),elem('p','',r.kisiSayisi+' kişi'));
        kart.append(img,bilgi);
        if(['Beklemede','Onayli'].includes(r.durum)){
            const buton=elem('button','rez-iptal','Rezervasyonu İptal Et');
            buton.onclick=async()=>{
                if(!confirm('Bu rezervasyonu iptal etmek istediğinize emin misiniz?'))return;
                buton.disabled=true;
                try{await apiIstek('/rezervasyonlar/benim/'+r.rezervasyonId,{method:'DELETE'});misafirMesaj(durum,'Rezervasyon iptal edildi.','basari');await yukle();}
                catch(h){misafirMesaj(durum,misafirHata(h),'hata');buton.disabled=false;}
            };kart.append(buton);
        }
        liste.append(kart);
    });
}
async function yukle(){
    if(!misafirOturumu()){misafirMesaj(durum,'Rezervasyonlarınızı görmek için misafir hesabınızla giriş yapın.','',true);liste.replaceChildren();return;}
    try{rezervasyonlar=await apiIstek('/rezervasyonlar/benim');rezervasyonlar.sort((a,b)=>String(b.girisTarihi).localeCompare(String(a.girisTarihi)));goster();
        const yeni=new URLSearchParams(location.search).get('yeni');
        if(yeni&&rezervasyonlar.some(r=>String(r.rezervasyonId)===yeni)){misafirMesaj(durum,'Rezervasyonunuz oluşturuldu. Onay durumunu buradan takip edebilirsiniz.','basari');history.replaceState(null,'',location.pathname);}
    }catch(h){misafirMesaj(durum,misafirHata(h),'hata',h.status===401||h.status===403);}
}
document.querySelectorAll('[data-filtre]').forEach(b=>b.onclick=()=>{filtre=b.dataset.filtre;document.querySelectorAll('[data-filtre]').forEach(x=>x.classList.toggle('aktif',x===b));if(misafirOturumu())goster();});
yukle();
