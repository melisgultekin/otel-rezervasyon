# Otel Rezervasyon ve Konaklama Yönetim Sistemi

## Proje ekibi

| Ad soyad | Öğrenci numarası |
|---|---|
| Melis Gültekin | 455139 |
| Beyza Nur Balpetek | 455114 |

**Karadeniz Teknik Üniversitesi**  
Yazılım Mühendisliği Bölümü  
Veritabanı Yönetim Sistemleri  
2026–2027 Eğitim Öğretim Yılı

**Proje raporu**  
Aralık 2026

## İçindekiler

1. [Projenin amacı ve kullanıcıları](#1-projenin-amacı-ve-kullanıcıları)
2. [Uygulama mimarisi](#2-uygulama-mimarisi)
3. [İlişkisel veritabanı tasarımı](#3-ilişkisel-veritabanı-tasarımı)
4. [Normalizasyon ve veri bütünlüğü](#4-normalizasyon-ve-veri-bütünlüğü)
5. [Müsaitlik ve rezervasyon kuralları](#5-müsaitlik-ve-rezervasyon-kuralları)
6. [Konaklama, hizmet ve hesap](#6-konaklama-hizmet-ve-hesap)
7. [Çıkış, ödeme ve temizlik](#7-çıkış-ödeme-ve-temizlik)
8. [Günlük takip ve aylık rapor](#8-günlük-takip-ve-aylık-rapor)
9. [Arayüz ve API erişimi](#9-arayüz-ve-api-erişimi)
10. [Yetkilendirme ve hata yönetimi](#10-yetkilendirme-ve-hata-yönetimi)
11. [Örnek veriler ve indeksler](#11-örnek-veriler-ve-indeksler)
12. [Test senaryoları ve beklenen sonuçlar](#12-test-senaryoları-ve-beklenen-sonuçlar)
13. [Uygulamanın çalıştırılması](#13-uygulamanın-çalıştırılması)
14. [Sınırlılıklar ve geliştirme önerileri](#14-sınırlılıklar-ve-geliştirme-önerileri)
15. [Sonuç](#15-sonuç)

### Özet

Bu projede bir otelin rezervasyon, konaklama, ek hizmet, ödeme ve temizlik işlemlerini SQL Server üzerinde ilişkilendiren bir web uygulaması geliştirilmiştir. Misafir, resepsiyon ve yönetici aynı kayıtları görevlerine uygun yetkilerle kullanır.

Rezervasyon, odanın hangi tarihler için ayrıldığını gösterir. Konaklama ise misafirin odaya fiilen ne zaman girdiğini ve odadan ne zaman ayrıldığını kaydeder. Bu ayrım sayesinde resepsiyon, bir odanın ileri bir tarihteki müsaitliğini bugünkü temizlik durumundan bağımsız olarak inceleyebilir.

Raporda 101 numaralı oda için 2027 yılında geçen iki gecelik örnek bir konaklama ele alınmıştır. Örnek üzerinden tarih çakışması, konaklama bedeli, tahsilat ve aylık doluluk hesabı incelenmiştir.

## 1. Projenin amacı ve kullanıcıları

### Rezervasyon ve oda takibi

Bir misafir 31 Mart–2 Nisan 2027 tarihleri için iki gecelik rezervasyon talep eder. Resepsiyon iki gece için odanın müsaitliğini, giriş günü ise odanın temiz ve boş olduğunu kontrol eder. Konaklama sırasında kullanılan ek hizmetler çıkış hesabına eklenir.

Örneğin bugün dolu olan 101 numaralı oda, gelecek ay için müsait olabilir. Bu nedenle sistem, arama sırasında seçilen tarih aralığını odanın mevcut rezervasyonlarıyla karşılaştırır.

### Rol dağılımı

| Kullanıcı | Yapabildiği işlemler | Yetki sınırı |
|---|---|---|
| Misafir | Kayıt olur, oda arar, rezervasyon yapar ve kendi rezervasyonlarını takip eder. | Başka bir misafirin kaydı üzerinden işlem yapamaz. |
| Resepsiyon | Rezervasyonu onaylar, giriş yapar, hizmet ekler, ödeme alır ve temizliği kaydeder. | Personel kayıtlarını ve oda tarifelerini değiştiremez. |
| Yönetici | Oda ve oda tiplerini, fiyatları, hizmetleri ve personeli yönetir. Aylık raporu inceler. | Resepsiyon işlemlerine de erişebilir. |

### Uygulamanın kapsamı

Sistem, nakit ve kart tahsilatlarını veritabanına kaydeder. Kart seçeneği ödeme türünü belirtir; uygulama bir bankaya tahsilat isteği göndermez.

### İşlem sonunda beklenen kayıtlar

İki gecelik konaklama bittiğinde tek ödeme kaydı bulunmalıdır. Resepsiyon, temizlik tamamlanmadan bir sonraki misafirin girişini yapamamalıdır. Yönetici de nisan ayı raporunda tahsil edilen tutarı görebilmelidir.

## 2. Uygulama mimarisi

Uygulamanın arayüzü HTML, CSS ve JavaScript ile geliştirilmiştir. Tarayıcı, kullanıcının işlemini HTTP isteğiyle Spring Boot sunucusuna iletir. Sunucu, kullanıcının yetkisini ve işlem koşullarını denetledikten sonra SQL Server’a erişir.

```mermaid
flowchart LR
  A[Tarayıcı] <-->|HTTP ve JSON| B[Spring Boot]
  B <-->|JPA ve JdbcTemplate| C[(SQL Server)]
```

### Bir oda aramasının izlediği yol

| Bileşen | İşlem |
|---|---|
| Tarayıcı | Misafirin seçtiği oda tipi ile giriş ve çıkış tarihlerini alır. Ortak istek kodu oturum bilgisini isteğe ekler. |
| ProcedureController | İstek parametrelerini tarih ve sayı türlerine dönüştürür. Boş oda aramasını servis katmanına iletir. |
| ProcedureService | JdbcTemplate ile sp_BosOdalar yordamını çağırır. |
| SQL Server | Bakımdaki odaları ve tarihleri çakışan kayıtları eler. Kalan odaları oda numarasına göre sıralar. |
| Arayüz | Dönen JSON listesini kullanıcıya gösterir. Sonuç boşsa kullanıcı başka bir tarih veya oda tipi seçebilir. |

### Veri erişim yöntemleri

Uygulama, tek bir kaydı bulmak veya güncellemek için Spring Data JPA kullanır. Müsaitlik, hesap ve aylık rapor sorgularında ise JdbcTemplate aracılığıyla saklı yordamları çağırır. Böylece ücretlendirme ve doluluk hesapları veritabanında tek bir yerde tanımlanır.

## 3. İlişkisel veritabanı tasarımı

Veritabanında 13 tablo bulunur. Modelin merkezinde rezervasyon ile konaklama arasındaki ilişki yer alır. Aşağıdaki şema, bir odanın seçilmesinden ödemenin kaydına kadar kullanılan temel bağlantıları gösterir.

```mermaid
erDiagram
    OdaTipi ||--o{ SezonFiyati : fiyatlanir
    OdaTipi ||--o{ Oda : siniflandirir
    Oda ||--o{ Rezervasyon : ayrilir
    Misafir ||--o{ Rezervasyon : yapar
    Rezervasyon ||--o| Konaklama : baslatir
    Personel o|--o{ Konaklama : kaydeder
    Konaklama ||--o{ Odeme : tahsilat
    Konaklama ||--o{ KonaklamaHizmeti : icerir
    EkHizmet ||--o{ KonaklamaHizmeti : kullanilir
    Oda ||--o{ TemizlikKaydi : temizlenir
    Personel ||--o{ TemizlikKaydi : tamamlar
    Personel o|--o| Kullanici : hesap
    Misafir o|--o| Kullanici : hesap
```

### Tabloların görevleri

| İşlev | Tablolar | Tutulan bilgi |
|---|---|---|
| Oda ve fiyat | OdaTipi, Oda, SezonFiyati | Kapasite, oda numarası, kat, durum ve dönemsel gecelik ücret |
| Kişi ve hesap | Misafir, Personel, Kullanici | Kimlik, görev, oturum bilgisi ve rol |
| Rezervasyon ve giriş | Rezervasyon, Konaklama | Planlanan tarihler, kişi sayısı, gerçek giriş ve çıkış zamanları |
| Hizmet ve tahsilat | EkHizmet, KonaklamaHizmeti, Odeme | Hizmet türü, kullanım adedi, tutar ve ödeme türü |
| İşlem takibi | TemizlikKaydi, IslemLog | Temizliği yapan personel, işlem zamanı ve değişiklik geçmişi |

Bir rezervasyon henüz konaklamaya dönüşmemiş olabilir. **Konaklama.RezervasyonID** alanının benzersiz olması, aynı rezervasyon için ikinci bir konaklama açılmasını engeller. Ödeme ise rezervasyona doğrudan değil, gerçekleşen konaklamaya bağlanır.

## 4. Normalizasyon ve veri bütünlüğü

### Hizmetlerin ayrı tutulması

Misafirin iki kahvaltı ve bir oda servisi aldığı bir konaklamada her hizmet ayrı bir satırda gösterilir. Kahvaltı satırındaki adet 2, oda servisi satırındaki adet 1’dir. Bu yapı, hizmetleri bir metin alanında birleştirmeden her kalemin tutarını hesaplamaya olanak verir.

| Normal biçim | Tasarımdaki karşılığı |
|---|---|
| 1NF | Hizmet adı, adet ve tarih ayrı alanlarda tutulur. Hizmetler virgülle ayrılmış tek bir değer olarak saklanmaz. |
| 2NF | KonaklamaHizmeti tablosunun anahtarı tek sütundur. Anahtarın yalnızca bir kısmına bağlı bir alan yoktur. Adet, her hizmet kullanımına özgüdür. |
| 3NF | Oda tipi adı ve kapasite her rezervasyona kopyalanmaz. Rezervasyondan odaya, odadan oda tipine ulaşılır. |

### Veritabanı kısıtları

| Kural | Veritabanında uygulanışı |
|---|---|
| Her oda numarası tek olmalıdır. | OdaNumarasi için UNIQUE kısıtı kullanılır. |
| Olmayan bir odaya rezervasyon açılamaz. | Rezervasyon.OdaID, Oda tablosuna yabancı anahtarla bağlıdır. |
| Gece sayısı pozitif olmalıdır. | CHECK, çıkış tarihinin girişten sonra olmasını zorunlu kılar. |
| Hesap tek kişiye ait olmalıdır. | Kullanıcı rolüne göre yalnız misafir ya da yalnız personel bağlantısı kabul edilir. Filtreli benzersiz indeksler aynı kişiye ikinci hesabı engeller. |

Bu kurallar tek bir satırın geçerliliğini veya kayıtlar arasındaki bağlantıyı sınırlar. İki farklı rezervasyonun tarihlerinin çakışıp çakışmadığını anlamak için ise kayıtları karşılaştırmak gerekir.

## 5. Müsaitlik ve rezervasyon kuralları

### Rezervasyon tarihlerinin karşılaştırılması

101 numaralı odanın 31 Mart–2 Nisan için ayrıldığını düşünelim. Misafir odada 31 Mart ve 1 Nisan gecelerinde kalır. Dolayısıyla başka bir misafirin 2 Nisan’da başlayacak rezervasyonu ilk kayıtla çakışmaz. Odaya fiilen giriş yapılması için temizliğin de tamamlanması gerekir.

| Kayıt | Giriş | Çıkış | Sonuç |
|---|---|---|---|
| Mevcut | 31 Mart | 2 Nisan | 2 gece |
| Yeni talep | 1 Nisan | 3 Nisan | Çakışır |
| Yeni talep | 2 Nisan | 4 Nisan | Çakışmaz |

Aynı oda için iptal edilmemiş iki kaydı karşılaştırırken aşağıdaki iki koşul birlikte sağlanıyorsa tarihler çakışır:

```sql
i.GirisTarihi < r.CikisTarihi
AND i.CikisTarihi > r.GirisTarihi
```

### Arama ve kayıt denetimleri

**Arama sırasında** sp_BosOdalar, bakımda olan odaları ve istenen aralıkta çakışan rezervasyonu bulunan odaları listeden çıkarır. Kayıt isteğinde RezervasyonService geçmiş tarih, kişi sayısı, kapasite ve bakım durumunu yeniden denetler.

**Kayıt sırasında** TR_Rezervasyon_Cakisma, eklenen veya güncellenen satırı aynı odanın diğer kayıtlarıyla karşılaştırır. Güncellenen kaydın kendisi ve iptaller karşılaştırmaya girmez. Böylece iki kişi aynı odayı arama sonuçlarında görmüş olsa bile ikinci işlemde tekrar kontrol yapılır.

## 6. Konaklama, hizmet ve hesap

### Girişin kayda alınması

Misafirin talebi önce **Beklemede** durumunda kaydedilir. Resepsiyon talebi onayladığında durum **Onayli** olur. KonaklamaService, onay durumunu denetler ve İstanbul saatine göre bugünün giriş tarihiyle eşleşmesini şart koşar. Oda boş değilse veya daha önce giriş yapılmışsa işlemi reddeder.

Sistem, görevliyi oturum açan kullanıcının e-posta adresiyle eşleştirir. Gerçek giriş zamanı kaydedildiğinde TR_Konaklama_OdaDurum odayı dolu durumuna geçirir.

### İki gecelik konaklamanın maliyeti

101 numaralı odada 31 Mart’ta başlayan ve 2 Nisan’da sona eren konaklama iki gecedir. **sp_ToplamTutar** yordamı, 31 Mart ve 1 Nisan gecelerinin ücretlerini ayrı ayrı hesaplar. Misafir 2 Nisan’da ayrıldığı için bu tarih oda bedeline girmez.

Örnekte ilk gece için 1.600 TL, ikinci gece için 2.100 TL ve iki kahvaltının her biri için 350 TL esas alınmıştır.

| Hesap kalemi | Hesaplama | Tutar |
|---|---|---:|
| 31 Mart gecesi | 1 × 1.600 TL | 1.600 TL |
| 1 Nisan gecesi | 1 × 2.100 TL | 2.100 TL |
| Kahvaltı | 2 × 350 TL | 700 TL |
| **Toplam** | **3.700 TL + 700 TL** | **4.400 TL** |

### Hizmet kayıtlarının hesaba yansıması

KonaklamaHizmeti tablosu konaklama numarası, hizmet numarası ve kullanım adedini bir arada tutar. Yordam, bu kaydı EkHizmet tablosuyla eşleştirerek adedi birim fiyatla çarpar. Böylece iki kişilik kahvaltı, oda bedelinden ayrı bir kalem olarak görünür.

Resepsiyon, çıkış öncesinde 3.700 TL oda bedeli ile 700 TL hizmet bedelini ayrı ayrı inceleyebilir. Çıkışta ödeme kaydına aktarılacak tutar bu örnekte **4.400 TL**’dir.

## 7. Çıkış, ödeme ve temizlik

### Çıkış işleminin bütünlüğü

Ödeme reddedildiği hâlde odanın temizlik listesine geçtiğini düşünelim. Resepsiyon hesabı açık görürken kat görevlisi misafirin ayrıldığını sanabilir. Bu nedenle sp_CheckOut, ödeme ve çıkışla ilgili değişiklikleri aynı veritabanı işlemi içinde yürütür.

| Sıra | İşlem | Kontrol |
|---|---|---|
| 1 | Aktif konaklamayı bulur. | Gerçek giriş yapılmış, çıkış yapılmamış ve rezervasyon onaylı olmalıdır. Güncelleme kilidi aynı kayıt üzerindeki işlemleri sıraya koyar. |
| 2 | Ödemeyi ve hesabı denetler. | Önceden tahsilat varsa işlem durur. Aksi hâlde sp_ToplamTutar hesabı çıkarır. |
| 3 | Çıkış zamanını kaydeder. | Tetikleyici odayı temizliğe geçirir. Yordam yeni oda durumunu doğrular. |
| 4 | Tahsilatı kaydeder. | Ödeme eklenir, rezervasyon tamamlanır. COMMIT bütün değişiklikleri birlikte kalıcı hâle getirir. |

**Hata durumunda** CATCH bloğu açık işlemi ROLLBACK ile geri alır. Örneğin geçersiz ödeme türü nedeniyle ödeme satırı eklenemezse çıkış saati ve oda durumu da eski hâline döner. Böylece resepsiyon doğru ödeme türüyle yeniden deneyebilir.

### Odanın yeniden kullanıma açılması

```mermaid
flowchart LR
    A[Boş] -->|Giriş| B[Dolu] -->|Çıkış| C[Temizlikte] -->|Temizlik kaydı| A
```

Çıkış yapan odanın durumu doğrudan boş olmaz. TemizlikKaydiService, oda temizlik durumundayken personel ve zaman bilgisini kaydeder. Ardından oda yeni misafirin girişine hazır hâle gelir.

## 8. Günlük takip ve aylık rapor

### Resepsiyonun günlük sorguları

| Görünüm | Yanıtladığı soru |
|---|---|
| vw_BugunGirisCikis | Bugün hangi misafirlerin girişi veya çıkışı var? İptal edilenler dışarıda kalır. |
| vw_OdaDurumSonTemizlik | Oda hangi katta, durumu ne ve son temizlik ne zaman yapılmış? MAX ile en son temizlik tarihi bulunur. |

Rezervasyon ve ödeme üzerinde yapılan değişiklikleri **TR_Rezervasyon_Log** ve **TR_Odeme_Log** tetikleyicileri IslemLog tablosuna yazar. Yönetici tablo adı, işlem türü ve kayıt numarasından hareketle ilgili değişikliği inceleyebilir.

### Doluluk ve tahsilatın aylara dağılımı

sp_AylikRapor, onaylanmış ve tamamlanmış rezervasyonların yalnızca seçilen ayın içinde kalan gecelerini sayar. Geliri ise ödemenin yapıldığı tarihe göre toplar. Önceki örnekte 4.400 TL’nin tamamı 2 Nisan’da ödenirse bu tek konaklamanın iki aya katkısı şöyle olur:

| Gösterge | Mart 2027 | Nisan 2027 |
|---|---|---|
| Bu kaydın dolu gecesi | 31 Mart: 1 gece | 1 Nisan: 1 gece |
| Otelin toplam kapasitesi | 20 × 31 = 620 oda-gece | 20 × 30 = 600 oda-gece |
| Doluluğa katkı | 100 × 1 / 620 ≈ %0,16 | 100 × 1 / 600 ≈ %0,17 |
| Tahsilata katkı | 0 TL | 4.400 TL |

Tablo otelin tam ay sonucunu değil, yalnızca örnek kaydın etkisini gösterir. Yordam toplam oda sayısını kullandığından bakımda geçen günler paydadan düşülmez. Doluluk oranını yorumlarken bu ayrımı dikkate almak gerekir.

```sql
EXEC dbo.sp_AylikRapor @Yil = 2027, @Ay = 3;
EXEC dbo.sp_AylikRapor @Yil = 2027, @Ay = 4;
```

## 9. Arayüz ve API erişimi

### Kullanıcının izlediği ekranlar

Ana sayfada otel ve oda tipleri tanıtılır. Kayıt ve giriş işlemlerinden sonra arayüz, kullanıcıyı rolüne göre ilgili sayfaya yönlendirir. Misafir tarih seçip kendi rezervasyonlarını takip ederken resepsiyon günlük giriş ve çıkışları, yönetici ise fiyatları ve aylık raporu görür.

| Sayfa | İlgili dosyalar |
|---|---|
| Tanıtım ve hesap | index.html, kayit.html, giris.html |
| Oda seçimi ve rezervasyon | odalar.html, rezervasyon.html, rezervasyonlarim.html |
| Personel ekranları | resepsiyon.html, yonetici.html |

### Örnek REST istekleri

Aşağıdaki yollar ortak **/api** adresine eklenir. Kimlik bilgisi gerektiren isteklerde tarayıcı JWT’yi Authorization başlığıyla gönderir.

| İşlem | Yöntem | Yol |
|---|---|---|
| Oturum açma | POST | /auth/login |
| Oda arama | GET | /prosedurler/bos-odalar |
| Kendi adına rezervasyon | POST | /rezervasyonlar/benim |
| Rezervasyon onayı | PUT | /rezervasyonlar/{id}/onayla |
| Misafir girişi | POST | /konaklamalar/giris |
| Hesabı görüntüleme | GET | /prosedurler/toplam-tutar/{konaklamaId} |
| Çıkış ve ödeme | POST | /konaklamalar/{id}/cikis |
| Aylık rapor | GET | /prosedurler/aylik-rapor |

### Oda arama isteğinin parametreleri

Arayüz, seçilen oda tipinin numarasını giriş ve çıkış tarihleriyle birlikte sunucuya gönderir. Çıkış tarihi giriş tarihinden sonra olmalıdır. Sunucu, uygun odaların listesini JSON biçiminde döndürür. Sonuç boşsa arayüz aynı ölçütler için oda bulunmadığını bildirir.

## 10. Yetkilendirme ve hata yönetimi

### Kimlik doğrulama ve yetki denetimi

Spring Security, bir isteğe izin verirken kullanıcının rolünü, isteğin yolunu ve HTTP yöntemini birlikte değerlendirir. Kullanıcı girişinde parola BCrypt ile doğrulanır. Başarılı girişin ardından sunucu, kullanıcının e-posta adresini ve rolünü içeren, bir saat geçerli bir JWT oluşturur.

Misafirin kendi rezervasyonlarını listeleme isteğinde sunucu, misafiri doğrulanmış oturum bilgisiyle belirler. Resepsiyon görevlisi giriş kaydı açarken de **KonaklamaController** görevli bilgisini oturumdan alır. Böylece giriş kaydı, işlemi yapan personelle ilişkilendirilir.

### İsteklerin değerlendirilmesi

| HTTP kodu | Örnek durum | Uygulamanın yanıtı |
|---|---|---|
| 400 | Giriş tarihi geçmişte kalmıştır. | Sunucu isteği reddeder. Tarih düzeltildikten sonra işlem yinelenebilir. |
| 401 | Oturum bilgisi eksik veya geçersizdir. | Kullanıcının oturum açması gerekir. |
| 403 | Misafir, yöneticiye ait aylık raporu ister. | Sunucu rapor verisini paylaşmaz. |
| 409 | Aynı oda için kesişen iki rezervasyon talebi vardır. | İlk kayıt korunur. Yeni talep için tarih veya oda değişikliği gerekir. |

### Çakışan rezervasyonun arayüzde gösterilmesi

101 numaralı oda için 31 Mart–2 Nisan tarihleri kayıtlıyken 1–3 Nisan aralığı ikinci kez talep edilirse iki kayıt 1 Nisan gecesinde kesişir. Veritabanındaki tetikleyici ikinci kaydı engeller. Uygulamanın hata yönetimi katmanı bu çakışmayı HTTP 409 yanıtına dönüştürür.

Ortak istek kodu, sunucunun gönderdiği açıklamayı okur. Misafir bu açıklamaya göre tarihini değiştirebilir veya aynı tarihler için başka bir oda seçebilir.

## 11. Örnek veriler ve indeksler

### Test verisinin dağılımı

Kurulum verisinde 5 oda tipi, 20 oda, 50 misafir ve 6 ek hizmet yer alır. Tarihsel rezervasyonlar, her biri 100 satır üreten iki sorguyla oluşturulur. İlk sorgu ilk 10 odayı, ikincisi kalan 10 odayı kullanır. Ayrıca kurulum gününde girişi ve çıkışı olan iki onaylı örnek eklenir.

Bu veriler farklı amaçlara hizmet eder. Ocak 2025 kayıtları sabit bir ay üzerinden sorgu karşılaştırması yapmayı sağlar. Güncel tarihli kayıtlar ise resepsiyonun o günkü giriş ve çıkış ekranını incelemek için kullanılır.

### İndeks tasarımı

| İndeks | Aranan veri | Tasarım gerekçesi |
|---|---|---|
| IX_Rezervasyon_Tarihler | Giriş ve çıkış tarihleri | OdaID ve Durum değerleri de indekse dahildir. Böylece tarih sorgusunun ihtiyaç duyduğu ek sütunlara ulaşılabilir. |
| IX_Misafir_Eposta | Misafir e-postası | Tek bir adresle profil ararken bütün misafir satırlarını taramaya alternatif sağlar. |
| UQ_Oda_OdaNumarasi | 101 numaralı oda | UNIQUE kısıtının oluşturduğu indeks kullanılır. Aynı sütun için ikinci bir indeks gerekmez. |

### Sorgu performansının karşılaştırılması

23_index_performans_test.sql, ocak ayı rezervasyonlarını, bir misafirin e-postasını ve 101 numaralı odayı önce taramayla, sonra ilgili indeksi kullanarak sorgular. SQL Server’da STATISTICS IO ile mantıksal okuma sayısı, STATISTICS TIME ile işlemci ve geçen süre izlenir.

Karşılaştırılan sorguların önce aynı satırları döndürmesi gerekir. Küçük veri kümelerinde süre milisaniye hassasiyetinde sıfır görünebilir. Bu durumda okunan sayfa sayısı ve yürütme planı karşılaştırılır. Betik erişim yöntemini zorladığından SQL Server’ın her koşulda aynı indeksi seçeceği sonucu çıkarılamaz.

## 12. Test senaryoları ve beklenen sonuçlar

### Veritabanı testleri

Veritabanı testleri, her işlemden sonra birbiriyle ilişkili kayıtların tutarlı kalıp kalmadığını kontrol eder. Aşağıdaki tablo, test betiklerindeki giriş koşullarını ve beklenen sonuçları özetler.

| Betik | Deneme | Beklenen sonuç |
|---|---|---|
| 13 | Aynı oda için kesişen tarihler girilir. | İkinci kayıt reddedilir. İlk rezervasyon korunur. |
| 14 | Konaklamaya gerçek giriş ve çıkış zamanı yazılır. | Oda girişte dolu, çıkışta temizlik durumuna geçer. |
| 15 | Rezervasyon ve ödeme kayıtları değiştirilir. | IslemLog tablosunda işlem türü ile ilgili kaydın numarası görünür. |
| 19 | Müsaitlik, hesap ve rapor yordamları çağrılır. | Oda listesi, tutar kalemleri ve seçilen ayın özeti kontrol edilir. |
| 21 | Önce geçersiz ödeme, ardından kartla çıkış denenir. | İlk deneme geri alınır. İkinci denemede tek ödeme ile çıkış tamamlanır. |
| 23 | Aynı filtreyle iki erişim yöntemi karşılaştırılır. | Satır kümeleri eşleşir. Okuma ve süre bilgileri ayrı değerlendirilir. |

### Uçtan uca işlem kontrolü

Postman koleksiyonunda altı gruba ayrılmış 28 istek bulunur. Rezervasyon oluşturulduğunda alınan kimlik, onay ve giriş işlemlerinde kullanılır. Girişle oluşan konaklama numarası ise ek hizmet ve ödeme kayıtlarını aynı misafir hesabına bağlar.

Çıkış denemesinde iki sonuç birlikte incelenir: Ödeme reddedilirse aktif konaklama açık kalmalıdır. Ödeme kabul edilirse yalnızca bir tahsilat kaydı oluşmalı ve oda temizlik durumuna geçmelidir. Temizlik kaydı tamamlandığında odanın durumu yeniden boş olmalıdır.

### Arayüz ekran görüntüleri

![Ana sayfa](gorseller/ana_sayfa.png)

*Ana sayfa*

![Giriş ekranı](gorseller/giris.png)

*Giriş ekranı*

![Oda arama ekranı](gorseller/oda_arama.png)

*Oda arama ekranı (oturum açmadan)*

![Misafirin rezervasyon listesi](gorseller/misafir.png)

*Misafirin rezervasyon listesi*

![Resepsiyon paneli: günlük giriş ve çıkışlar](gorseller/resepsiyon_gunluk.png)

*Resepsiyon paneli: günlük giriş ve çıkışlar*

![Resepsiyon paneli: giriş ve ek hizmet](gorseller/resepsiyon_islemler.png)

*Resepsiyon paneli: giriş ve ek hizmet*

![Resepsiyon paneli: çıkış, temizlik ve ödemeler](gorseller/resepsiyon_odemeler.png)

*Resepsiyon paneli: çıkış, temizlik ve ödemeler*

![Yönetici paneli](gorseller/yonetici.png)

*Yönetici paneli*

![Yönetici paneli: oda listesi](gorseller/yonetici_odalar.png)

*Yönetici paneli: oda listesi*

### Gerçekleşen test sonuçları

| Deneme | Gerçekleşen sonuç |
|---|---|
| Çakışan rezervasyon | 101 numaralı odada kesişen ikinci kayıt 50001 hatasıyla reddedildi. |
| Çıkış ve ödeme kaydı | 203 numaralı konaklamada 1.800 TL oda ve 700 TL kahvaltı için 2.500 TL nakit ödeme kaydedildi. |
| Aylık rapor | Aralık 2026: 21 oda, 7 dolu gece, %1,08 doluluk ve 14.000 TL gelir. |

![Çakışan rezervasyonun reddedilmesi](gorseller/test_cakisma.png)

*Çakışan rezervasyonun reddedilmesi*

![Başarılı check-out](gorseller/test_cikis.png)

*Başarılı check-out*

![Oluşan ödeme kaydı (203)](gorseller/test_odeme.png)

*Oluşan ödeme kaydı (203)*

![Aralık 2026 aylık raporu](gorseller/test_aylik_rapor.png)

*Aralık 2026 aylık raporu*

Test sırasında veritabanında, kurulum verisindeki 20 odadan farklı olarak 21 oda kayıtlıydı.

### Uygulama testi

Spring Boot içindeki **contextLoads** testi uygulama bileşenlerinin birlikte yüklenmesini denetler. SQL betikleri veri bütünlüğü kurallarını, Postman istekleri ise kullanıcı rollerinin ve birbirine bağlı işlemlerin davranışını sınar.

## 13. Uygulamanın çalıştırılması

### Çalışma ortamı

Projenin sunucu tarafı Java 21 ve Spring Boot ile geliştirilmiştir. Veriler Microsoft SQL Server’da saklanır. Web arayüzü HTML, CSS ve JavaScript dosyalarından oluşur. Yerel çalıştırmada önce veritabanı, ardından sunucu ve son olarak arayüz başlatılır.

### Veritabanı kurulumu

SQL Server Management Studio üzerinden SQL Server’a bağlanılır. İlk kurulum için **database/OtelRezervasyon_TamKurulum.sql** betiği boş bir ortamda çalıştırılır. Betik OtelRezervasyon veritabanını, tabloları, görünümleri, saklı yordamları ve tetikleyicileri oluşturur. Örnek verileri yüklenmiş mevcut bir veritabanında bu adım tekrarlanmaz.

### Spring Boot uygulaması

Backend projesi IntelliJ IDEA’da açılır. SQL Server bağlantı bilgileri **application.properties** dosyasında tanımlıdır. Bağlantı Windows kimlik doğrulaması (integratedSecurity=true) kullanır; bunun için Microsoft JDBC sürücüsünün kimlik doğrulama DLL dosyası gerekir. Veritabanı adı ve kimlik doğrulama yöntemi yerel SQL Server kurulumuyla eşleştirilir.

**OtelRezervasyonApplication** sınıfı çalıştırılır. Sunucu 8080 numaralı bağlantı noktasında istek almaya başladığında arayüzden gelen sorguları işleyebilir. Arayüz kullanıldığı sürece sunucu çalışır durumda kalır.

### Web arayüzü

VS Code’da **frontend** klasörü açılır. Live Server, 5500 numaralı bağlantı noktasında çalışacak şekilde ayarlanır. **index.html** dosyasına sağ tıklanarak **Open with Live Server** seçilir. Live Server ana sayfayı tarayıcıda otomatik olarak açar. Kullanıcı ana sayfadaki giriş bağlantısı üzerinden oturum açar. Sistem, hesabın rolüne göre ilgili paneli gösterir.

### Test hesapları

| Rol | E-posta biçimi |
|---|---|
| Misafir | Örnek: ada.yilmaz@example.com |
| Resepsiyon ve yönetici | Örnek: elif.özkan@otel.local (resepsiyon), onur.şimşek@otel.local (yönetici) |

Kurulum verisindeki bütün örnek hesapların test şifresi **OtelTest123!** olarak tanımlanmıştır.

### Bağlantı kontrolü

Misafir panelinde oda tipi ile giriş ve çıkış tarihleri seçilerek müsaitlik sorgusu gönderilir. Sunucu, SQL Server’dan dönen oda listesini tarayıcıya iletir. Bu işlem, kullanıcı oturumuyla birlikte arayüz, sunucu ve veritabanı bağlantısını kontrol eder.

## 14. Sınırlılıklar ve geliştirme önerileri

- Rezervasyon ekranında oda tipinin temel fiyatı gösterilir, hesap ise sezon fiyatına göre çıkarılır. İleride ekranda sezon fiyatına göre toplam tutar gösterilebilir.
- Oda bedeli gerçek çıkış zamanına göre değil, rezervasyon tarihlerine göre hesaplanır.
- Kart seçeneği yalnızca ödeme türünü kaydeder; banka entegrasyonu yoktur.
- Sunucu yeniden başlatıldığında kullanıcıların tekrar giriş yapması gerekir.

## 15. Sonuç

Bu projede misafirin oda aramasından çıkış sonrasındaki temizlik kaydına kadar otel işlemleri tek bir ilişkisel veritabanında bir araya getirilmiştir. Misafir, resepsiyon görevlisi ve yönetici aynı rezervasyon kaydını farklı amaçlarla kullanır. Misafir kendi talebini takip eder, resepsiyon konaklamayı yürütür, yönetici ise doluluk ve tahsilat bilgilerini inceler.

### Rezervasyon ve oda durumu

Rezervasyon tablosu planlanan tarihleri, Konaklama tablosu ise gerçekleşen giriş ve çıkış zamanlarını saklar. Bu ayrım, aynı gün içinde iki farklı misafirin aynı odayı kullanabileceği durumu açıklamaktadır. İlk misafirin ayrıldığı gün için yeni bir rezervasyon yapılabilir. Resepsiyonun ikinci misafiri odaya alabilmesi için temizlik kaydının da tamamlanması gerekir.

### Ödeme ve kayıt bütünlüğü

Çıkış zamanı, ödeme kaydı ve rezervasyon durumu tek bir veritabanı işlemi içinde güncellenir. Geçersiz ödeme türü nedeniyle tahsilat kaydedilemezse işlem geri alınır. Böylece ödeme kaydı oluşmadan rezervasyonun tamamlanması veya odanın temizlik listesine geçmesi önlenir.

### Yönetim raporlarının yorumu

101 numaralı odanın 31 Mart–2 Nisan tarihleri arasındaki konaklaması, doluluk ile tahsilatın neden ayrı hesaplandığını gösterir. Mart ve nisan aylarının her birine birer gece düşer. Konaklama ve kahvaltı bedelinin tamamı 2 Nisan’da ödendiğinde ise 4.400 TL yalnızca nisan ayının tahsilatına eklenir.

Rezervasyon tarihleri, gerçek giriş ve çıkış zamanları ile ödeme tarihinin ayrı alanlarda tutulması sayesinde resepsiyon günlük oda durumunu takip ederken yönetici aynı kayıtlardan aylık doluluk ve gelir bilgilerini elde eder.
