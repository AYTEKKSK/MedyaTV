# MedyaTV

Kendi iPhone'unuzda kullanacağınız, IPTV + tarayıcı + video uygulaması.

## Sekmeler

| Sekme | İçerik |
|---|---|
| **Ana Ekran** | Eklediğiniz oynatma listeleri (M3U), hazır video bağlantıları, hızlı erişim |
| **Favoriler** | Yıldızladığınız kanallar |
| **Navigasyon** | MapKit haritası, adres arama |
| **Keşfet** | YouTube, Google, Twitch, TikTok, Instagram, Vimeo, Dailymotion, iQIYI, HBO Max, Peacock, Paramount+, Crunchyroll, Rakuten Viki, Tubi + tam tarayıcı |
| **Ayarlar** | Dil, reklam kaldırma, yasal metinler, sürüm |

## Özellikler

- **M3U listesi ekleme**: URL girerek herhangi bir oynatma listesi eklenir
- **HLS oynatma**: `AVPlayer` ile canlı yayın oynatılır
- **Sistem medya kontrolleri**: kilit ekranından, kulaklıktan ve
  Apple CarPlay ekranından kumanda edilir
- **Favoriler**: yıldız işaretiyle kanal favorileri, kalıcı olarak saklanır
- **Gömülü tarayıcı**: `WKWebView` tabanlı, adres çubuğu ve ileri/geri
- **Kanal logoları**: uzaktan yüklenir, yüklenemezse baş harfler gösterilir
- **Mini oynatıcı**: alt çubuk üzerinde, tüm ekran oynatıcıya açılır
- **Koyu tema**, Apple'in yeşil vurgu rengi

## Gereksinimler

- macOS + Xcode 15+ (derlemek için)
- iPhone, iOS 17+
- Ücretsiz Apple ID yeterlidir (App Store'a gerek yok)
- **CarPlay için ayrıca**: Apple Developer Programı (99 $/yıl) ve CarPlay
  Audio entitlement başvurusu gerekir. Başvuru:
  https://developer.apple.com/contact/carplay
  Apple uygulamanın araçta CarPlay simgesi olarak görünmesine izin verir.

## Derleme

```bash
git clone https://github.com/<hesap>/MedyaTV.git
cd MedyaTV
open MedyaTV.xcodeproj
```

1. **Signing & Capabilities** → kendi Apple ID'nizi ek olarak seçin
2. **Bundle Identifier**'ı kendi benzersiz kimliğinizle değiştirin
   (varsayılan: `com.aytek.mediatv`)
3. iPhone simülatörü seçin ve **⌘R**

Kendi iPhone'unuza kurmak için: **⌘R** ile derleyin, sonra
**Xcode → Window → Devices and Simulators** veya **Product → Destination**
üzerinden iPhone'unuzu seçip çalıştırın. Ücretsiz Apple ID 7 günlük
profille imzalama yapar; sürekli kullanım için Apple ID'nizi
**Settings → Accounts** içinden ekleyin.

### GitHub Actions (bulut CI)

`.github/workflows/ios-build.yml` hazır. Depoyu push ettiğinizde
macOS runner'da otomatik derlenir.

## CarPlay

Uygulama `AVPlayer` + `MPNowPlayingInfoCenter` + `MPRemoteCommandCenter`
kullanır. Bu üçlü, Apple'ın belgelediği resmî CarPlay ses kontrol yoludur.

Entitlement onaylanmadan uygulama araçta CarPlay simgesi olarak **görünmez**.

## Not

Bu uygulama yalnızca **kendi telefonunuzda** kullanılmak üzere tasarlandı.
İçerik kaynakları kullanıcı tarafından eklenir; uygulama hiçbir
canlı yayın içeriği kendisi barındırmaz.
