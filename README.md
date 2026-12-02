# MedyaTV

Kendi iPhone'unuzda kullanacağınız IPTV + tarayıcı + video uygulaması.

![Sekmeler](https://img.shields.io/badge/tabs-5-green)

## Sekmeler

| Sekme | İçerik |
|---|---|
| **Ana Ekran** | Eklediğiniz oynatma listeleri (M3U), hazır video bağlantıları, hızlı erişim |
| **Favoriler** | Yıldızladığınız kanallar |
| **Navigasyon** | MapKit haritası, adres arama |
| **Keşfet** | YouTube, Google, Twitch, TikTok, Instagram, Vimeo, Dailymotion, iQIYI, HBO Max, Peacock, Paramount+, Crunchyroll, Rakuten Viki, Tubi + tam tarayıcı |
| **Ayarlar** | Dil, reklam kaldırma, yasal metinler, sürüm |

## Özellikler

- **M3U listesi ekleme** — URL girerek herhangi bir oynatma listesi
- **HLS oynatma** — `AVPlayer` ile canlı yayın
- **Sistem medya kontrolleri** — kilit ekranından, kulaklıktan ve
  Apple CarPlay ekranından kumanda
- **Favoriler** — yıldız işareti, kalıcı olarak saklanır
- **Gömülü tarayıcı** — `WKWebView`, adres çubuğu + ileri/geri
- **Kanal logoları** — uzaktan yüklenir, yoksa baş harfler gösterilir
- **Kanal arama** — grup bazlı listeleme, arama çubuğu
- **Mini oynatıcı** — alt çubuk üzerinde, tam ekran açılır
- **Koyu tema**, yeşil vurgu

## Ücretsiz kurulum (Mac'siz)

GitHub Actions macOS runner'ı kullanır — **makinenizde Mac olmadan**
iPhone'unuza kurabilirsiniz.

### 1. Apple ID hazırlığı

Ücretsiz Apple ID yeterlidir. İki bilgi gerekiyor:

**a) Uygulamaya özel parola**
1. https://account.apple.com adresine girin
2. **Giriş ve güvenlik → Uygulamaya özel parolalar**
3. **+** ile yeni bir parola oluşturun (örn. `abcd-efgh-ijkl-mnop`)
4. Bu parolayı bir yere not edin — bir daha göremezsiniz

**b) Team ID**
1. https://developer.apple.com/account adresine girin
2. Üstte **Üyelik ayrıntıları** (Membership Details) tıklayın
3. **Team ID** 10 karakterlik bir kod (örn. `ABCDE12345`)

### 2. GitHub Secrets

https://github.com/AYTEKKSK/MedyaTV/settings/secrets/actions adresine gidin
ve **New repository secret** ile şunları ekleyin:

| Secret | Değer |
|---|---|
| `APPLE_ID` | Apple ID e-posta adresiniz |
| `APPLE_APP_SPECIFIC_PASSWORD` | Uygulamaya özel parola (yukarıda) |
| `APPLE_TEAM_ID` | 10 karakterlik Team ID |
| `BUNDLE_ID` | `com.aytek.mediatv` (veya kendi benzersiz kodunuz) |

> Şifrenizi sohbet içinde paylaşmayın. Bu alanlar şifrelidir ve
> GitHub loglarında görünmez.

### 3. Derlemeyi başlatın

1. **Actions** sekmesi → **iOS Build & IPA**
2. **Run workflow** → yeşil buton
3. `Cihaz derleme ve IPA` job'u çalışacak (≈3-5 dakika)
4. Bittiğinde job çıktısında **Artifacts** bölümünde `MedyaTV-ipa`
   dosyası olacak → **Download**

### 4. iPhone'a kurun

**Yöntem A — Apple Configurator (kolay, önerilen)**

1. **Apple Devices** uygulamasını iPhone ile **Windows'a** bağlayın
   (Windows'ta zaten yüklüydü)
2. https://apps.apple.com/app/apple-devices/id1026069790 adresinden indirin
3. iPhone'u **USB ile** bağlayın
4. Apple Devices'ta **iPhone → Ayarlar → Profil** bölümünden
   indirdiğiniz `.ipa` dosyasını seçin
5. **Kur** deyin

**Yöntem B — iPhone'dan (En kolay)**

1. IPA dosyasını **AirDrop** ile iPhone'a gönderin ya da
   **Dosyalar** uygulamasına kaydedin
2. **Files → IPA dosyasına dokunun** → **Paylaş** → **Uygulamayı yükle**
3. İlk açılışta **Ayarlar → Genel → VPN ve Cihaz Yönetimi** →
   Apple ID'nize dokunun → **Güven**

**Yöntem C — iMazing / AltStore**

1. iMazing (ücretsiz) → **Apps → Add App → MedyaTV.ipa**

### 5. 7 gün sonra

Ücretsiz Apple ID ile imzalanan uygulamalar **7 gün sonra** süresi
dolar ve açılmaz. Çözüm: Actions'tan workflow'u tekrar çalıştırın
ve yeni IPA'yı tekrar kurun. Ücretli Apple Developer hesabı bu sorunu
tamamen ortadan kaldırır.

## CarPlay

Uygulama `AVPlayer` + `MPNowPlayingInfoCenter` + `MPRemoteCommandCenter`
kullanır — Apple'ın resmî CarPlay ses kontrol yolu budur.

Araçta CarPlay simgesi olarak **görünmesi** için ayrıca:

1. **Apple Developer Programı**'na katılın (99 $/yıl)
2. https://developer.apple.com/contact/carplay adresinden **Audio**
   kategorisiyle entitlement başvurusu yapın
3. Apple onayladığında `com.apple.developer.carplay-audio`
   entitlement'ı hesabınıza eklenir

## Not

Uygulama yalnızca **kendi telefonunuzda** kullanılmak üzere tasarlandı.
İçerik kaynakları kullanıcı tarafından eklenir; uygulama hiçbir canlı
yayın içeriğini kendisi barındırmaz.

## Geliştirme

```bash
git clone https://github.com/AYTEKKSK/MedyaTV.git
cd MedyaTV
open MedyaTV.xcodeproj
```

Mac'te Xcode ile açın. Değişiklik yapıp push ederseniz CI kendiliğinden
derler.
