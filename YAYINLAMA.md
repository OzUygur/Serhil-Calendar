# Kalindar'ı yayınlama rehberi (Hostinger VPS KVM 2)

Bu rehber uygulamayı üç yerde yayına almayı adım adım anlatır:

1. **Web + eşitleme sunucusu**: Hostinger VPS'inizde, kendi alan adınızla ve HTTPS ile. Bu adım tek komutla yapılır.
2. **Android**: Google Play.
3. **iOS**: App Store.

```
 Telefon (Android/iOS) ─┐
 Tablet / Bilgisayar ───┼──HTTPS──▶  VPS: Caddy (sertifika + web uygulaması)
 Tarayıcı (web) ────────┘                    └─ /api ─▶ Kalindar sunucusu (Dart) ─▶ SQLite (deploy/data)
```

Uygulama **çevrimdışı önceliklidir**: her şey önce cihazda saklanır. Kullanıcı giriş yaptığında veriler sunucu üzerinden cihazlar arasında eşitlenir. Paylaşılan takvimler de bu sunucu üzerinden çalışır.

---

## 0. Gerekenler

| Ne | Not |
|---|---|
| Hostinger VPS KVM 2 | 2 vCPU / 8 GB RAM yeterli. İşletim sistemi şablonu olarak **Ubuntu 24.04** seçin. |
| Bir alan adı | Örnek: `takvim.serxillar.com`. Bir alt alan adı da olur. |
| Bilgisayarınızda SSH | Windows'ta PowerShell'deki `ssh`, macOS ve Linux'ta Terminal yeterli. |
| Google Play geliştirici hesabı | Tek seferlik 25 $. |
| Apple Developer Program | Yıllık 99 $. Derleme için bir Mac gerekir; Mac yoksa Codemagic gibi bir bulut hizmeti kullanılabilir. |

---

## 1. DNS: alan adını VPS'e yönlendirin

1. hPanel'de **VPS → Genel Bakış** bölümünden sunucunun **IPv4** adresini kopyalayın.
2. **Alan adları → DNS / Nameserver** bölümüne gidin ve şu kaydı ekleyin:
   - Tür: `A`
   - Ad: `takvim` (ya da kök alan adı için `@`)
   - Değer: VPS IP adresi
   - TTL: 300
3. Birkaç dakika bekleyin. Kontrol için bilgisayarınızda `nslookup takvim.serxillar.com` çalıştırın; VPS IP'si görünmelidir.

> hPanel'de **VPS → Güvenlik duvarı** açıksa 22, 80 ve 443 (TCP) portlarına izin verin. Kurulum betiği sunucunun kendi güvenlik duvarını (ufw) zaten ayarlar.

## 2. Proje dosyalarını VPS'e yükleyin

**Seçenek A: GitHub (önerilen, güncellemesi kolay)**

Projeyi özel (private) bir GitHub deposuna gönderin. Ardından VPS'te:

```bash
ssh root@VPS_IP
```

```bash
git clone https://github.com/KULLANICI/kalindar.git /opt/kalindar
```

**Seçenek B: Doğrudan kopyalama**

Kendi bilgisayarınızda, proje klasörünün bir üstünden çalıştırın:

```bash
scp -r kalindar root@VPS_IP:/opt/kalindar
```

## 3. Tek komutla kurulum

VPS'te:

```bash
sudo bash /opt/kalindar/deploy/setup-vps.sh takvim.serxillar.com siz@ornek.com
```

Betik şunları yapar:

- Sistemi günceller ve otomatik güvenlik güncellemelerini açar.
- Docker'ı kurar.
- Güvenlik duvarını yalnızca SSH, HTTP ve HTTPS'e izin verecek şekilde ayarlar ve fail2ban'ı kurar.
- `deploy/.env` dosyasını rastgele bir `JWT_SECRET` ile oluşturur.
- DNS kaydını kontrol eder.
- Web uygulamasını ve sunucuyu derleyip başlatır. İlk derleme 5–10 dakika sürer.
- Her gece 03:30'da veritabanı yedeği alacak şekilde ayarlar.

Kurulum bittikten sonra:

- `https://takvim.serxillar.com`: web uygulaması. Telefonda "Ana ekrana ekle" ile uygulama gibi de kullanılabilir.
- `https://takvim.serxillar.com/api/health`: `{"ok":true}` dönmelidir.
- `https://takvim.serxillar.com/privacy`: gizlilik politikası. Mağazalar bu adresi ister.

HTTPS sertifikası Let's Encrypt'ten otomatik alınır ve kendiliğinden yenilenir.

**Kayıtları kapatmak (isteğe bağlı):** kendi hesaplarınızı ve öğrenci veya çalışan hesaplarını açtıktan sonra yeni kayıtları kapatabilirsiniz. `deploy/.env` içinde `ALLOW_REGISTRATION=false` yapın, ardından:

```bash
cd /opt/kalindar/deploy && docker compose up -d
```

## 4. Günlük işletim

| İş | Komut (VPS'te, `cd /opt/kalindar/deploy`) |
|---|---|
| Durum | `docker compose ps` |
| Günlükler | `docker compose logs -f --tail 100` |
| Güncelleme (yeni kod) | `./update.sh` (önce yedek alır, `git pull` yapar, yeniden derler) |
| Elle yedek | `./backup.sh` (dosya `deploy/data/backups/` altına yazılır, 14 gün saklanır) |
| Yedeği bilgisayara indirme | `scp root@VPS_IP:/opt/kalindar/deploy/data/backups/*.gz .` |

**Yedekten geri yükleme:**

```bash
docker compose stop api
gunzip -c data/backups/kalindar-TARIH.db.gz > data/kalindar.db
rm -f data/kalindar.db-wal data/kalindar.db-shm
chown 10001:10001 data/kalindar.db
docker compose start api
```

> Yedekleri ara sıra VPS dışına da indirin. Hostinger'ın haftalık VPS anlık görüntüsü (snapshot) ek bir güvencedir.

---

## 4b. "Uygulamayı yükle" düğmesi ve Android APK

Web sürümünde Bugün ekranının üst köşesinde, menüde ve Ayarlar'da **Uygulamayı yükle** düğmesi vardır:

- **Android (Chrome) ve bilgisayar (Chrome/Edge):** "Yükle"ye basınca tarayıcının kurulum penceresi açılır. Uygulama ana ekrana veya masaüstüne simgesiyle eklenir ve kendi penceresinde açılır.
- **iPhone/iPad:** Safari bu düğmeyi desteklemediği için ekranda 3 adımlık tarif gösterilir (Paylaş → Ana Ekrana Ekle → Ekle).
- **Android APK (isteğe bağlı):** Sunucuda APK oluşturursanız aynı pencerede **Android için indir (APK)** düğmesi de çıkar. APK yoksa bu düğme görünmez.

APK'yı sunucuda oluşturmak için (ilk sefer 15-25 dakika sürer, Android SDK indirilir):

```bash
cd /opt/kalindar/deploy && bash build-apk.sh
```

APK `https://ALAN-ADINIZ/download/serhil-calendar.apk` adresinden yayınlanır. Uygulamayı her güncellediğinizde (`git pull` sonrası) bu komutu yeniden çalıştırın.

**Önemli:** İlk çalıştırmada `deploy/android-signing/` klasöründe bir imza anahtarı oluşturulur. Bu klasörün yedeğini alın ve kimseyle paylaşmayın. Telefonlar bir güncellemeyi ancak aynı anahtarla imzalanmışsa kabul eder; anahtar kaybolursa kullanıcıların uygulamayı silip yeniden kurması gerekir.

## 5. Android: Google Play

1. **Uygulama kimliği:** yayından önce `com.kalindar.kalindar` kimliğini size ait bir kimlikle değiştirin, örneğin `com.serxillar.kalindar`. Değiştirilecek yerler:
   - `android/app/build.gradle.kts` içindeki `applicationId`
   - iOS'ta Xcode'daki Bundle Identifier

   Yayından sonra bu kimlik bir daha değiştirilemez.
2. **İmza anahtarı** (bir kez oluşturulur; dosyayı ve şifreleri asla kaybetmeyin):

   ```bash
   keytool -genkey -v -keystore ~/kalindar-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

   Ardından `android/key.properties.example` dosyasını `android/key.properties` adıyla kopyalayıp doldurun. Bu dosya git'e girmez.
3. **Derleme** (Flutter kurulu bir bilgisayarda):

   ```bash
   flutter build appbundle --release --dart-define=KALINDAR_API=https://takvim.serxillar.com
   ```

   Çıktı: `build/app/outputs/bundle/release/app-release.aab`.
4. **Play Console** (play.google.com/console):
   - Uygulama oluşturun.
   - Mağaza kaydını doldurun: başlık, açıklama, ekran görüntüleri. `test/screenshots/` içindeki ekran görüntüleri başlangıç olarak kullanılabilir.
   - Gizlilik politikası URL'si olarak `https://ALANADINIZ/privacy` adresini girin.
   - Veri güvenliği formunu doldurun: e-posta, ad ve kullanıcı içeriği toplanır, şifreli aktarılır, kullanıcı silebilir, üçüncü taraflarla paylaşılmaz.
   - İçerik derecelendirmesi anketini doldurun.
   - AAB'yi önce **Dahili test** kanalına yükleyin.
   - Yeni kişisel geliştirici hesaplarında üretime geçmeden önce en az 12 test kullanıcısıyla 14 günlük **kapalı test** zorunludur.
5. **Hazır CI:** `.github/workflows/build.yml` her gönderimde testleri çalıştırır ve APK/AAB üretir. Kurulum:
   - Depo ayarlarında **Variables** altına `KALINDAR_API=https://ALANADINIZ` ekleyin.
   - **Secrets** altına `ANDROID_KEYSTORE_BASE64` (değeri `base64 -w0 kalindar-upload.jks` çıktısı), `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` ve `ANDROID_KEY_PASSWORD` ekleyin.

   Derlenen dosyalar Actions sayfasında **Artifacts** altında çıkar.

> Hızlı deneme için `flutter build apk --release --dart-define=KALINDAR_API=https://ALANADINIZ` ile bir APK üretip telefonlara doğrudan da kurabilirsiniz.

## 6. iOS: App Store

1. developer.apple.com'da şunları oluşturun:
   - Bundle ID (ör. `com.serxillar.kalindar`)
   - Widget için `com.serxillar.kalindar.KalindarWidget`
   - Ortak bir **App Group** (`group.com.serxillar.kalindar`). Bu ad iki yerde tanımlıdır ve değiştirirseniz ikisinde de güncelleyin: `ios/KalindarWidget/KalindarWidget.swift` içindeki `appGroup` ve `lib/services/integrations_service.dart` içindeki `appGroupId`.
2. Mac'te `ios/Runner.xcworkspace` dosyasını Xcode ile açın. **Signing & Capabilities** altında takımınızı seçin ve App Group'u ekleyin.
3. Derleyin:

   ```bash
   flutter build ipa --release --dart-define=KALINDAR_API=https://takvim.serxillar.com
   ```

   Çıktı: `build/ios/ipa/*.ipa`. Bunu **Transporter** uygulamasıyla ya da Xcode Organizer'dan yükleyin.
4. App Store Connect'te:
   - Uygulama gizlilik bilgilerini doldurun.
   - Gizlilik URL'sini `/privacy` olarak girin.
   - TestFlight ile test edin, ardından incelemeye gönderin.

   Apple'ın şartı olan **uygulama içinden hesap silme** özelliği hazırdır: Hesap ve eşitleme → Hesabı sil.
5. Mac yoksa Codemagic veya GitHub Actions macOS + fastlane ile imzalı derleme yapılabilir. CI dosyasındaki `ios` işi şimdilik yalnızca imzasız derleme kontrolü yapar.

---

## 7. Sık karşılaşılan sorunlar

| Belirti | Çözüm |
|---|---|
| Tarayıcıda sertifika hatası veya site açılmıyor | DNS A kaydı VPS IP'sini gösteriyor mu? Kontrol edip `docker compose logs web` çıktısına bakın. DNS düzeldikten sonra `docker compose restart web`. |
| Uygulamada "Sunucuya ulaşılamıyor" | Giriş ekranındaki sunucu adresini kontrol edin. Mobil derlemeyi `--dart-define=KALINDAR_API=...` ile yaptınız mı? |
| Derleme bellek hatası | Betik 2 GB takas (swap) alanı ekler. KVM 2'de yeterlidir. |
| "Bu sunucuda yeni kayıt kapalı" | `.env` içinde `ALLOW_REGISTRATION=true` yapın, ardından `docker compose up -d`. |
| Şifreyi unuttum | Hesap ayarlarından şifre değiştirilebilir. Unutulan şifre için e-posta ile sıfırlama henüz yoktur (aşağıya bakın). |

## 8. Bilinen sınırlamalar ve sonraki adımlar

- **Eşitleme anlık itme (push) yerine yoklama ile çalışır:** uygulama açıkken 2 dakikada bir, ön plana gelince ve her değişiklikten 3 sn sonra eşitlenir. Paylaşılan takvim değişiklikleri birkaç saniye ile 2 dakika arasında görünür.
- **E-posta ile şifre sıfırlama yok.** Bunun için bir SMTP servisi gerekir; Hostinger e-postası kullanılabilir.
- **Çakışmalarda kayıt düzeyinde "son yazan kazanır" kuralı geçerlidir.** İki cihaz aynı kaydı aynı anda düzenlerse son kaydedilen geçerli olur.
- **Tek sunucu, tek SQLite dosyası.** Birkaç bin kullanıcıya kadar rahat yeter; daha büyük ölçekte PostgreSQL'e geçilebilir.
