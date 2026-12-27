// Ortak API yardımcısı. Beyza'nın giriş ekranı başarılı girişten sonra
// sessionStorage.setItem('arvenaToken', yanit.token) kullanacak.
const API_BASE = 'http://127.0.0.1:8080/api';
const TOKEN_KEY = 'arvenaToken';
function oturumTokeni() { return sessionStorage.getItem(TOKEN_KEY); }
async function apiIstek(yol, secenekler = {}) {
    const headers = new Headers(secenekler.headers);
    if (secenekler.body) headers.set('Content-Type', 'application/json');
    const token = oturumTokeni();
    if (token) headers.set('Authorization', 'Bearer ' + token);
    const yanit = await fetch(API_BASE + yol, {...secenekler, headers});
    if (!yanit.ok) {
        const hata = new Error('API hatası: ' + yanit.status);
        hata.status = yanit.status;
        try {
    const veri = await yanit.json();
    hata.mesaj = veri.mesaj;
} catch {
    hata.mesaj = null;
}
        throw hata;
    }
    return yanit.status === 204 ? null : yanit.json();
}
