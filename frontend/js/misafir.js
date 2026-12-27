// Kullanıcı rolü sadece arayüz içindir. Yetkilendirme backend tarafından denetlenir.
function misafirOturumu(){
    try{
        const token=oturumTokeni();
        if(!token)return false;
        const p=token.split('.')[1].replace(/-/g,'+').replace(/_/g,'/');
        const claim=JSON.parse(new TextDecoder().decode(Uint8Array.from(atob(p),c=>c.charCodeAt(0))));
        return claim.rol==='Misafir' && claim.exp*1000>Date.now();
    }catch{return false;}
}
function misafirMesaj(el,metin,tur='',girisLinki=false){
    el.hidden=!metin;el.className='misafir-mesaj '+tur;el.textContent=metin;
    if(girisLinki){const a=document.createElement('a');a.href='giris.html';a.textContent=' Giriş Yap →';el.append(a);}
}
function misafirHata(hata){
    if (hata.mesaj && [400, 409].includes(hata.status))
    return hata.mesaj;
    if(hata.status===401||hata.status===403)return 'Misafir hesabınızla yeniden giriş yapın.';
    if(hata.status===400||hata.status===409||hata.status===500)return 'İşlem tamamlanamadı. Tarih, müsaitlik ve rezervasyon durumunu kontrol edin.';
    if(hata.status===404)return 'Kayıt bulunamadı.';
    return 'Backend bağlantısı kurulamadı veya işlem tamamlanamadı.';
}
function misafirFoto(tip){return 'images/'+({Standart:'standart.png',Deluxe:'deluxe.png',Suit:'suit.png'}[tip]||'otel2.png');}
function misafirPara(v){return v==null?'—':Number(v).toLocaleString('tr-TR',{style:'currency',currency:'TRY'});}
function misafirTarih(v){return v?String(v).slice(0,10).split('-').reverse().join('.'):'—';}
document.querySelectorAll('[data-cikis]').forEach(b=>{
    b.textContent=misafirOturumu()?'Çıkış Yap':'Giriş Yap';
    b.onclick=()=>{if(misafirOturumu())sessionStorage.removeItem('arvenaToken');location.href='giris.html';};
});
