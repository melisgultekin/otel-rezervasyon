const p=new URLSearchParams(location.search),durum=document.querySelector('#durum'),form=document.querySelector('#rezForm');
const giris=document.querySelector('#giris'),cikis=document.querySelector('#cikis'),kisi=document.querySelector('#kisi'),onay=document.querySelector('#onay');
const odaId=Number(p.get('odaId'));let oda=null;
giris.value=p.get('girisTarihi')||'';cikis.value=p.get('cikisTarihi')||'';
function tarihGecerli(){
    const bugun=new Date();bugun.setHours(0,0,0,0);
    return giris.value&&cikis.value&&cikis.value>giris.value&&new Date(giris.value+'T00:00:00')>=bugun;
}
async function baslat(){
    if(!misafirOturumu()){misafirMesaj(durum,'Rezervasyon oluşturmak için misafir hesabınızla giriş yapmalısınız.','',true);return;}
    if(!Number.isInteger(odaId)||odaId<1||!tarihGecerli()){misafirMesaj(durum,'Önce oda arama ekranından geçerli tarih ve bir müsait oda seçin.','hata');return;}
    try{
        oda=await apiIstek('/odalar/'+odaId);
        const tip=oda.odaTipi;
        const qs=new URLSearchParams({girisTarihi:giris.value,cikisTarihi:cikis.value,odaTipiId:tip.odaTipiId});
        const musait=await apiIstek('/prosedurler/bos-odalar?'+qs);
        if(!musait.some(x=>Number(x.OdaID)===odaId)){misafirMesaj(durum,'Bu oda artık seçilen tarihlerde müsait değil.','hata');return;}
        document.querySelector('#odaBaslik').textContent=tip.tipAdi+' Oda';
        document.querySelector('#odaAciklama').textContent=tip.aciklama||'Arvena Otel konaklama seçeneği.';
        document.querySelector('#odaGorsel').src=misafirFoto(tip.tipAdi);
        document.querySelector('#odaGorsel').alt=tip.tipAdi+' oda temsili görseli';
        document.querySelector('#odaDetay').textContent='Oda '+oda.odaNumarasi+' · Kat '+oda.kat+' · '+tip.kapasite+' kişi';
        kisi.max=tip.kapasite;kisi.disabled=false;
        const gece=(Date.parse(cikis.value)-Date.parse(giris.value))/86400000;
        document.querySelector('#gece').textContent=gece+' gece';
        document.querySelector('#fiyat').textContent=misafirPara(tip.temelFiyat);
        onay.disabled=false;
    }catch(h){misafirMesaj(durum,misafirHata(h),'hata',h.status===401||h.status===403);}
}
form.onsubmit=async e=>{
    e.preventDefault();
    if(!oda||!misafirOturumu()||!tarihGecerli()||!form.reportValidity())return;
    onay.disabled=true;
    const veri={oda:{odaId},girisTarihi:giris.value,cikisTarihi:cikis.value,kisiSayisi:Number(kisi.value)};
    try{
        const sonuc=await apiIstek('/rezervasyonlar/benim',{method:'POST',body:JSON.stringify(veri)});
        location.href='rezervasyonlarim.html?yeni='+encodeURIComponent(sonuc.rezervasyonId);
    }catch(h){misafirMesaj(durum,misafirHata(h),'hata',h.status===401||h.status===403);onay.disabled=false;}
};
baslat();
