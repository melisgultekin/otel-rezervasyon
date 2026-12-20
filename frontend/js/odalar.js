const form = document.querySelector('#odaArama');
const giris = document.querySelector('#giris');
const cikis = document.querySelector('#cikis');
const tip = document.querySelector('#odaTipi');
const liste = document.querySelector('#odaSonuclari');
const durum = document.querySelector('#aramaDurum');
const baslik = document.querySelector('#sonucBaslik');
const alt = document.querySelector('#sonucAlt');
const adet = document.querySelector('#sonucAdet');
const aramaButon = form.querySelector('button');
const tipGorselleri = {Standart:'standart.png', Deluxe:'deluxe.png', Suit:'suit.png'};
const tanitim = [
    {TipAdi:'Standart', Kapasite:2, Aciklama:'Doğayla iç içe, sıcak ve konforlu iki kişilik oda.'},
    {TipAdi:'Deluxe', Kapasite:2, Aciklama:'Geniş yaşam alanı ve orman manzarasıyla ayrıcalıklı konaklama.'},
    {TipAdi:'Suit', Kapasite:4, Aciklama:'Özel oturma alanıyla ailenizle keyifli bir konaklama.'}
];
function tarihMetni(d) {
    return [d.getFullYear(), String(d.getMonth()+1).padStart(2,'0'), String(d.getDate()).padStart(2,'0')].join('-');
}
giris.min = tarihMetni(new Date());
function cikisSiniri() {
    const d = new Date((giris.value || giris.min) + 'T12:00:00');
    d.setDate(d.getDate()+1);
    cikis.min = tarihMetni(d);
    if (cikis.value && cikis.value < cikis.min) cikis.value = '';
}
giris.addEventListener('change', cikisSiniri);
function mesaj(metin) { durum.hidden = !metin; durum.textContent = metin; }
function eleman(tag, sinif, metin) {
    const el = document.createElement(tag);
    if (sinif) el.className = sinif;
    if (metin != null) el.textContent = metin;
    return el;
}
function kart(oda, gercek, arama = null) {
    const article = eleman('article','oda-kart');
    const gorsel = eleman('div','oda-gorsel');
    const img = eleman('img');
    img.src = 'images/' + (tipGorselleri[oda.TipAdi] || 'otel2.png');
    img.alt = tipGorselleri[oda.TipAdi] ? oda.TipAdi + ' oda temsili görseli' : 'Arvena otel manzarası';
    gorsel.append(img);
    const bilgi = eleman('div','oda-bilgi');
    bilgi.append(eleman('h3', '', oda.TipAdi + ' Oda'));
    bilgi.append(eleman('p','', oda.Aciklama || 'Arvena Otel konaklama seçeneği'));
    const ozellik = eleman('div','oda-ozellik');
    ozellik.append(eleman('span','',oda.Kapasite+' kişi'));
    if (gercek) {
        ozellik.append(eleman('span','','Oda '+oda.OdaNumarasi),eleman('span','','Kat '+oda.Kat));
    }
    bilgi.append(ozellik);
    if (gercek && oda.TemelFiyat != null) {
        const fiyat = eleman('p','oda-fiyat',new Intl.NumberFormat('tr-TR',{style:'currency', currency:'TRY'}).format(oda.TemelFiyat));
        fiyat.append(eleman('small','',' / gecelik temel fiyat'));
        bilgi.append(fiyat);
    }
    if (gercek && arama && misafirOturumu()) {
        const link = eleman('a','green-btn','Rezervasyon Yap →');
        link.style.marginTop = '16px';
        const qs = new URLSearchParams({
            odaId: oda.OdaID,
            girisTarihi: arama.get('girisTarihi'),
            cikisTarihi: arama.get('cikisTarihi')
        });
        link.href = 'rezervasyon.html?' + qs.toString();
        bilgi.append(link);
    }
    article.append(gorsel,bilgi);
    return article;
}
function tanitimiGoster() {
    liste.replaceChildren(...tanitim.map(oda => kart(oda,false)));
}
async function ara() {
    if (!form.reportValidity() || cikis.value <= giris.value) return;
    const p = new URLSearchParams({girisTarihi:giris.value,cikisTarihi:cikis.value,odaTipi:tip.value});
    history.replaceState(null,'','?'+p.toString());
    if (!oturumTokeni()) {
        baslik.textContent = 'Odalarımız';
        alt.textContent = 'Oda tiplerinin tanıtımı — müsaitlik sonucu değildir.';
        adet.textContent = '';
        tanitimiGoster();
        mesaj('Müsait odaları görmek için giriş yapmalısınız. ');
        const link = eleman('a','','Giriş Yap →');
        link.href = 'giris.html';
        link.style.textDecoration = 'underline';
        durum.append(link);
        return;
    }
    const tarihAraligi = giris.value + ' – ' + cikis.value;
    aramaButon.disabled = true;
    liste.replaceChildren();
    baslik.textContent = 'Müsait Odalar';
    alt.textContent = tarihAraligi;
    adet.textContent = '';
    mesaj('Müsait odalar aranıyor…');
    try {
        const tipler = await apiIstek('/oda-tipleri');
        const secilen = tipler.find(t => t.tipAdi === p.get('odaTipi'));
        if (!secilen) { mesaj('Seçilen oda tipi veritabanında bulunamadı.'); return; }
        const sorgu = new URLSearchParams({girisTarihi:p.get('girisTarihi'),cikisTarihi:p.get('cikisTarihi'),odaTipiId:secilen.odaTipiId});
        const odalar = await apiIstek('/prosedurler/bos-odalar?'+sorgu);
        adet.textContent = odalar.length + ' müsait oda';
        if (!odalar.length) { mesaj('Seçtiğiniz tarihlerde bu oda tipinde müsait oda bulunamadı.'); return; }
        mesaj('');
        liste.replaceChildren(...odalar.map(oda => kart(oda,true,p)));
    } catch (hata) {
        mesaj(hata.status === 401 || hata.status === 403
            ? 'Oturumunuz geçersiz veya süresi dolmuş. Yeniden giriş yapın.'
            : 'Oda sorgusu tamamlanamadı. Backend çalışıyor mu ve bağlantı ayarları doğru mu kontrol edin.');
    } finally { aramaButon.disabled = false; }
}
form.addEventListener('submit', e => {e.preventDefault(); ara();});
const params = new URLSearchParams(location.search);
giris.value = params.get('girisTarihi') || '';
cikis.value = params.get('cikisTarihi') || '';
tip.value = params.get('odaTipi') || '';
cikisSiniri();
tanitimiGoster();
if (giris.value && cikis.value && tip.value) ara();
