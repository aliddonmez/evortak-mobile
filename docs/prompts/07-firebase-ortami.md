# EV-07 — Ayrı Firebase ortamı ve iOS çalışma zamanı

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Mevcut kod/kayıttan geriye dönük uzlaştırıldı; bu metinlerin geçmişte çalıştırıldığı iddia edilmez.

Gerçek geçmiş: DEV-006, DEV-007, DEV-008, DEV-009. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Ayrı Firebase ortamı ve iOS çalışma zamanı için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **UR-01 altyapısı; DR-01, DR-04, DR-05**. [Ortak bağlam](kayitlar/KUME-DIZINI-onceki.md), [mimari](../onceki-belgeler/03-teknik-mimari.md), [veri](../onceki-belgeler/04-veri-modeli.md), [yetki](../onceki-belgeler/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

## Sıralı promptlar

Ortak bağlamı ve referans belgelerin kullanılan sürümünü her uygulama kaydına ekle. Aşağıdaki adımları sırayla, her adımın çıktısını inceleyerek uygula.

### P-EV-07.1 — Ortamı doğrula

```text
Mevcut Flutter projesinin iOS kaydını ayrı evortak-flutter Firebase ortamında
com.evortak.evortakMobile bundle kimliğiyle uzlaştır. FlutterFire Core/Auth
bağımlılıklarını lock'a bağla. Yerel firebase_options.dart ve Apple plist'i
Git dışı ortam yapılandırması olarak tut; Swift canlı projesini değiştirme.
CLI oturum yetkisini kullanıcı tamamlar; token isteme. Üretilen yapılandırma
varlığı online CRUD başarısı değildir. AC-EV-07.3/4.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-07.2 — iOS çalışmasını ayır

```text
initializeFirebase beklenen proje ve iOS ortamını denetlesin; desteklenmeyen
veya yanlış ortamı başarı saymasın. iOS simülatöründe normal imza ve Runner-
Simulator entitlement'ı ile build/kurulum kanıtını ayrı kaydet. Keychain -34018/
17995 hatasını yanlış şifre gibi sunma. FirebaseStartup hata/retry/kişisel devam
sunumunu EV-01 ile bağla. Android yapılandırması veya Firestore rules henüz
yoksa açık bırak; servis/deploy oluşturma. AC-EV-07.1/2/3/4.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

## Kabul kriterleri

| Kimlik | Ölçülebilir koşul | Kontrol / kanıt yolu |
|---|---|---|
| AC-EV-07.1 | SDK hatası yeniden deneme veya açıkça kişisel devam durumuna gider. | test/firebase_startup_test.dart |
| AC-EV-07.2 | iOS çalışma zamanı için normal imzalı derleme/başlangıç kanıtı bulunur. | docs/dogrulama/DEV-009.md; önceki kontrol |
| AC-EV-07.3 | Android ve online CRUD doğrulanmadı olarak ayrı kalır. | Belge kontrolü; uygulama testi değildir |
| AC-EV-07.4 | Core ve Auth adaptörü yalnız beklenen Flutter proje kimliğiyle bağlanır; SDK seçenekleri ve plist yerel kurulum gerektirir. | [Tekil kanıt eşleştirmesi](../onceki-belgeler/PDD-ESLESTIRME.md) |

## Kapsam dışı

Swift ortamını değiştirme, deploy, Android tamamlanması veya Firestore kurulmuş iddiası.

## Çıktılar

- [lib/core/data/firebase_runtime.dart](../../lib/core/data/firebase_runtime.dart)
- [lib/app/firebase_startup.dart](../../lib/app/firebase_startup.dart)
- [pubspec.yaml](../../pubspec.yaml)
- [ios/Runner/Runner-Simulator.entitlements](../../ios/Runner/Runner-Simulator.entitlements)

- [lib/features/account/data/firebase_auth_repository.dart](../../lib/features/account/data/firebase_auth_repository.dart)
- [test/firebase_startup_test.dart](../../test/firebase_startup_test.dart)
- [test/account_view_model_test.dart](../../test/account_view_model_test.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../onceki-belgeler/PDD-ESLESTIRME.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi. Bu metinler geriye dönük hazırlanmıştır; gerçek eski DEV kayıtlarının yerine geçmez.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

EV-00 paketine yetkili yerel seçeneklerle Firebase başlangıcını ekle. SDK hazır değilse doğrulanmış ortak alan açılmaz.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-006](kayitlar/DEV-006-firebase-ios-yapilandirma.md) · [DEV-007](kayitlar/DEV-007-flutterfire-kurulum.md) · [DEV-008](kayitlar/DEV-008-firebase-baslangic.md) · [DEV-009](kayitlar/DEV-009-hesap-aktarimi.md) · [DEV-013](kayitlar/DEV-013-flutter-pdd-tam-denetim.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-07.1 | [firebase_runtime.dart](../../lib/core/data/firebase_runtime.dart) |
| P-EV-07.2 | [firebase_startup.dart](../../lib/app/firebase_startup.dart), [Info.plist](../../ios/Runner/Info.plist) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-006](../dogrulama/DEV-006.md) · [DEV-007](../dogrulama/DEV-007.md) · [DEV-008](../dogrulama/DEV-008.md) · [DEV-009](../dogrulama/DEV-009.md) · [DEV-013](../dogrulama/DEV-013.md)
