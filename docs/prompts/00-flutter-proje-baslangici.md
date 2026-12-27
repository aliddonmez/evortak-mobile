# EV-00 — Flutter projesini başlangıçtan kurma

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.0 · 18 Aralık 2026 · Tür: Flutter başlangıcının geriye dönük geliştirme sözleşmesi. İlk dilimin gerçek geçmişi DEV-001'dir; aşağıdaki düzenli metinler bugün yeniden oluşturulmuştur.

## Amaç

EvOrtak'ın Flutter proje kimliğini, geliştirme araçlarını ve ilk bağımlılık sınırlarını kurarak görev/alışveriş geliştirmesine hazır bir temel oluşturmak.

## Bağlam

DR-01/06/07/08 ve [mimari](../onceki-belgeler/03-teknik-mimari.md). Başlangıç noktası boş Flutter projesidir; sonradan gelen Auth bu adımın önkoşulu değildir. Referans alınan ürün davranışı Swift'ten gelir; bütün çıktılar bu Flutter projesinin dosyalarıdır. [Ortak bağlam](kayitlar/KUME-DIZINI-onceki.md) her promptla birlikte kullanılır.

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
Geriye dönük belge yazarken komutları yeniden çalıştırmadıysan bunu açık yaz.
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

- [pubspec.yaml](../../pubspec.yaml), [pubspec.lock](../../pubspec.lock), [analysis_options.yaml](../../analysis_options.yaml)
- [main.dart](../../lib/main.dart), [EvOrtakApp](../../lib/app/evortak_app.dart)
- [MemoryRepository](../../test/support/memory_repository.dart)
- [İlk gerçek görev](kayitlar/DEV-001-flutter-ilk-aktarim.md), [ilk doğrulama](../dogrulama/DEV-001.md)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — DEV-013: Flutter başlangıç fazı açıkça tamamlandı. Bu sözleşme güncel koddan/gerçek kayıtlardan yeniden oluşturuldu; ilk geliştirmede aynen verilmiş prompt iddiası yoktur. Kaynak ve ayarlar değiştirilmedi.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

Boş Flutter uygulamasında Türkçe kişisel kabuğu kur. Bugün ve Alışveriş ilk dilimdir. Son sekme düzenini EV-42 ile tamamla.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-001](kayitlar/DEV-001-flutter-ilk-aktarim.md) · [DEV-013](kayitlar/DEV-013-flutter-pdd-tam-denetim.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-00.1 | [pubspec.yaml](../../pubspec.yaml), [Info.plist](../../ios/Runner/Info.plist) |
| P-EV-00.2 | [pubspec.lock](../../pubspec.lock), [pubspec.yaml](../../pubspec.yaml) |
| P-EV-00.3 | [main.dart](../../lib/main.dart), [evortak_app.dart](../../lib/app/evortak_app.dart) |
| P-EV-00.4 | [personal_flows_test.dart](../../test/personal_flows_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-001](../dogrulama/DEV-001.md) · [DEV-013](../dogrulama/DEV-013.md)
