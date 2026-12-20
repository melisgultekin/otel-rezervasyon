// Ana sayfanın hareketli arka planı.
const slides = [...document.querySelectorAll('.slide')];
const dots = document.querySelector('.dots');
let current = 0;
let timer;
const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
function showSlide(index) {
    current = (index + slides.length) % slides.length;
    slides.forEach((slide, i) => {
        slide.classList.toggle('active', i === current);
        slide.setAttribute('aria-hidden', i !== current);
    });
    [...dots.children].forEach((dot, i) => {
        dot.classList.toggle('active', i === current);
        dot.setAttribute('aria-pressed', i === current);
    });
}
function restartTimer() {
    clearInterval(timer);
    if (!reducedMotion) timer = setInterval(() => showSlide(current + 1), 8500);
}
slides.forEach((_, i) => {
    const dot = document.createElement('button');
    dot.type = 'button';
    dot.className = 'dot';
    dot.setAttribute('aria-label', (i + 1) + '. manzara');
    dot.onclick = () => { showSlide(i); restartTimer(); };
    dots.append(dot);
});
document.querySelector('.prev').onclick = () => { showSlide(current - 1); restartTimer(); };
document.querySelector('.next').onclick = () => { showSlide(current + 1); restartTimer(); };
showSlide(0);
restartTimer();

// Menü ve kaydırma animasyonları.
const header = document.querySelector('.header');
const menu = document.querySelector('.menu-toggle');
function updateHeader() { header.classList.toggle('scrolled', scrollY > 40); }
window.addEventListener('scroll', updateHeader, { passive: true });
updateHeader();
menu.onclick = () => menu.setAttribute('aria-expanded', header.classList.toggle('menu-open'));
document.querySelectorAll('nav a').forEach(a => a.onclick = () => {
    header.classList.remove('menu-open');
    menu.setAttribute('aria-expanded', 'false');
    document.querySelectorAll('nav a').forEach(link => link.classList.toggle('active', link === a));
});
if ('IntersectionObserver' in window && !reducedMotion) {
    const observer = new IntersectionObserver(entries => {
        entries.forEach(entry => {
            if (entry.isIntersecting) {
                entry.target.classList.add('visible');
                observer.unobserve(entry.target);
            }
        });
    }, { threshold: 0.10 });
    document.querySelectorAll('.reveal').forEach(el => { el.classList.add('ready'); observer.observe(el); });
}

// Tarihleri doğrula ve oda arama sayfasına aktar.
const giris = document.querySelector('#giris');
const cikis = document.querySelector('#cikis');
const odaTipi = document.querySelector('#odaTipi');
function dateText(date) {
    return [date.getFullYear(), String(date.getMonth()+1).padStart(2,'0'), String(date.getDate()).padStart(2,'0')].join('-');
}
giris.min = dateText(new Date());
cikis.min = giris.min;
giris.onchange = () => {
    if (!giris.value) return;
    const next = new Date(giris.value + 'T12:00:00');
    next.setDate(next.getDate() + 1);
    cikis.min = dateText(next);
    if (cikis.value && cikis.value < cikis.min) cikis.value = '';
};
document.querySelector('#booking').onsubmit = event => {
    event.preventDefault();
    const message = document.querySelector('#bookingMessage');
    if (!giris.value || !cikis.value || cikis.value <= giris.value || !odaTipi.value) {
        message.hidden = false;
        message.textContent = 'Geçerli tarih ve oda tipi seçin.';
        return;
    }
    const params = new URLSearchParams({
        girisTarihi: giris.value,
        cikisTarihi: cikis.value,
        odaTipi: odaTipi.value
    });
    location.href = 'odalar.html?' + params.toString();
};

// Oda tanıtımı ve giriş ekranına ayrılmış alan.
const dialog = document.querySelector('#detail');
const title = document.querySelector('#dialogTitle');
const description = document.querySelector('#dialogText');
const action = document.querySelector('#dialogAction');
const roomDescriptions = {
    Standart: 'İki kişilik standart oda.',
    Deluxe: 'Daha geniş ve konforlu iki kişilik oda.',
    Suit: 'Oturma alanlı, dört kişilik suit oda.'
};
document.querySelectorAll('[data-room]').forEach(button => button.onclick = () => {
    const room = button.dataset.room;
    title.textContent = room + ' Oda';
    description.textContent = roomDescriptions[room];
    action.hidden = false;
    action.onclick = () => {
        odaTipi.value = room;
        dialog.close();
        document.querySelector('#rezervasyon').scrollIntoView({ behavior: 'smooth' });
        
    };
    dialog.showModal();
});
document.querySelector('.login-btn').onclick = () => {
    location.href = 'giris.html';
};
try {
    if (sessionStorage.getItem('arvenaToken')) {
        document.querySelector('.login-btn').textContent = 'Hesabım';
        document.querySelector('.login-btn').onclick = () => {
            let rol;
            try {
                const p = sessionStorage.getItem('arvenaToken').split('.')[1];
                const veri = JSON.parse(new TextDecoder().decode(Uint8Array.from(atob(p.replace(/-/g,'+').replace(/_/g,'/')), c => c.charCodeAt(0))));
                if (veri.exp * 1000 > Date.now()) rol = veri.rol;
            } catch {}
            location.href = ({Misafir:'rezervasyonlarim.html',Resepsiyon:'resepsiyon.html',Yonetici:'yonetici.html'})[rol] || 'giris.html';
        };
    }
} catch {}
dialog.querySelector('.close').onclick = () => dialog.close();
