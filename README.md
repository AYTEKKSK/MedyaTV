# MedyaTV

Kendi iPhone'unuzda kullanacağınız IPTV + tarayıcı + video uygulaması.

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
iPhone'unuza kurabilirsiniz. Kurulum iki aşamalı:

### Aşama 1 — CI'da IPA üretimi (GitHub)

**Gerekli: 2 bilgi**

**a) Uygulamaya özel parola**
1. https://account.apple.com adresine girin (zaten açık)
2. Sol menüden **Giriş Yapma ve Güvenlik**
3. Aşağı kaydırın → **Uygulamaya özel parolalar** → **+**
4. Bir ad verin (**MedyaTV** gibi) → **Oluştur**
5. `xxxx-xxxx-xxxx-xxxx` biçiminde 16 karakterli parolayı **kopyalayın**

> ⚠️ Bu parolayı **sohbet içinde paylaşmayın**. Not edin, GitHub
> Secrets'a kendiniz girin.

**b) Apple ID e-posta adresiniz**

Ekran görüntünüzde iki adres görünüyor: `artigroup@yandex.com` ve
`aytekozdemir@icloud.com`. **iPhone'unuzda hangisiyle giriş yaptıysanız
onu kullanın.** (Apple ID'niz tek bir hesaptır, iki e-posta adresi vardır.)

**Secret'ları ekleyin**

https://github.com/AYTEKKSK/MedyaTV/settings/secrets/actions

| Secret | Değer |
|---|---|
| `APPLE_ID` | iPhone'da kayıtlı Apple ID e-posta adresi |
| `APPLE_APP_SPECIFIC_PASSWORD` | Uygulamaya özel parola |
| `BUNDLE_ID` | `com.aytek.mediatv` (veya kendi kodunuz) |

> **Team ID gerekmiyor.** Ücretsiz Apple ID'de "Üyelik ayrıntıları"
> bölümü bulunmadığı için Team ID'yi Xcode'den okumak zorunda kalırdınız.
> CI, `-allowProvisioningUpdates` ile Apple'ın portal üzerinden otomatik
> sertifika ve profil oluşturmasına izin veriyor.

**Derlemeyi başlatın**

1. **Actions** sekmesi → **iOS Build & IPA**
2. **Run workflow** → yeşil buton
3. `Cihaz derleme ve IPA` job'u çalışır (≈3-6 dakika)
4. Bittiğinde **Artifacts** → `MedyaTV-ipa` → **Download**

### Aşama 2 — iPhone'a kurulum (Sideloadly)

Sideloadly Windows'ta çalışır, Apple ID'nizi kullanarak IPA'yı kendisi
imzalar. Team ID'ye gerek yoktur.

**1. Sideloadly kurun** — https://sideloadly.io → **Windows**

**2. iTunes & iCloud web sürümü gerekli**
Sideloadly Microsoft Store sürümlerini desteklemez. Mevcut Apple
Mobile Device Support / iTunes'i kontrol edin:

```bash
# iTunes'un Store surumu kurulu mu?
Get-ItemProperty HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\* |
  Where-Object DisplayName -match 'iTunes' | Select-Object DisplayName, DisplayVersion
```

Store sürümü varsa kaldırın ve **web sürümünü** kurun:
- iTunes 64-bit: https://www.apple.com/itunes/download/win64
- iCloud: https://www.apple.com/icloud/ (Windows sürümü)

**3. IPA'yı kurun**
1. Sideloadly'ı açın
2. **iPhone'u USB ile bağlayın**, ekranı açık olsun, "Bu bilgisayara
   güven" onayını verin
3. **IPA** alanına indirdiğiniz `MedyaTV.ipa` dosyasını sürükleyin
4. **Apple ID** alanına e-posta adresinizi yazın
5. **Start** deyin

**4. iPhone'da güven**
- **Ayarlar → Genel → VPN ve Cihaz Yönetimi** → Apple ID'nize dokunun → **Güven**
- **Ayarlar → Gizlilik ve Güvenlik → Geliştirici Modu** → açın, yeniden başlatın

### 7 gün sonra

Ücretsiz Apple ID ile imzalanan uygulamaların profili **7 gün sonra**
dolar ve açılmaz. Çözüm: Actions'tan workflow'u tekrar çalıştırın,
yeni IPA'yı indirip Sideloadly ile tekrar kurun (3 dakika).

Ücretli Apple Developer Programı (99 $/yıl) bu sınırı kaldırır **ve**
CarPlay entitlement'ı için zaten gerekli.

## Alternatif: AltStore / SideStore

Sideloadly yerine **SideStore** kullanabilirsiniz — uygulamayı
telefonunuzun kendisi yeniler, bilgisayar gerekmez (kurulum bir kez).

## CarPlay

Uygulama `AVPlayer` + `MPNowPlayingInfoCenter` + `MPRemoteCommandCenter`
kullanır — Apple'ın resmî CarPlay ses kontrol yolu budur.

Araçta CarPlay simgesi olarak **görünmesi** için:

1. **Apple Developer Programı**'na katılın (99 $/yıl)
2. https://developer.apple.com/contact/carplay → **Audio** kategorisiyle
   entitlement başvurusu
3. Apple onayladığında `com.apple.developer.carplay-audio` entitlement'ı
   hesabınıza eklenir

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
