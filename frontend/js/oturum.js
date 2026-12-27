// JWT'nin rol bilgisi yalnızca arayüz yönlendirmesi içindir.
// Gerçek yetki kontrolünü Spring Security yapar.
function oturumBilgisi() {
    try {
        const token = oturumTokeni();
        if (!token) return null;
        const parca = token.split('.')[1].replace(/-/g,'+').replace(/_/g,'/');
        const metin = new TextDecoder().decode(Uint8Array.from(atob(parca),c=>c.charCodeAt(0)));
        const bilgi = JSON.parse(metin);
        if (!bilgi.exp || bilgi.exp*1000 <= Date.now()) return null;
        return bilgi;
    } catch { return null; }
}
function yetkiliMi(...roller) {
    return roller.includes(oturumBilgisi()?.rol);
}
function panelMesaj(el,metin,tur='') {
    el.hidden = !metin;
    el.textContent = metin;
    el.className = 'message ' + tur;
}
function hataMetni(hata) {
    if (hata.mesaj && [400, 409].includes(hata.status))
    return hata.mesaj;
    if (hata.status === 401) return 'Oturum geçersiz veya e-posta / şifre hatalı.';
    if (hata.status === 403) return 'Bu işlem için yetkiniz yok.';
    if (hata.status) return 'İşlem tamamlanamadı (HTTP '+hata.status+'). Girilen bilgileri kontrol edin.';
    return 'Backend bağlantısı kurulamadı. Java uygulamasını ve bağlantı ayarlarını kontrol edin.';
}
function oturumuKapat() {
    sessionStorage.removeItem('arvenaToken');
    location.href='giris.html';
}
document.querySelectorAll('[data-logout]').forEach(b=>b.addEventListener('click',oturumuKapat));
const loginForm = document.querySelector('#loginForm');
if (loginForm) loginForm.addEventListener('submit',async e=>{
    e.preventDefault();
    const buton=loginForm.querySelector('button'), msg=document.querySelector('#loginMessage');
    const veri=Object.fromEntries(new FormData(loginForm));
    buton.disabled=true;
    panelMesaj(msg,'Giriş yapılıyor…');
    try {
        sessionStorage.removeItem('arvenaToken');
        const yanit=await apiIstek('/auth/login',{method:'POST',body:JSON.stringify(veri)});
        if (!yanit?.token) throw new Error('Token eksik');
        sessionStorage.setItem('arvenaToken',yanit.token);
        const rol=oturumBilgisi()?.rol;
        const hedef={Misafir:'odalar.html',Resepsiyon:'resepsiyon.html',Yonetici:'yonetici.html'}[rol];
        if (!hedef) {sessionStorage.removeItem('arvenaToken');panelMesaj(msg,'Kullanıcı rolü tanınmadı.','error');return;}
        location.href=hedef;
    } catch(hata) {panelMesaj(msg,hataMetni(hata),'error');}
    finally{buton.disabled=false;}
});
