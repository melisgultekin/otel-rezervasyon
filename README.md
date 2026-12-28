# 🏨 Otel Rezervasyon ve Konaklama Yönetim Sistemi

## 👥 Proje Ekibi

| Ad Soyad | Öğrenci No |
|---|---|
| Melis Gültekin | 455139 |
| Beyza Nur Balpetek | 455114 |

## 📌 Proje Hakkında

Bu proje, 2026-2027 dönemi Veritabanı Yönetim Sistemleri dersi kapsamında geliştirilmiştir.

Otel rezervasyon ve konaklama süreçlerini dijital ortamda yönetmeyi amaçlayan sistem; oda bilgilerinin, müşteri kayıtlarının ve rezervasyon işlemlerinin düzenli bir şekilde takip edilmesini sağlar. Resepsiyon, misafir girişinden ödeme ve temizlik kaydına kadar konaklamayı takip eder. Yönetici ise bu kayıtlardan aylık doluluk ve gelir raporu alır.

![Arvena Otel’in ana sayfasında kullanılan orman manzaralı otel görseli](frontend/images/otel1.png)

## 🛠️ Kullanılan Teknolojiler

| Katman | Teknoloji |
|---|---|
| Programlama Dili | Java 21 |
| Backend | Spring Boot, Spring Data JPA, Spring Security, JWT |
| Frontend | HTML, CSS, JavaScript |
| Veritabanı | Microsoft SQL Server (MSSQL) |
| Sürüm Kontrolü | Git, GitHub |

## ✨ Temel Özellikler

- 🏨 Otel ve oda bilgilerinin yönetilmesi
- 👤 Müşteri bilgilerinin kaydedilmesi
- 📅 Rezervasyon oluşturma ve rezervasyonları takip etme
- 🛏️ Oda müsaitlik durumunun kontrol edilmesi
- 💳 Ödeme bilgilerinin yönetilmesi
- 🔒 Verilerin tutarlılığının ve bütünlüğünün korunması
- 🛎️ Misafir giriş ve çıkış işlemlerinin gerçekleştirilmesi
- 🧹 Oda temizlik ve bakım durumlarının takip edilmesi
- 📊 Aylık doluluk ve gelir raporlarının oluşturulması

## 🔑 Kullanıcı Rolleri

| Rol | Panelde yapılabilen işlemler |
|---|---|
| **Misafir** | Tarih ve oda tipine göre müsait odaları arar, rezervasyon oluşturur, kendi rezervasyonlarını görüntüler ve iptal eder. |
| **Resepsiyon** | Rezervasyonları onaylar, günlük giriş ve çıkışları takip eder, konaklamaya ek hizmet ekler, ödemeyi kaydeder ve temizliği tamamlanan odayı yeniden kullanıma açar. |
| **Yönetici** | Odaları, oda tiplerini, sezon fiyatlarını, ek hizmetleri ve personeli yönetir. Seçtiği ayın doluluk ve gelir raporunu görüntüler. |

### Oda durumları

```mermaid
flowchart LR
    A[Boş] -->|Misafir girişi| B[Dolu]
    B -->|Çıkış ve ödeme| C[Temizlikte]
    C -->|Temizlik tamamlandı| A
    A -->|Bakıma alındı| D[Bakımda]
    D -->|Bakım tamamlandı| A
```

**Boş oda ile müsait oda arasındaki fark:** Oda bugün boş olsa bile yarın için ayrılmış olabilir. Sistem rezervasyon sırasında istenen tarih aralığını, misafir girişinde ise odanın o anki durumunu kontrol eder.

## 📋 İş Kuralları

- Giriş tarihi geçmişte olamaz. Çıkış tarihi girişten sonra olmalı ve kişi sayısı oda kapasitesini aşmamalıdır.
- Bakımdaki odaya rezervasyon yapılamaz. Aynı oda için çakışan rezervasyonlar ve aynı oda tipi için çakışan sezon fiyatları engellenir.
- Misafir girişi yalnızca onaylı rezervasyonun giriş gününde, oda boşsa yapılır. Sistem işlemi yapan personeli oturumdan belirler.
- Sistem, her gece için o tarihte geçerli sezon fiyatını kullanır. Çıkış gününü gece sayısına katmaz. Herhangi bir gece için fiyat eksikse hesaplamayı durdurur.
- Çıkışta konaklama, ödeme ve rezervasyon kayıtları tek bir veritabanı işlemi içinde güncellenir. İşlem başarısız olursa değişiklikler geri alınır.

## 🗄️ Veritabanı Tasarımı

Veritabanı, otel yönetim süreçlerini destekleyecek şekilde tasarlanmıştır. Tablolar arasındaki ilişkiler, birincil anahtarlar ve yabancı anahtarlar kullanılarak veri bütünlüğü sağlanmıştır.

[ER diyagramını aç](docs/OtelRezervasyon_ER_Diyagrami.drawio.png) · [Tam kurulum betiğini incele](database/OtelRezervasyon_TamKurulum.sql)

**13 tablo · 2 görünüm · 5 tetikleyici · 4 saklı yordam**

| SQL bileşeni | Projedeki görevi |
|---|---|
| `vw_BugunGirisCikis`, `vw_OdaDurumSonTemizlik` | Resepsiyona günün giriş ve çıkışlarını, oda durumlarını ve son temizlik bilgilerini sunar. |
| `sp_BosOdalar` | Tarih aralığına ve oda tipine göre müsait odaları listeler. |
| `sp_ToplamTutar` | Gecelik sezon fiyatlarını ve ek hizmet bedellerini ayrı ayrı hesaplayıp toplar. |
| `sp_CheckOut` | Ödemeyi kaydeder, konaklamayı kapatır ve rezervasyonu tamamlar. İşlem sırasında odanın durumu `Temizlikte` olur. |
| `sp_AylikRapor` | Seçilen ay için dolu gece sayısını, doluluk oranını ve toplam geliri hesaplar. |
| Tetikleyiciler | Rezervasyon ve sezon çakışmalarını önler, oda durumunu günceller, rezervasyon ve ödeme işlemlerini kayıt altına alır. |
| İndeksler | Rezervasyon tarihlerine ve misafir e-postasına göre yapılan aramaları destekler. |

<details>
<summary>Tabloları ve ilişkileri göster</summary>

| Alan | Tablolar |
|---|---|
| Kullanıcılar | `Kullanici`, `Misafir`, `Personel` |
| Odalar ve fiyatlandırma | `OdaTipi`, `Oda`, `SezonFiyati` |
| Rezervasyon ve konaklama | `Rezervasyon`, `Konaklama` |
| Hizmetler ve ödeme | `EkHizmet`, `KonaklamaHizmeti`, `Odeme` |
| Temizlik ve işlem geçmişi | `TemizlikKaydi`, `IslemLog` |

Bir oda tipi birden fazla odaya ve farklı dönemlere ait fiyatlara sahip olabilir. Bir konaklamada birden fazla ek hizmet kullanılabilir. `KonaklamaHizmeti` tablosu her hizmetin hangi konaklamada kaç kez kullanıldığını saklar.

![Otel rezervasyon sisteminin varlık-ilişki diyagramı](docs/OtelRezervasyon_ER_Diyagrami.drawio.png)

</details>

## 📁 Proje Yapısı

```text
otel-rezervasyon/
├── backend/       # Spring Boot uygulaması
├── frontend/      # HTML, CSS ve JavaScript dosyaları
├── database/      # SQL dosyaları ve veritabanı işlemleri
├── docs/          # Proje dokümantasyonu
├── postman/       # API test koleksiyonu ve yerel ortam ayarları
└── README.md      # Proje açıklaması
```

## 🚀 Kurulum

**Gereksinimler:** JDK 21, Microsoft SQL Server, SQL Server Management Studio (SSMS) ve VS Code Live Server. Backend’i IntelliJ IDEA veya projedeki Maven Wrapper ile çalıştırabilirsiniz.

### 1. Projeyi açın

GitHub’da **Code → Download ZIP** seçeneğiyle projeyi indirip arşivi çıkarın. Git kullanıyorsanız bunun yerine aşağıdaki komutları çalıştırın:

```bash
git clone https://github.com/melisgultekin/otel-rezervasyon.git
cd otel-rezervasyon
```

### 2. Veritabanını kurun

1. SSMS’i açın ve yerel SQL Server’a bağlanın.
2. [database/OtelRezervasyon_TamKurulum.sql](database/OtelRezervasyon_TamKurulum.sql) dosyasını açın.
3. Hiçbir satırı seçmeden **F5** tuşuna basın. Betik tamamlandığında **Veritabanları** klasörünü yenileyin. Listede `OtelRezervasyon` görünmelidir.

> [!IMPORTANT]
> İlk kurulumda yalnızca tam kurulum dosyasını bir kez çalıştırın. Numaralı dosyaları ayrıca çalıştırmayın. Veritabanınız zaten kuruluysa bu adımı atlayın.

### 3. Backend’i çalıştırın

IntelliJ IDEA’da **`backend`** klasörünü Maven projesi olarak açın ve proje için **JDK 21** seçin.

[application.properties](backend/src/main/resources/application.properties) dosyasında SQL Server adresi `127.0.0.1:1433`, veritabanı adı `OtelRezervasyon` ve kimlik doğrulama yöntemi Windows olarak ayarlanmıştır. SQL Server farklı bir port kullanıyorsa bağlantı adresini değiştirin.

`OtelRezervasyonApplication.java` dosyasını açıp **Run** düğmesine basın. Uygulama başladıktan sonra bu pencereyi açık bırakın.

<details>
<summary>IntelliJ yerine PowerShell ile çalıştırma</summary>

Projenin ana klasöründe PowerShell açın. Maven’ı ayrıca kurmadan şu komutları çalıştırabilirsiniz:

```powershell
cd backend
.\mvnw.cmd spring-boot:run
```

</details>

### 4. Arayüzü başlatın

VS Code’da **Dosya → Klasör Aç** ile projenin içindeki **`frontend`** klasörünü açın. `index.html` dosyasına sağ tıklayıp **Open with Live Server** seçeneğini kullanın.

| Sayfa | Yerel adres |
|---|---|
| Ana sayfa | <http://127.0.0.1:5500/index.html> |
| Giriş ekranı | <http://127.0.0.1:5500/giris.html> |
| REST API temel adresi | `http://127.0.0.1:8080/api` |

<details>
<summary>Bağlantı kurulamazsa kontrol edilecekler</summary>

- **Veritabanı bağlantısı:** SQL Server hizmetinin çalıştığını, TCP/IP bağlantısının açık olduğunu ve portun bağlantı adresiyle eşleştiğini kontrol edin.
- **Windows kimlik doğrulaması:** JDBC sürümü ve Java mimarisiyle uyumlu `mssql-jdbc_auth` DLL dosyasının JVM tarafından erişilebilir olduğunu kontrol edin.
- **Arayüz bağlantısı:** Backend’in 8080 portunda çalıştığını doğrulayın. Live Server için `127.0.0.1:5500` veya `localhost:5500` kullanın. HTML dosyasını çift tıklayarak açmayın.

</details>

## 👤 Demo Hesapları

Üç rol de [aynı giriş sayfasını](http://127.0.0.1:5500/giris.html) kullanır. Kurulumdan sonra SSMS’te aşağıdaki sorguyla **her rol için bir demo hesabı** listeleyin:

```sql
USE OtelRezervasyon;
GO
SELECT Rol, MIN(Eposta) AS DemoEposta
FROM dbo.Kullanici
GROUP BY Rol
ORDER BY Rol;
```

**Ortak yerel test şifresi:** `OtelTest123!`

> Personel e-postaları ad ve soyaddan üretilir. Türkçe karakterler değişebileceği için adresi sorgu sonucundan olduğu gibi kopyalayın. Bu hesaplar yalnızca yerel demo içindir.

### İlk deneme: Bir gecelik konaklama

1. **Misafir** hesabıyla giriş yapın. Giriş için bugünü, çıkış için yarını seçin. Müsait ve boş bir odayı ayırtıp rezervasyon numarasını not edin.
2. **Resepsiyon** hesabıyla rezervasyonu onaylayın. Misafir Girişi bölümüne rezervasyon numarasını girin. Odanın durumu `Dolu` olmalıdır.
3. Konaklama numarasıyla bir ek hizmet kaydedin. Hesaplanan oda ve hizmet tutarlarını kontrol edin. Çıkış ve ödeme işlemini tamamlayın. Odanın durumu `Temizlikte` olmalıdır.
4. Temizlik bölümünde odayı seçip temizliği yapan personelin numarasını girin. İşlemi tamamladığınızda oda yeniden `Bos` olmalıdır.
5. **Yönetici** hesabıyla ilgili ayın raporunu açıp doluluk oranını ve toplam geliri inceleyin.

> Örnek sezon fiyatları 2025–2027 dönemini kapsar. Bu aralığın dışındaki konaklamalar için yönetici panelinden ilgili oda tipine fiyat tanımlayın.

## 🔗 REST API

Temel adres: `http://127.0.0.1:8080/api`. Korumalı isteklerde giriş yanıtındaki JWT’yi `Authorization: Bearer <token>` başlığında gönderin.

| Metot | Yol | İşlem |
|---|---|---|
| `POST` | `/auth/login` | Oturum açma |
| `GET` | `/prosedurler/bos-odalar` | Giriş tarihi, çıkış tarihi ve oda tipine göre arama |
| `POST` | `/rezervasyonlar/benim` | Misafirin kendi adına rezervasyon oluşturması |
| `PUT` | `/rezervasyonlar/{id}/onayla` | Rezervasyonu onaylama |
| `POST` | `/konaklamalar/giris` | `rezervasyonId` ile giriş. Personel bilgisi oturumdan alınır. |
| `POST` | `/konaklamalar/{id}/cikis` | Çıkış ve ödeme kaydı (`odemeTuru=Nakit` veya `Kart`) |
| `GET` | `/prosedurler/aylik-rapor` | Yıl ve aya göre yönetici raporu |

## 🧪 Testler

| Deneme | Beklenen sonuç |
|---|---|
| Aynı oda ve kesişen tarihlerle ikinci bir rezervasyon oluşturma | İkinci kayıt reddedilir; ilk rezervasyon korunur. |
| Aynı oda tipine çakışan sezon fiyatı ekleme | API `409 Conflict` döndürür ve panel çakışma nedenini gösterir. |
| Yarın başlayacak onaylı rezervasyona bugün giriş yapma | Giriş reddedilir; konaklama kaydı açılmaz. |
| Bir konaklama için ikinci kez çıkış yapma | Yeni bir ödeme kaydı oluşmaz. |

**SQL Server** · Test veritabanında çalıştırılabilecek betikler:

[Rezervasyon](database/13_rezervasyon_test.sql) · [Konaklama](database/14_konaklama_test.sql) · [İşlem günlüğü](database/15_log_test.sql) · [Saklı yordamlar](database/19_procedure_test.sql) · [Çıkış ve geri alma](database/21_transaction_test.sql) · [İndeks performansı](database/23_index_performans_test.sql)

**Postman:** [API koleksiyonunu](postman/Otel_API.postman_collection.json) ve [yerel ortamı](postman/Otel_Yerel.postman_environment.json) içe aktarın. Koleksiyon; yetkilendirme, oda seçimi, çakışan rezervasyon, giriş, ödeme ve temizlik için **28 istek** içerir.

> [!WARNING]
> Koleksiyon veritabanına kayıt yazar. Yalnızca ayrı bir yerel test veritabanında çalıştırın. Ortam dosyasındaki hesap ve personel bilgilerini doldurun, `testOnayi` değerini `EVET` yapın ve koleksiyonu baştan sona tek turda çalıştırın.

## 📚 Ders Bilgisi

Ders: Veritabanı Yönetim Sistemleri

Dönem: 2026-2027
