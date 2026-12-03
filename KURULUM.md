# MedyaTV - Kurulum Yardimci

## Durum

| Bilesen | Durum |
|---|---|
| Kod | ✅ GitHub'a yuklendi, CI'da derleniyor |
| Xcode projesi | ✅ gecerli, `BUILD SUCCEEDED` |
| iPASide (iPhone'a IPA kurar) | ✅ kuruldu (v1.2.18) |
| iTunes web surumu | ✅ zaten vardi |
| iPhone USB baglantisi | ✅ bagli |
| **Uygulamaya ozel parola** | ⬜ **SIZDE** |
| **GitHub Secrets** | ⬜ **SIZDE** |
| **IPA uretimi** | ⬜ CI'da (secret'lardan sonra) |

## Adim 1 - Uygulamaya ozel parola

1. https://account.apple.com adresine girin
2. Sol menuden **Giris Yapma ve Guvenlik**
3. Asagi kaydirin, **Uygulamaya ozel parolalar** bolumune gidin
4. **+** isaretine tiklayin
5. Ad olarak `MedyaTV` yazin, **Olustur** deyin
6. Cikan `xxxx-xxxx-xxxx-xxxx` parolasini **kopyalayin**

> Bu parolayi sohbet icinde paylasmayin. Not edin, bir sonraki adimda
> GitHub Secrets'a kendiniz gireceksiniz.

## Adim 2 - GitHub Secrets

https://github.com/AYTEKKSK/MedyaTV/settings/secrets/actions

| Secret | Deger |
|---|---|
| `APPLE_ID` | iPhone'da kayitli olan Apple ID e-posta adresiniz |
| `APPLE_APP_SPECIFIC_PASSWORD` | Adim 1'de urettiginiz parola |
| `BUNDLE_ID` | `com.aytek.mediatv` |

**Team ID gerekmiyor** - ucretsiz Apple ID ile CI otomatik olarak
sertifika ve provisioning profile olusturabiliyor.

## Adim 3 - Derlemeyi baslatin

1. **Actions** sekmesi -> **iOS Build & IPA**
2. **Run workflow** -> yesil buton
3. `Cihaz derleme ve IPA` job'u calisir (3-6 dakika)
4. **Artifacts** -> `MedyaTV-ipa` -> **Download**

## Adim 4 - iPhone'a kurun (iPASide)

iPASide kurulu ve iPhone'unuz USB ile bagli.

1. iPASide'i acin (`C:\Users\aytek\AppData\Local\Programs\iPASide\iPASide.exe`)
2. **IPA** alanina indirdiginiz `MedyaTV.ipa` dosyasini birakin
3. **Apple ID** alanina e-posta adresinizi yazin
4. **Start** deyin
5. iPhone'da **Ayarlar -> Genel -> VPN ve Cihaz Yonetimi** -> Apple ID -> **Guven**
6. **Ayarlar -> Gizlilik ve Guvenlik -> Gelistirici Modu** -> acin

## 7 gun sonra

Ucretsiz Apple ID ile imzalanan uygulamanin profili 7 gun sonra dolar.
Cozum: Actions'tan workflow'u tekrar calistirip yeni IPA'yi indirin ve
iPASide ile tekrar kurun.

CarPlay icin ayrica Apple Developer Programi (99 $/yil) ve
https://developer.apple.com/contact/carplay adresinden **Audio**
entitlement basvurusu gerekiyor.
