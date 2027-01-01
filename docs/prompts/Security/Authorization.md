# Erişim ve yetki

- Ev yönetimi, devir ve arşiv · [EV-16](../Modules/Household/base.md#ev-16) · [EV-38](../Modules/Household/authz.md#ev-38) · [EV-41](../Modules/Household/authz.md#ev-41)
- Görev ve alışveriş · [EV-19](../Modules/Tasks/authz.md#ev-19) · [EV-26](../Modules/Shopping/authz.md#ev-26)
- Finans ve belgeler · [EV-31](../Modules/Expenses/base.md#ev-31) · [EV-39](../Modules/Expenses/base.md#ev-39) · [EV-45](../Modules/Expenses/authz.md#ev-45) · [EV-46](../Modules/Expenses/base.md#ev-46) · [EV-47](../Modules/Expenses/base.md#ev-47)
- Alıcıya özel bildirim · [EV-36](../Modules/Notifications/base.md#ev-36)

<a id="ev-07"></a>

<!-- Önceki kaynak: docs/prompts/07-firebase-ortami.md -->

# EV-07 — Ayrı Firebase ortamı ve iOS çalışma zamanı

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Geçerli geliştirme sözleşmesi.

Gerçek geçmiş: DEV-006, DEV-007, DEV-008, DEV-009. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Ayrı Firebase ortamı ve iOS çalışma zamanı için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **UR-01 altyapısı; DR-01, DR-04, DR-05**. [Ortak bağlam](../Rules/general_rules.md), [mimari](../../teslim-belgeleri/03-teknik-mimari.md), [veri](../../teslim-belgeleri/04-veri-modeli.md), [yetki](../../teslim-belgeleri/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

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
| AC-EV-07.4 | Core ve Auth adaptörü yalnız beklenen Flutter proje kimliğiyle bağlanır; SDK seçenekleri ve plist yerel kurulum gerektirir. | [Tekil kanıt eşleştirmesi](../../teslim-belgeleri/08-izlenebilirlik.md) |

## Kapsam dışı

Swift ortamını değiştirme, deploy, Android tamamlanması veya Firestore kurulmuş iddiası.

## Çıktılar

- [lib/core/data/firebase_runtime.dart](../../../lib/core/data/firebase_runtime.dart)
- [lib/app/firebase_startup.dart](../../../lib/app/firebase_startup.dart)
- [pubspec.yaml](../../../pubspec.yaml)
- [ios/Runner/Runner-Simulator.entitlements](../../../ios/Runner/Runner-Simulator.entitlements)

- [lib/features/account/data/firebase_auth_repository.dart](../../../lib/features/account/data/firebase_auth_repository.dart)
- [test/firebase_startup_test.dart](../../../test/firebase_startup_test.dart)
- [test/account_view_model_test.dart](../../../test/account_view_model_test.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../../teslim-belgeleri/08-izlenebilirlik.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

EV-00 paketine yetkili yerel seçeneklerle Firebase başlangıcını ekle. SDK hazır değilse doğrulanmış ortak alan açılmaz.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](../Rules/general_rules.md) · [Uygulama sırası](../README.md)

**Özgün girdi** · [DEV-006](../kayitlar/DEV-006-firebase-ios-yapilandirma.md) · [DEV-007](../kayitlar/DEV-007-flutterfire-kurulum.md) · [DEV-008](../kayitlar/DEV-008-firebase-baslangic.md) · [DEV-009](../kayitlar/DEV-009-hesap-aktarimi.md) · [DEV-013](../kayitlar/DEV-013-flutter-pdd-tam-denetim.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-07.1 | [firebase_runtime.dart](../../../lib/core/data/firebase_runtime.dart) |
| P-EV-07.2 | [firebase_startup.dart](../../../lib/app/firebase_startup.dart), [Info.plist](../../../ios/Runner/Info.plist) |

**Doğrulama** · [AC ve kanıt tablosu](../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-006](../../dogrulama/DEV-006.md) · [DEV-007](../../dogrulama/DEV-007.md) · [DEV-008](../../dogrulama/DEV-008.md) · [DEV-009](../../dogrulama/DEV-009.md) · [DEV-013](../../dogrulama/DEV-013.md)


<a id="ev-09"></a>

<!-- Önceki kaynak: docs/prompts/09-ev-backend.md -->

# EV-09 — Ev, davet ve online veri tasarımı

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez. Bu kümeyi kod üretiminde atla.

Sürüm: 1.0 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Taslak; uygulanmadı.

Gerçek geçmiş: Henüz kodlama görevi yok. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Ev, davet ve online veri tasarımı için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **UR-02, UR-03, UR-12; DR-02/03/04/05**. [Ortak bağlam](../Rules/general_rules.md), [mimari](../../teslim-belgeleri/03-teknik-mimari.md), [veri](../../teslim-belgeleri/04-veri-modeli.md), [yetki](../../teslim-belgeleri/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

## Sıralı promptlar

Ortak bağlamı ve referans belgelerin kullanılan sürümünü her uygulama kaydına ekle. Aşağıdaki adımları sırayla, her adımın çıktısını inceleyerek uygula.

### P-EV-09.1 — Önce açık kararları çöz

```text
docs/teslim-belgeleri/02-gereksinimler.md AK-03/04/06/07/12 kararlarını, KARAR-KAYDI içindeki KD-03…12 kaynak kararlarını ve tamamlanan Swift referans modüllerini incele. Kaynakta kesin olan tek aktif ev, yönetici daveti, en fazla 7 gün ve mevcut ortak CRUD kurallarını tekrar belirsiz sayma. Gerçekten açık kapasite/yeni finans/ayrılma-arşiv kararlarını varsayarak kodlama. Açık soruların karar kaydını oluştur.
Yalnız aşağıdaki çıktı kapsamındaki ilgili dosyaları değiştir. Başka davranışı koru.
İlgili AC-EV-09 kriterlerini kontrol et; sonucu, çalıştırılmayanları ve kalan eksikleri ayrı kaydet.
```

### P-EV-09.2 — Şema ve backend sözleşmesini tasarla

```text
Anlamlı veri adaylarının bağımsız yaşam döngülerini, sorgularını, ilişkilerini ve sahipliklerini gerekçelendir. Ev+kurucu üyeliği ile tek kullanımlık davet kabulünün atomik/idempotent geçişini tasarla. Yetki ve çakışma senaryoları hazırlanıp kararlar netleşmeden implementasyon/deploy yapma.
Yalnız aşağıdaki çıktı kapsamındaki ilgili dosyaları değiştir. Başka davranışı koru.
İlgili AC-EV-09 kriterlerini kontrol et; sonucu, çalıştırılmayanları ve kalan eksikleri ayrı kaydet.
```

## Kabul kriterleri

| Kimlik | Ölçülebilir koşul | Kontrol / kanıt yolu |
|---|---|---|
| AC-EV-09.1 | Başka eve doğrudan okuma/yazma ve kendine rol yükseltme backend tarafından reddedilir. | Plan: K-03-01/03; test yok |
| AC-EV-09.2 | Ev ve kurucu üyeliği birlikte oluşur; eşzamanlı davette en fazla bir kabul oluşur. | Plan: K-02-01/04; test yok |
| AC-EV-09.3 | Üyelik kaybında erişim kalkar; offline davet/ödeme başarı sayılmaz. | Plan: K-11-03, K-12-04; test yok |

## Kapsam dışı

Henüz kararlaştırılmamış kuralları varsayma, servis açma, deploy ve uygulandı iddiası.

## Çıktılar

- [docs/teslim-belgeleri/04-veri-modeli.md](../../teslim-belgeleri/04-veri-modeli.md)
- [docs/teslim-belgeleri/06-yetkilendirme.md](../../teslim-belgeleri/06-yetkilendirme.md)
- [docs/teslim-belgeleri/02-gereksinimler.md](../../teslim-belgeleri/02-gereksinimler.md)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../../teslim-belgeleri/08-izlenebilirlik.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

20 Aralık / DEV-014: bu geniş planın ev/davet alt dilimi [EV-15](../Modules/Household/base.md#ev-15) ve [Flutter modülü](../../modules/ev-davet.md) ile implementasyona geçti. Ortak görev/ürün/revizyon planı tamamlandı sayılmaz; canlı ev kurulumu/kabul bekliyor.

## Güncel okuma eki

Sonradan eklenen açıklama. Taslak. Uygulama adımı olarak çalıştırılmaz.

Üyelik ve davetin güncel uygulaması EV-15, EV-16 ve EV-38 ile tanımlanır. Bu erken taslak ek bir şema oluşturmaz.

**Bağlam** · DR-07 · DR-08 · [Ortak kurallar](../Rules/general_rules.md) · [Uygulama sırası](../README.md)

**Özgün girdi** · [DEV-011](../kayitlar/DEV-011-ogretmen-pdd-uyarlamasi.md) · [DEV-013](../kayitlar/DEV-013-flutter-pdd-tam-denetim.md)
