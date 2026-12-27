# EV-21 — Ortak görev günlük/haftalık tekrar

22 Aralık 2026 · v1.0 · Koddan önce sözleşme. UR-04/05/12, K-05-03/04, KD-07/08/09/11, DR-06. Önce ortak tekrar; dönüşümlü üye sırası ayrı dilim. Swift salt okunur ürün referansı, öğretmen PDD kuralları önceliklidir.

### P-EV-21.1 — Tekrar ve zincir domain sözleşmesi
Ortak TaskTiming günlük/haftalık kabul etsin; tek completion tek yeni açık occurrence doğursun, planlanan tarihten tamamlamadan sonraki ilk uygun takvim tarihine atlasın. Mevcut TaskRules günlük/haftalık algoritması yeniden kullanılır. Tamamlanan kaydın nextTaskId'sine ek reciprocal previousTaskId yalnız shared kaynakta eklenir; undo yalnız açık child'ı atomik kaldırır, child tamamlandıysa reddeder. Child'daki bilinçli başlık/tarih/tekrar değişikliği korunur. Silme yalnız seçili kaydı siler; komşu bağlar aynı pakette temizlenir. Rotation bu dilimde hâlâ ret. AC-EV-21.1/2/3.

### P-EV-21.2 — Wire ve backend atomik bağlantı
repeat/nextTaskId/previousTaskId optional nullable, eski EV-18/19 belgeleri okunabilir; bilinmeyen/bozuk alan ret. Timestamp/gerçek yapan/server zamanı/assignee/claim kuralları korunur. Revision'lı tek batch parent completion+child, undo+child delete, delete+komşu detach içerir. Backend parent-child karşılıklı bağını getAfter ile doğrulasın; parent tek başına completion, sahte ikinci child, stale revision, completed child undo, yetkisiz ev yazısı reddedilsin. Takvim hesabı domain'de; backend child tarihini parent'tan ileri ve bağlantıyı aynı revision'da doğrular, tüm yerel saat dilimi hesabını yaptığını iddia etmez. AC-EV-21.2/3/4/5.

### P-EV-21.3 — Mevcut form ve kartlar
Ortak tarihli formda mevcut Tekrar seçicisini aç; Tek sefer/Her gün/Her hafta ve Vazgeç davranışı kişisel formdaki gibi. Mevcut kart tekrar bilgisini göstersin; yeni tasarım/bağımsız ekran üretme. Claim/erteleme yeni occurrence üretmez; kaydetme hatası formu kapatmaz. Offline/pending/retry DEV-022 mekanizması korunur. AC-EV-21.1/5/6.

### P-EV-21.4 — Gerçek doğrulama ve kabul
Domain/VM/codec/widget ve doğrudan loopback demo backend kontrolleriyle bağlantı/undo/edit/delete/race/old-read doğrula. Analiz, uygun regresyon, normal imzalı iOS/Keychain ve kişisel JSON korunumu; yalnız Flutter rules yayını. Yeni manuel adımları otomatik geçti sayma. Güncel PDD/kod/test eşleştirmesi ve 15+15 açık durumu bildir. AC-EV-21.1…7.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-21.1 | Günlük/haftalık ortak tarihli görev kaydedilir; gecikmede tek ileri child oluşur |
| AC-EV-21.2 | Completion+child ve undo+child delete tek revision; ikinci completion/stale batch reddedilir |
| AC-EV-21.3 | Açık child düzenlemeleri undo'da korunur; tamamlanan child undo'yu engeller; silme komşuları ayırır |
| AC-EV-21.4 | Doğrudan sahte/eksik/çift child/başka ev/actor yazıları backend'de reddedilir |
| AC-EV-21.5 | Eski görevler okunur, kişisel kayıtlar ve assignment/claim/DEV-022 davranışı korunur |
| AC-EV-21.6 | Ortak form Tekrar açılır, iptal korunur ve mevcut tasarıma uyar; rotation hâlâ kapalı |
| AC-EV-21.7 | Gerçek otomatik/native sonuçlar ve yeni manuel kabul ayrıdır; 15+15 tamamlandı denmez |

Saat dilimi: mevcut referans gibi completion yapan cihazın yerel takvim/saat hesabı; wire anı Timestamp'tir ve diğer cihaz yerel gösterir. Ev çapında sabit IANA zaman dilimi/cihaz değişiminde DST politikası AK-06 olarak açık, bu dilimde çözüldü denmez. Yeni periyodiklik aylık değildir. Kişisel JSON formatı korunur; yeni reciprocal alan yalnız shared wire'dadır.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Ortak görev günlük/haftalık tekrar.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-21.1, P-EV-21.2, P-EV-21.3, P-EV-21.4. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-21.1, AC-EV-21.2, AC-EV-21.3, AC-EV-21.4, AC-EV-21.5, AC-EV-21.6, AC-EV-21.7. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-023](../dogrulama/DEV-023.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-19 ve EV-20 sonrası tekrarda tek çocuk kayıt oluşur. Çocuk tamamlanmışsa geri almayı reddet.

**Bağlam** · K-05-03 · K-05-04 · K-12-03 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-023](kayitlar/DEV-023-ortak-gorev-tekrari.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-21.1 | [task_rules.dart](../../lib/features/tasks/domain/task_rules.dart), [shared_task_rules.dart](../../lib/features/tasks/domain/shared_task_rules.dart) |
| P-EV-21.2 | [firestore_task_repository.dart](../../lib/features/tasks/data/firestore_task_repository.dart), [firestore.rules 823](../../firebase/firestore.rules#L823) |
| P-EV-21.3 | [task_editor.dart](../../lib/features/tasks/presentation/task_editor.dart), [task_page.dart](../../lib/features/tasks/presentation/task_page.dart) |
| P-EV-21.4 | [shared_task_repeat_test.dart](../../test/shared_task_repeat_test.dart), [check_task_repeat_rules.py](../../tool/check_task_repeat_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-023](../dogrulama/DEV-023.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Tekrarlı görevi iki kez bitirince ikinci alt görev oluşmasın. Tamamlanmış alt görev varken üst işlemi geri alma.
