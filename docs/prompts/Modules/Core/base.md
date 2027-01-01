# Başlangıç, mimari, yerel veri ve bağlantı

<a id="ev-00"></a>

<!-- Önceki kaynak: docs/prompts/00-flutter-proje-baslangici.md -->

# EV-00 — Flutter projesini başlangıçtan kurma

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.0 · 18 Aralık 2026 · Tür: Flutter başlangıç geliştirme sözleşmesi. İlgili uygulama kaydı: DEV-001.

## Amaç

EvOrtak'ın Flutter proje kimliğini, geliştirme araçlarını ve ilk bağımlılık sınırlarını kurarak görev/alışveriş geliştirmesine hazır bir temel oluşturmak.

## Bağlam

DR-01/06/07/08 ve [mimari](../../../teslim-belgeleri/03-teknik-mimari.md). Başlangıç noktası boş Flutter projesidir; sonradan gelen Auth bu adımın önkoşulu değildir. Referans alınan ürün davranışı Swift'ten gelir; bütün çıktılar bu Flutter projesinin dosyalarıdır. [Ortak bağlam](../../Rules/general_rules.md) her promptla birlikte kullanılır.

## Sıralı promptlar

### P-EV-00.1 — Proje kimliği ve platform

```text
EvOrtak için Dart paket adı evortak_mobile, ürün adı EvOrtak olan Flutter
projesini oluştur. iOS ve Android platform dosyalarını hazırla; ilk gerçek
çalıştırma hedefi iOS simülatörü olsun. Mevcut proje varsa ikinci bir
uygulama üretme, kimliği mevcut pubspec ve platform dosyalarıyla uzlaştır.
Kaynaklarda kişisel Apple takım kimliği veya oturum sırrı saklama.
Android dosyalarının üretilmesini Android testinin geçtiği diye kaydetme.
Çıktı: pubspec.yaml, .metadata, ios/ ve android/ platform iskeleti.
Kontrol: AC-EV-00.1.
```

### P-EV-00.2 — İlk bağımlılıklar ve dil

```text
İlk kişisel dilim için Flutter, flutter_localizations, cupertino_icons,
path_provider ve uuid bağımlılıklarını; test için flutter_test/flutter_lints
kullan. Paketleri pubspec.lock ile sabitle. SDK kısıtını projeyle uyumlu tut.
Arayüz Türkçe, kod kimlikleri İngilizce olsun. Mevcut sürümlerin üzerine
rastgele yükseltme yapma. firebase_core/firebase_auth/characters hesap
fazında eklenecek; ilk kişisel dilimin çalışması Firebase'e bağlı olmasın.
Çıktı: pubspec.yaml, pubspec.lock, analysis_options.yaml.
Kontrol: AC-EV-00.2.
```

### P-EV-00.3 — MVVM klasörleri ve ilk kabuk

```text
lib/app, lib/core/{data,application,presentation} ve
lib/features/{tasks,shopping}/{domain,application,presentation} düzenini kur.
Widget yalnız sunum; ViewModel işlem koordinasyonu; domain saf iş kuralı;
repository veri erişimi olsun. Başlangıçta somut bağımlılıkları bağla.
EvOrtakApp içinde Bugün ve Alışveriş bölümlerinin durumunu IndexedStack ile
koru. Gerçek model/repository fazı henüz yoksa oluşturulmamış sınıfları import edip
derlemeyi kırma; ilk kabuk iskeletini kur, gerçek ViewModel bağını EV-01.1 ve
EV-03/04/05 fazlarında tamamla. Kayıt ekranı henüz yoksa tamamlandı deme.
Hesabım üçüncü sekmesi
EV-08 fazında eklenecek. Yeni tasarım üretme; mevcut ürün görünümünü referans al.
Çıktı: lib/main.dart, lib/app/evortak_app.dart ve ilgili katman klasörleri.
Kontrol: AC-EV-00.3.
```

### P-EV-00.4 — Başlangıç kontrolü

```text
Paket adı/importlar, somut bağımlılıkların başlangıçta kurulması ve iki
kişisel alanın ayrı ViewModel'lere bağlanmasını incele. İlgili analyze/test
kontrollerini ilgili faz tamamlandığında çalıştır, gerçek komut/ortam/sonucu
kaydet. İskelet kontrolü ile model/repository/UI sonrası kişisel dilim
regresyonunu ayır. İlk kişisel dilimde
DEV-001 kanıtını, sonradan eklenen Auth veya 52 testlik sürümün kanıtından ayır.
Belge güncellerken komutları yeniden çalıştırmadıysan bunu açık yaz.
Çıktı: test/support/memory_repository.dart, mevcut kişisel testler ve doğrulama kaydı.
Kontrol: AC-EV-00.4.
```

## Kabul kriterleri

| Kimlik | Ölçülebilir koşul | Kanıt yöntemi |
|---|---|---|
| AC-EV-00.1 | Paket adı evortak_mobile, ürün adı EvOrtak; iOS/Android iskeleti mevcut; ilk çalışma kanıtı iOS'a ait. | pubspec/platform incelemesi; DEV-001 |
| AC-EV-00.2 | Kişisel veri erişim paketleri ve test araçları kilit dosyasında izlenebilir; Auth sonradan eklenen faz olarak ayrılır. | pubspec/lock + DEV-007/009 geçmişi |
| AC-EV-00.3 | Katmanlar ayrı; ilk görev/alışveriş kabuğu ve ViewModel girişleri var; güncel Hesabım sonradan eklenmiş üçüncü sekme. | Kaynak incelemesi; mevcut widget testleri |
| AC-EV-00.4 | İlk ve güncel doğrulama kanıtları kendi tarih/kapsamıyla kayıtlı; test koşulmadan geçti denmez. | DEV-001 ve DEV-009; belge kontrolü |

## Kapsam dışı

Bu fazda Firebase hesabı/ortak backend, ev/davet, gider/ödeme ve App Store yayını. Sonraki fazın dosyası bugün mevcut diye bu başlangıçta üretilmiş sayılmaz.

## Çıktılar

- [pubspec.yaml](../../../../pubspec.yaml), [pubspec.lock](../../../../pubspec.lock), [analysis_options.yaml](../../../../analysis_options.yaml)
- [main.dart](../../../../lib/main.dart), [EvOrtakApp](../../../../lib/app/evortak_app.dart)
- [MemoryRepository](../../../../test/support/memory_repository.dart)
- [İlk gerçek görev](../../kayitlar/DEV-001-flutter-ilk-aktarim.md), [ilk doğrulama](../../../dogrulama/DEV-001.md)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — DEV-013: Flutter başlangıç fazı açıkça tamamlandı. Bu sözleşme güncel koddan/gerçek kayıtlardan yeniden oluşturuldu; ilk geliştirmede aynen verilmiş prompt iddiası yoktur. Kaynak ve ayarlar değiştirilmedi.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

Boş Flutter uygulamasında Türkçe kişisel kabuğu kur. Bugün ve Alışveriş ilk dilimdir. Son sekme düzenini EV-42 ile tamamla.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-001](../../kayitlar/DEV-001-flutter-ilk-aktarim.md) · [DEV-013](../../kayitlar/DEV-013-flutter-pdd-tam-denetim.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-00.1 | [pubspec.yaml](../../../../pubspec.yaml), [Info.plist](../../../../ios/Runner/Info.plist) |
| P-EV-00.2 | [pubspec.lock](../../../../pubspec.lock), [pubspec.yaml](../../../../pubspec.yaml) |
| P-EV-00.3 | [main.dart](../../../../lib/main.dart), [evortak_app.dart](../../../../lib/app/evortak_app.dart) |
| P-EV-00.4 | [personal_flows_test.dart](../../../../test/personal_flows_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-001](../../../dogrulama/DEV-001.md) · [DEV-013](../../../dogrulama/DEV-013.md)


<a id="ev-01"></a>

<!-- Önceki kaynak: docs/prompts/01-mimari.md -->

# EV-01 — Mimari ve başlangıç

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Geçerli geliştirme sözleşmesi.

Gerçek geçmiş: DEV-001, DEV-008, DEV-009. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Mimari ve başlangıç için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **DR-01, DR-06, DR-07**. [Ortak bağlam](../../Rules/general_rules.md), [mimari](../../../teslim-belgeleri/03-teknik-mimari.md), [veri](../../../teslim-belgeleri/04-veri-modeli.md), [yetki](../../../teslim-belgeleri/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

## Sıralı promptlar

Ortak bağlamı ve referans belgelerin kullanılan sürümünü her uygulama kaydına ekle. Aşağıdaki adımları sırayla, her adımın çıktısını inceleyerek uygula.

### P-EV-01.1 — Bağımlılıkları bağla

```text
EV-00'daki app/core/features düzeninde somut bağımlılıkları main/_Bootstrap
üzerinden bağla. İlk kişisel fazda Task/ShoppingViewModel'e RecordRepository
ver; hesap fazında AccountViewModel ve LocalPersonalModels fabrikasını ekle.
Widget'ta JSON/Firebase yolu seçme; kişisel kaynaklar PersonalWorkspace'te
seçilsin. Auth arayüzünü gerçek Firebase adaptöründen ayır. Bu adım mimariyi
kurar; modeller EV-02, dosya deposu EV-03, Firebase hazır olma EV-07 ile gelir.
Çıktı: main.dart, personal_workspace.dart, evortak_app.dart. AC-EV-01.3.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-01.2 — Başlangıç durumlarını ayır

```text
EV-07 sonrasında FirebaseStartup sunumunu main'e bağla. initialize callback'i
beklerken listeleri gösterme; başarıda builder(true), hata durumunda yeniden
dene veya kişisel devam sun. Kişisel devam builder(false) ile
UnavailableAuthRepository seçsin. SDK hatasını dosya okuma hatası gibi sunma.
Application support kökü açılamazsa ayrı retry sun; veriyi silme. Builder
sunumu SDK ayrıntısı bilmesin. AC-EV-01.1/2; kök dizin hata akışının ayrıca
kaynak incelemesi olduğunu, başlangıç widget testinin bunu kapsamadığını yaz.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

## Kabul kriterleri

| Kimlik | Ölçülebilir koşul | Kontrol / kanıt yolu |
|---|---|---|
| AC-EV-01.1 | SDK beklenirken kişisel listeler henüz açılmaz; başarıda uygulama açılır. | test/firebase_startup_test.dart |
| AC-EV-01.2 | Başlangıç hatasında yeniden deneme sunulur; kişisel devam Auth oturumu açmaz. | test/firebase_startup_test.dart |
| AC-EV-01.3 | View dosyaları somut veri kaynağını seçmez; bağımlılıklar başlangıçta bağlanır. | İnceleme: lib/main.dart, lib/app/personal_workspace.dart |

## Kapsam dışı

Yeni mimari paketi, Android kurulumu ve ortak backend.

## Çıktılar

- [lib/main.dart](../../../../lib/main.dart)
- [lib/app/firebase_startup.dart](../../../../lib/app/firebase_startup.dart)
- [lib/core/data/firebase_runtime.dart](../../../../lib/core/data/firebase_runtime.dart)
- [lib/app/evortak_app.dart](../../../../lib/app/evortak_app.dart)

- [test/firebase_startup_test.dart](../../../../test/firebase_startup_test.dart)
- [test/personal_flows_test.dart](../../../../test/personal_flows_test.dart)
- [lib/app/personal_workspace.dart](../../../../lib/app/personal_workspace.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../../../teslim-belgeleri/08-izlenebilirlik.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

EV-00 sonrasında portları tanımla. Modeller oluşunca bağla. P-EV-01.2 için EV-07 kurulmasını bekle. SDK hatasında kişisel devam ayrı bir seçimdir.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-001](../../kayitlar/DEV-001-flutter-ilk-aktarim.md) · [DEV-008](../../kayitlar/DEV-008-firebase-baslangic.md) · [DEV-009](../../kayitlar/DEV-009-hesap-aktarimi.md) · [DEV-013](../../kayitlar/DEV-013-flutter-pdd-tam-denetim.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-01.1 | [main.dart](../../../../lib/main.dart), [personal_workspace.dart](../../../../lib/app/personal_workspace.dart) |
| P-EV-01.2 | [firebase_startup.dart](../../../../lib/app/firebase_startup.dart), [firebase_runtime.dart](../../../../lib/core/data/firebase_runtime.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-001](../../../dogrulama/DEV-001.md) · [DEV-008](../../../dogrulama/DEV-008.md) · [DEV-009](../../../dogrulama/DEV-009.md) · [DEV-013](../../../dogrulama/DEV-013.md)


<a id="ev-03"></a>

<!-- Önceki kaynak: docs/prompts/03-yerel-veri.md -->

# EV-03 — Yerel kalıcılık ve kaynak izolasyonu

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Geçerli geliştirme sözleşmesi.

Gerçek geçmiş: DEV-001, DEV-003, DEV-009. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Yerel kalıcılık ve kaynak izolasyonu için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **UR-01, UR-04, UR-06; K-01-04; DR-06**. [Ortak bağlam](../../Rules/general_rules.md), [mimari](../../../teslim-belgeleri/03-teknik-mimari.md), [veri](../../../teslim-belgeleri/04-veri-modeli.md), [yetki](../../../teslim-belgeleri/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

## Sıralı promptlar

Ortak bağlamı ve referans belgelerin kullanılan sürümünü her uygulama kaydına ekle. Aşağıdaki adımları sırayla, her adımın çıktısını inceleyerek uygula.

### P-EV-03.1 — Dosya sözleşmesini uygula

```text
RecordRepository<T> Future<List<T>> load / Future<void> save sözleşmesini
JsonFileRepository<T> ile uygula. JSON {version:1,records:[...]}; her kayıt Map
ve decode/encode callback'iyle dönüşsün. Ana dosya varsa onu oku; yoksa .bak;
ikisi de yoksa ilk açılış boş. Bozuk mevcut ana dosyada sessiz yedeğe geçme.
.tmp flush → eski ana .bak → .tmp ana sırası ile kaydet; son rename hatasında
eskiyi geri getir. Başarılı commit sonrası yedek temizlik hatası false failure
olmasın. RecordViewModel loaded/busy/error yönetsin; save bitmeden _records
atama. Read hatasında yazma kapansın, eski liste/dosya korunsun.
AC-EV-03.1/2/3/6; bu tek cihaz repository'sidir.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-03.2 — Kişisel kaynakları ayır

```text
LocalPersonalModels root/guest ve root/accounts/<base64url UID> altında
tasks-v1.json,shopping-v1.json kaynaklarını seçsin. Kodlama şifreleme değildir.
PersonalWorkspace hesap hazır değilse modelleri gizlesin; kimlik değişince
iki ViewModel'i birlikte değiştirip eskiyi dispose etsin. Eski async yükleme
B'nin seçimini geri çevirmesin; başlamış eski yazı eski yolda kalsın.
SessionApp UID key'iyle açık form/Navigator'ı değiştirip alt sekmeyi korusun.
Guest verisini hesaba/eve taşıma. AC-EV-03.4/5/7.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-03.3 — Kalıcılık ve kapsam testleri

```text
Gerçek geçici dosyayla yeniden açılış, bozuk arşiv, desteklenmeyen sürüm ve ana yokken .bak kurtarmayı kontrol et. MemoryRepository hata enjeksiyonuyla görünür kayıt korunmasını doğrula. Fake Auth altında gerçek guest/A/B yollarını ve açık editörün hesap değişiminde kapanmasını sınayarak AC-EV-03.1…7 sonuçlarını ayrı kaydet. Gerçek kullanıcı dosyasını silme veya test fixture yapma.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir.
```

## Kabul kriterleri

| Kimlik | Ölçülebilir koşul | Kontrol / kanıt yolu |
|---|---|---|
| AC-EV-03.1 | Dosyaya kaydedilen kayıt yeni repository örneğiyle yeniden okunabilir. | test/local_repository_test.dart |
| AC-EV-03.2 | Bozuk veri ve desteklenmeyen sürüm hata verir; ana dosya yokken geçerli yedek okunabilir. | test/local_repository_test.dart |
| AC-EV-03.3 | Yazma başarısızsa ViewModel kayıt ve tamamlanma durumunu değiştirmez. | test/view_models_test.dart |
| AC-EV-03.4 | Gerçek dosyalarda guest, A, B ayrıdır; çıkış guest verisini geri açar. | [Tekil kanıt eşleştirmesi](../../../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-03.5 | Hesap değişiminde açık eski form yeni hesaba kayıt yazamaz. | [Tekil kanıt eşleştirmesi](../../../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-03.6 | Bozuk arşivde loaded=false olur, yeni save reddedilir ve bozuk ana dosyanın baytları değişmez. | [Tekil kanıt eşleştirmesi](../../../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-03.7 | A kaynağının gecikmiş okuması B seçimini geri getirmez; session stream hatasında modeller gizlenir. | [Tekil kanıt eşleştirmesi](../../../teslim-belgeleri/08-izlenebilirlik.md) |

## Kapsam dışı

Bulut eşitleme, cihaz dosyası şifrelemesi, Firestore güvenlik kuralları.

## Çıktılar

- [lib/core/data/json_file_repository.dart](../../../../lib/core/data/json_file_repository.dart)
- [lib/core/data/record_repository.dart](../../../../lib/core/data/record_repository.dart)
- [lib/core/application/record_view_model.dart](../../../../lib/core/application/record_view_model.dart)
- [lib/app/personal_workspace.dart](../../../../lib/app/personal_workspace.dart)
- [lib/app/session_app.dart](../../../../lib/app/session_app.dart)

- [test/local_repository_test.dart](../../../../test/local_repository_test.dart)
- [test/view_models_test.dart](../../../../test/view_models_test.dart)
- [test/personal_workspace_test.dart](../../../../test/personal_workspace_test.dart)
- [test/account_page_test.dart](../../../../test/account_page_test.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../../../teslim-belgeleri/08-izlenebilirlik.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

EV-02 modellerini misafir ve UID dizinlerinde ayır. Bozuk dosya boş listeyle ezilmez. Hesap değişimini EV-08 ile tekrar denetle.

**Bağlam** · K-01-03 · K-01-04 · K-03-02 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-001](../../kayitlar/DEV-001-flutter-ilk-aktarim.md) · [DEV-009](../../kayitlar/DEV-009-hesap-aktarimi.md) · [DEV-013](../../kayitlar/DEV-013-flutter-pdd-tam-denetim.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-03.1 | [json_file_repository.dart](../../../../lib/core/data/json_file_repository.dart) |
| P-EV-03.2 | [personal_workspace.dart](../../../../lib/app/personal_workspace.dart) |
| P-EV-03.3 | [local_repository_test.dart](../../../../test/local_repository_test.dart), [personal_workspace_test.dart](../../../../test/personal_workspace_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-001](../../../dogrulama/DEV-001.md) · [DEV-009](../../../dogrulama/DEV-009.md) · [DEV-013](../../../dogrulama/DEV-013.md)


<a id="ev-10"></a>

<!-- Önceki kaynak: docs/prompts/10-test-kalite.md -->

# EV-10 — Test, kanıt ve izlenebilirlik

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Geçerli geliştirme sözleşmesi.

Gerçek geçmiş: DEV-001…009 geçmiş kanıtları. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Test, kanıt ve izlenebilirlik için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **DR-06, DR-07, DR-08; ilgili UR/K**. [Ortak bağlam](../../Rules/general_rules.md), [mimari](../../../teslim-belgeleri/03-teknik-mimari.md), [veri](../../../teslim-belgeleri/04-veri-modeli.md), [yetki](../../../teslim-belgeleri/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

## Sıralı promptlar

Ortak bağlamı ve referans belgelerin kullanılan sürümünü her uygulama kaydına ekle. Aşağıdaki adımları sırayla, her adımın çıktısını inceleyerek uygula.

### P-EV-10.1 — Riske göre test seç

```text
AC'leri birim/widget/gerçek dosya/kaynak incelemesi/native/manuel/backend
olarak ayır. TaskRules, dosya hatası/yedek, VM, form/iptal, başlangıç ve hesap
izolasyonu için mevcut gerçek test adlarını ve assertion kapsamını eşleştir.
Fake Auth ile gerçek SDK/posta, yerel dosya ile sunucu rules kanıtını karıştırma.
Test olmayan kriteri passed yapma. AC-EV-10.1; 52 test envanteri kanıt değildir.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-10.2 — Kanıtı kaydet

```text
Değişiklik riskine göre analyze/test ve gerekliyse normal imzalı iOS kontrolü
çalıştır. Komut/tarih/ortam/gerçek sonucu DEV doğrulamasına kaydet; belge-only
işte link/kimlik/koruma kontrolünü uygulama testi diye sunma. Gerçek DEV metni
ve kullanılan küme sürümünü koru; kaynakta yorum etiketi yoksa dış eşleştirme
kullan ve örnekten bu uyarlamayı açık yaz. AC-EV-10.2/3.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

## Kabul kriterleri

| Kimlik | Ölçülebilir koşul | Kontrol / kanıt yolu |
|---|---|---|
| AC-EV-10.1 | Her yeni davranışın kabul kriteri, kod yolu ve gerçek doğrulama kaydı ilişkilidir. | docs/teslim-belgeleri/08-izlenebilirlik.md |
| AC-EV-10.2 | Test listesi ile test sonucu ayrıdır; 52 eski test yeni çalıştırılmış gibi sunulmaz. | docs/dogrulama/DEV-009.md |
| AC-EV-10.3 | Planlı/engelli/kısmi/tamam durumları ve kalan backend işleri görünür kalır. | docs/teslim-belgeleri/08-izlenebilirlik.md |

## Kapsam dışı

Bu belge değişiminde yeni uygulama testi geçmişi üretme veya bütün UR gruplarını geçti sayma.

## Çıktılar

- [docs/teslim-belgeleri/08-izlenebilirlik.md](../../../teslim-belgeleri/08-izlenebilirlik.md#L83)
- [docs/teslim-belgeleri/08-izlenebilirlik.md](../../../teslim-belgeleri/08-izlenebilirlik.md#L278)
- [docs/dogrulama/DEV-011.md](../../../dogrulama/DEV-011.md)

- [test/task_rules_test.dart](../../../../test/task_rules_test.dart)
- [test/local_repository_test.dart](../../../../test/local_repository_test.dart)
- [test/view_models_test.dart](../../../../test/view_models_test.dart)
- [test/personal_flows_test.dart](../../../../test/personal_flows_test.dart)
- [test/firebase_startup_test.dart](../../../../test/firebase_startup_test.dart)
- [test/account_view_model_test.dart](../../../../test/account_view_model_test.dart)
- [test/account_page_test.dart](../../../../test/account_page_test.dart)
- [test/personal_workspace_test.dart](../../../../test/personal_workspace_test.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../../../teslim-belgeleri/08-izlenebilirlik.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

Her dilimde ilgili testi ve analizi çalıştır. Son aşamada tam regresyon, emülatör ve cihaz sonuçlarını ayrı kaydet.

**Bağlam** · DR-07 · DR-08 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-011](../../kayitlar/DEV-011-ogretmen-pdd-uyarlamasi.md) · [DEV-012](../../kayitlar/DEV-012-geriye-donuk-belgeleri-tamamlama.md) · [DEV-013](../../kayitlar/DEV-013-flutter-pdd-tam-denetim.md) · [DEV-018](../../kayitlar/DEV-018-detayli-sart-ve-pdd-denetimi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-10.1 | [09-dogrulama-ve-calistirma.md](../../../teslim-belgeleri/09-dogrulama-ve-calistirma.md) |
| P-EV-10.2 | [08-izlenebilirlik.md](../../../teslim-belgeleri/08-izlenebilirlik.md) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-011](../../../dogrulama/DEV-011.md) · [DEV-012](../../../dogrulama/DEV-012.md) · [DEV-013](../../../dogrulama/DEV-013.md) · [DEV-018](../../../dogrulama/DEV-018.md)


<a id="ev-20"></a>

<!-- Önceki kaynak: docs/prompts/20-offline-kuyruk-toparlanma.md -->

# EV-20 — Offline kuyruğun toparlanması

22 Aralık 2026 · v1.0 · Koddan önce hata düzeltme sözleşmesi. UR-12/K-12-01/02 ve DR-06; kullanıcı DEV-021 manuel 9'da offline claim sonrası ağı açıp 10–15 s beklediğinde çizginin dönmeye devam ettiğini, pull-to-refresh'in sonuç vermediğini ve B'de claim görünmediğini bildirdi. Diğer yeni testler geçti varsayılmaz.

## Sıralı küçük promptlar

### P-EV-20.1 — Bekleyen yazı ve yenileme durumu
RecordVM'de aktif kısa işlem/uzun server onayı/bağlantı toparlama ayrımını yap. Pending metadata gelince veya en çok 15 s bekleyince sonsuz ilerleme çizgisi yerine açık bekliyor durumu sun. İkinci yazma kapalı kalsın; timeout başarı/iptal/ret değildir. Pending yazı sırasında load/pull refresh no-op olmasın; recoverable repository'nin aynı mevcut kuyruğunu toparlasın. Retry single-flight ve 15 s UI sınırı; geç başarı/ret, dispose/UID değişimi güvenli. AC-EV-20.1/2/3.

### P-EV-20.2 — SDK bağlantısı ve ağ geri gelişi
Recoverable port ekle; Firestore adaptörü kuyruk paketini tekrar üretmeden mevcut SDK akışını disable/enable ile tekil yeniden bağlasın, mevcut in-flight veya bu kullanıcının SDK pending yazı onayını beklesin ve server okumayla doğrulasın. disable sonrası finally enable; diğer modeller aynı DB reconnect'ini birleştirsin. iOS NWPathMonitor/EventChannel salt bağlantı durumu bildirir, ağın gerçekten backend'e eriştiğini kanıtlamaz. false→true'da yalnız güncel modellerin bekleyen yazılarını dürt; başka UID/ev kaynağına taşıma yok. Yeni paket/billing/production yazı testi yok. AC-EV-20.2/4/5.

### P-EV-20.3 — Görünür toparlama
Ortak RecordPage ve task/shopping editörde pending açıklaması ve Bağlantıyı yeniden dene erişilebilir olsun. Pull refresh aynı toparlama yoluna gider. Sunucu onayı gelene kadar başarı denmez; bu hesapta kalıp sonucu kontrol etmesi açıklanır. Pending/okunamayan durumda kişisel alana dönüş ve hata korunur. Mevcut tasarım ve aktör yetkileri değişmez. AC-EV-20.1/3/5.

### P-EV-20.4 — Gerçek kanıt
Önce no-op load/pending hang regresyonunu fake recoverable ile yeniden üret. Pending refresh/retry/busy/timeout/late ack/ret/dispose ve ağ geri geldi olayı testleri; eski bütün regresyon. Mümkünse ayrı demo bundle+named Firebase app ile native SDK kuyruğunu loopback Firestore emülatöründe disable/enable ederek test et: bu gerçek Wi-Fi kabulü değildir. Normal imzalı üretim app build/update/Keychain ve kişisel JSON hash korunumu. Rules değişmezse tekrar deploy yok. Kullanıcı manuel 9 hata→tekrar bekliyor; sonucu otomatik geçti sayma. AC-EV-20.1…6.

## Kabul

| Kimlik | Ölçülebilir sonuç |
|---|---|
| AC-EV-20.1 | Pending durumunda sonsuz çizgi yok; açık onay bekleniyor, ikinci yazı kapalı |
| AC-EV-20.2 | Bekleyen load/pull/retry mevcut kuyruğu toparlar; ikinci save/claim paketi oluşturmaz |
| AC-EV-20.3 | Retry 15 s içinde sonuç veya belirsiz onay mesajı; timeout kuyruğu iptal etmez, geç ack/ret doğru yansır |
| AC-EV-20.4 | Ağ geri geldiğinde yalnız güncel pending model retry; SDK reset single-flight ve finally enable; UID/dispose eski sonucu göstermez |
| AC-EV-20.5 | Task/shopping sayfa ve editor recovery erişilebilir; kişisel kayıt/Auth/rules korunur |
| AC-EV-20.6 | Anlamlı fake/native ve kişisel koruma kanıtı ayrı; kullanıcı Wi-Fi yeniden kabulü bekliyor |

## Çıktılar
core record port/VM/page; household data FirestoreConnectionRecovery ve record adaptörü; app network coordinator, core native connectivity adaptörü, iOS AppDelegate channel ve main bağlama; task/shopping status/editor bağlantıları; testler, yalnız demo native SDK aracı ve ilgili PDD/sonuç belgeleri. Güvenlik kuralları/ürün actor politikası değişmez. Bağlantı var sinyali server ack değildir; kör retry/yeni paket/queue purge yok.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Offline kuyruğun toparlanması.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-20.1, AC-EV-20.2, AC-EV-20.3, AC-EV-20.4, AC-EV-20.5, AC-EV-20.6. Yazım varyantları kaynak/test izinde eşleştirilir.

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-17 ve EV-18 yazılarında yerel kuyruk, sunucu onayı ve ret ayrıdır. Yenileme aynı yazıyı tekrar göndermez.

**Bağlam** · K-12-01 · K-12-02 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-022](../../kayitlar/DEV-022-offline-kuyruk-toparlanma.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-20.1 | [record_view_model.dart](../../../../lib/core/application/record_view_model.dart) |
| P-EV-20.2 | [firestore_connection_recovery.dart](../../../../lib/features/household/data/firestore_connection_recovery.dart), [native_network_status.dart](../../../../lib/core/data/native_network_status.dart) |
| P-EV-20.3 | [record_page.dart](../../../../lib/core/presentation/record_page.dart) |
| P-EV-20.4 | [offline_recovery_test.dart](../../../../test/offline_recovery_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-022](../../../dogrulama/DEV-022.md)


<a id="ev-22"></a>

<!-- Önceki kaynak: docs/prompts/22-otomatik-yeniden-baglanti.md -->

# EV-22 — Otomatik bekleyen kuyruk toparlanması

22 Aralık 2026 · v1.0 · Koddan önce sözleşme. UR-12/K-12-01/02 ve DR-06; kullanıcı ortak tekrar 1–7 geçti/8 bekliyor bildirdi, ağı açınca manuel retry ihtiyacının kaldırılmasını istedi. Mevcut EV-20 coordinator yalnız native online olayı geldiği anda tek kez pending modelleri deniyor; sinyal kaçırma/geç pending/ilk deneme sonucu henüz internet hazır olmaması için takip yok. Fiziksel ağın kesin arıza nedeni olduğu iddia edilmez.

### P-EV-22.1 — Yaşam döngüsü ve sınırlı otomatik takip
Coordinator güncel shared workspace kaynaklarını ve modellerin pending/recovering durumlarını dinlesin. Yalnız uygulama aktif ve desteklenen mevcut kuyruk varsa 5→10→15 s sınırlı aralıklarla aynı repository reconnect denensin. Native online sinyali ve uygulamaya dönme hemen denemeyi hızlandırsın; tek sinyal kaçsa da takip çalışsın. Ağ ipucu gerçek erişim kanıtı olmadığından fallback'i kalıcı kapatmasın. ACK/ret/pending bitişi, UID/ev değişimi, background ve dispose timer/listener'ları güvenle durdursun. Aynı anda tek attempt; yazı tekrar üretilmez. AC-EV-22.1/2/3.

### P-EV-22.2 — UI ve bağlama
Main composition workspace kaynaklarını coordinator'a versin, Flutter lifecycle resumed/inactive durumunu aktarsın. VM automatic recovery durumunu ön plan yükleme çizgisinden ayırsın; otomatik retry nonblocking, 15 s deneme sınırı ve belirsiz sonuç/late ACK korunur. Manuel düğme alternatif olarak kalır; internet hazırsa kullanıcı basmak zorunda değildir. Repo/SDK/rules/şema/actor politikası değişmez. AC-EV-22.3/4.

### P-EV-22.3 — Kanıt ve kayıt
Kaçan ağ sinyali/geç pending, başarısız ilk retry sonrası otomatik yeniden deneme, ACK sonrası durma, background/resume, güncel scope/dispose, duplicate save engeli ve otomatik foreground spinner yokluğu anlamlı kontrollü saat/widget testlerinde doğrulansın. Analiz/regresyon/normal iOS build/güncelleme/Keychain ve kişisel JSON korunumu. Yeni radio kapat/aç kabulü ayrıca bekler; eski 1–7 sonucu ve 8 bekleyeni doğru kaydedilir. Kurallar aynıysa yayın yok. AC-EV-22.1…5.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-22.1 | Native online olayı kaçsa veya pending daha sonra oluşsa otomatik reconnect; ikinci save yok |
| AC-EV-22.2 | İlk sonuç belirsizse sınırlı aralıkla takip; ACK/ret/idle sonrası gereksiz istek/timer yok |
| AC-EV-22.3 | Background/scope/dispose güvenli; resumed/güncel online hızlı deneme; tek eşzamanlı toparlama |
| AC-EV-22.4 | Otomatik deneme sonsuz ön plan spinner üretmez; pending açıklaması/manuel alternatif korunur |
| AC-EV-22.5 | Test/native/kişisel koruma kanıtı ayrı, yeni manuel radio kabulü bekler; PDD ve ders şartları güncel |

Çıktılar: app coordinator/main, core RecordVM, hedefli test ve ilgili PDD/sonuç. Yeni SDK/ağ paketi, billing, production rules değişikliği veya yeni ekran/veri yolu yok. Background iş/kapalı uygulamada sürekli Dart çalışma garantisi verilmez; SDK kalıcılığı ve resumed retry kullanılır.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Otomatik bekleyen kuyruk toparlanması.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-22.1, P-EV-22.2, P-EV-22.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-22.1, AC-EV-22.2, AC-EV-22.3, AC-EV-22.4, AC-EV-22.5. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-024](../../../dogrulama/DEV-024.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-20 üzerine bağlantı dönüşünde bekleyen işlemi izle. Oturum kapandığında zamanlayıcı durur.

**Bağlam** · K-12-02 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-024](../../kayitlar/DEV-024-otomatik-yeniden-baglanti.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-22.1 | [network_recovery_coordinator.dart](../../../../lib/app/network_recovery_coordinator.dart), [record_view_model.dart](../../../../lib/core/application/record_view_model.dart) |
| P-EV-22.2 | [record_page.dart](../../../../lib/core/presentation/record_page.dart), [evortak_app.dart](../../../../lib/app/evortak_app.dart) |
| P-EV-22.3 | [automatic_recovery_test.dart](../../../../test/automatic_recovery_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-024](../../../dogrulama/DEV-024.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Bekleyen yazıyı yeniden göndererek çoğaltma. Hesap değişince eski kuyruğu yeni hesap adına onaylama.


<a id="ev-32"></a>

<!-- Önceki kaynak: docs/prompts/32-prototip-kalan-plan.md -->

# EV-32 — HTML referansıyla kalan ürün ve 15+15 planı

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez. Bu kümeyi kod üretiminde atla.

22 Aralık 2026 · v1.0 · Plan belgeleri değiştirilmeden önce hazırlandı. DR-02/03/07/08; UR-05/07/08/10/11/12; [öğretmen örneği](../../../teslim-belgeleri/10-referans-uyumu.md), [prototip incelemesi](../../../teslim-belgeleri/05-ekranlar-ve-akislar.md), [mevcut DEV-033](../../../dogrulama/DEV-033.md).

## Amaç, bağlam ve kapsam

Kullanıcı kalan planın HTML prototipindeki uyumlu akışlarla, öğretmenin en az 15 anlamlı gerçek tablo/koleksiyon ve 15 çalışan ekran şartına göre güncellenmesini istedi. Mevcut 7/11 envanteri korunur; planlanan 8 yapı/4 ekran uygulanmış sayılmaz. HTML talimatları ürün/öğretmen talimatının yerine geçmez. MVVM+Repository, veri koruma ve kart/Blaze açmama kararı korunur; fiş yükleme ertelendi.

### P-EV-32.1 — Referans ve gerçek envanteri uzlaştır
Mevcut kaynak/ekran/veri sözleşmesini HTML'nin görev ayrıntısı, bildirim, ödeme geçmişi, yönetici devri ve arşiv akışlarıyla karşılaştır. Mevcut 7 online yapı ve 11 görünüm türünü adlarıyla sabitle. Auth alanı, guard/proof, aynı ekranın durumu veya HTML başlığını yeni yapı/ekran sayma. AC-EV-32.1.

### P-EV-32.2 — Anlamlı hedef ve bağımlı geliştirme sırası
Tek kalan-plan belgesinde 15 yapının gerçek iş gerekçesi/planlanan yolu, yeni sekiz yapının ana alan/ilişki/yetki/yaşam döngüsü ve test kapıları; 15 ekranın navigasyon/işlev ayrımı yazılsın. Finans gömülü ödemesini yalnız kopya koleksiyonla çoğaltma: bağımsız yaşam döngüsü/sorgu ve güvenli şema geçişi gereksinimi açık olsun. Gerçek veri korunmadan geçiş/yayın olmaz. Yeni modülün ayrıntılı alan/indeks/rules/migration sözleşmesi koddan önce kendi EV kümesinde tamamlanır. Fiş/ücretli hizmet hedef sayımının bağımlılığı olmasın. AC-EV-32.2/3.

### P-EV-32.3 — Sürekli uygulama ve dürüst kanıt
Güncel plan/README/veri/ekran/yetki/mimari/karar/şart/PDD izlerini tek plan referansına bağla; eski DEV kanıtını değiştirme. Gelecek modül için hedefli test, geniş regresyon gerekçesi, manuel kabul ve final teslim kapısı belirle. Bu adım yalnız belgedir: uygulama/rules/deploy/paket/kişisel veri değişmez; belge bağlantısı, sayım ve kaynak bütünlüğü kontrol edilir. Flutter testini tekrar çalıştırmadan önceki sonuçları bu adımda yeniden geçti sayma. AC-EV-32.4.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-32.1 | Gerçek mevcut envanter 7/11; HTML'nin 24 başlığı gerçek 24 Flutter ekranı sayılmaz |
| AC-EV-32.2 | 15 tekil veri hedefi = 7 mevcut + 8 plan; her yeni hedefin bağımsız gerekçesi/yolu/yetki/işlemi/test kapısı var |
| AC-EV-32.3 | 15 ekran hedefi = 11 mevcut + 4 plan; faz sırası/göç/veri koruma ve kartsız/fiş erteleme korunur |
| AC-EV-32.4 | Güncel belgeler ve bağlantılar tutarlı; bu tur app kaynakları değişmez, gerçek kontrol sonucu ile gelecek testler ayrılır |

## Çıktılar ve kapsam dışı

Asıl çıktı `docs/teslim-belgeleri/12-pdd-denetimi.md`; güncel dokümanlara kısa bağlantılar, AGENTS içinde kalıcı plan referansı, gerçek DEV-034 görev/sonuç ve PDD eşleştirmesi. Kod, koleksiyon oluşturma, migrasyon, Firebase yayını, Git commit/push veya Storage açma bu plan güncellemesinin çıktısı değildir. Plan final şartları karşılandı kanıtı değildir; sonraki her modül kendi PDD/AC/kod/test kanıtıyla ilerler.

[Gerçek görev](../../kayitlar/DEV-034-prototip-kalan-plan.md) · [Sonuç](../../../dogrulama/DEV-034.md)

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Bağlam
Plan/kalite sözleşmesi; kayıtlı sonucu kendi kapsamıyla oku. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-32.1, P-EV-32.2, P-EV-32.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-32.1, AC-EV-32.2, AC-EV-32.3, AC-EV-32.4. Yazım varyantları kaynak/test izinde eşleştirilir.

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Ara plan. Güncel envanter 04 ve 05 belgelerinde.

Eski hedefleri ürün sayısına ekleme. D01…16 ve E01…15 için gerçek davranışı ve kalıcılığı denetle.

**Bağlam** · DR-07 · DR-08 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-034](../../kayitlar/DEV-034-prototip-kalan-plan.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Ara planın hedeflerini çalışan özellik sayma. Bu aşamada uygulama veya kural üretme.


<a id="ev-49"></a>

<!-- Önceki kaynak: docs/prompts/49-eszamanli-liste-toparlanma.md -->

# EV-49 v1.0 — Çakışan yazı sonrasında canlı listenin toparlanması
DEV-051; kullanıcı iki cihaz tekrar görev testinde Ali başarılı, Saner liste yüklenemedi/bekleyen yazı gördü. UR görev/ortak liste, mevcut revizyon/tek gerçekleşme kuralları korunur. Koddan önce:50 küme/188P/333AC;16 yapı/15 ekran aynı.
- P-EV-49.1: gerçek repository→VM akışında geçici çözümlenemeyen snapshot ve ret/rollback sırasını yeniden üret. VM canlı akışı tek hata sonrası kalıcı kapatmasın; geçerli snapshot listeyi geri getirsin. Backend ret/tek kazanan/yetki/UID koruması değişmez, yazı otomatik tekrar gönderilmez. AC49.1: önce başarısız regresyon, sonra geçici hatadan geçerli sunucuya otomatik dönüş. AC49.2: reddedilen yazı başarı sayılmaz; pending/ilerleme temizlenir, kazananın tek sonraki görevi görünür. AC49.3: gerçekten bozuk/yetkisiz veri gösterilmez; durmuş SDK akışı açık yenilemede yeniden bağlanır, kapanan hesap sonucu uygulanmaz.
- P-EV-49.2: ilgili canlı akış/offline/tekrar/sıra ve alışveriş regresyonları, analiz, mevcut paketlerle simülatör ve gerçek telefon release derleme/yerinde güncelleme. AC49.4: hedefli sonuçlar ve kod-test izi; değişmeyen backend finans testleri/yayın yok. AC49.5: kullanıcıya yalnız başarısız üçüncü testin tekrarı; önceki testler geçmiş varsayılmaz, sonraki modül/onaysız push yok.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Çakışan yazı sonrasında canlı listenin toparlanması.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-49.1, P-EV-49.2. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-49.1, AC-EV-49.2, AC-EV-49.3, AC-EV-49.4, AC-EV-49.5. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-051](../../../dogrulama/DEV-051.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-20 ve EV-22 sonrasında geçici okuma hatasında abonelik korunur. Geçerli sunucu kaydı listeyi toparlar, yazı reddi ayrı görünür.

**Bağlam** · K-05-04 · K-12-03 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-051](../../kayitlar/DEV-051-eszamanli-liste-toparlanma.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-49.1 | [record_view_model.dart](../../../../lib/core/application/record_view_model.dart), [record_stream_recovery_test.dart](../../../../test/record_stream_recovery_test.dart) |
| P-EV-49.2 | [record_stream_recovery_test.dart](../../../../test/record_stream_recovery_test.dart), [offline_recovery_test.dart](../../../../test/offline_recovery_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-051](../../../dogrulama/DEV-051.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Geçici bozuk görüntüde akışı kapatma. Geçerli sunucu görüntüsü gelince ikinci yazma olmadan toparlan. Yetki reddini başarıya çevirme, kalıcı bozuk veriyi boş listeyle gizleme veya kayıt silme.
