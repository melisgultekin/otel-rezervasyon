const kayitForm = document.querySelector('#kayitForm');
const kayitMesaj = document.querySelector('#kayitMessage');
kayitForm.addEventListener('submit', async event => {
    event.preventDefault();
    const button = kayitForm.querySelector('button');
    const veri = Object.fromEntries(new FormData(kayitForm));
    veri.eposta = veri.eposta.trim().toLowerCase();
    kayitMesaj.hidden = false;
    kayitMesaj.className = 'message';
    if (new TextEncoder().encode(veri.sifre).length > 72) {
        kayitMesaj.textContent = 'Şifre çok uzun.';
        return;
    }
    button.disabled = true;
    kayitMesaj.textContent = 'Kayıt yapılıyor…';
    try {
        const yanit = await fetch(API_BASE + '/auth/kayit', {
            method: 'POST',
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify(veri)
        });
        if (!yanit.ok) {
            const hata = new Error();
            hata.status = yanit.status;
            throw hata;
        }
        kayitMesaj.textContent = 'Kaydınız tamamlandı. Giriş ekranına yönlendiriliyorsunuz.';
        kayitForm.reset();
        setTimeout(() => location.href = 'giris.html', 1000);
    } catch (hata) {
        kayitMesaj.className = 'message error';
        kayitMesaj.textContent = hata.status === 400 || hata.status === 409
            ? 'Bilgilerinizi kontrol edin. Bu e-posta veya kimlik numarası kayıtlı olabilir.'
            : hata.status ? 'Kayıt tamamlanamadı (HTTP ' + hata.status + ').'
            : 'Backend bağlantısı kurulamadı. Java uygulamasını kontrol edin.';
        button.disabled = false;
    }
});

