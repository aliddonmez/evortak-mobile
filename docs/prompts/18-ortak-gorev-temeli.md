# EV-18 — Ortak görev temeli

21 Aralık 2026 · v1.0 · Yeni özellik; koddan önce hazırlanmıştır. UR-03/04/12; K-04-01/02/04 temel alt kapsamı, K-03-01/02, K-12-01/02. Swift ortak veri/gerçek yapan ve HTML yardımcı referanstır; hocanın şartları önceliklidir.

## Amaç ve sınır
Evimiz'de tek seferlik tarihsiz/tarihli ortak görev CRUD, tamamlama/geri alma ve gerçek yapanı bağla. Kişisel JSON ve ortak alışveriş korunur. Sorumlu seçimi, üstlenme, günlük/haftalık ortak tekrar ve dönüşüm sonraki dilimdir; mevcut kişisel tekrar aynen sürer. Yeni koleksiyon başlangıçtan bu sınırlı şemayla korunur; ileri alanlar henüz açılmaz.

## Sıralı küçük promptlar — gerçek uygulama metni

### P-EV-18.1 — Ortak görev şeması ve VM
HomeTask'ı JSON uyumluluğunu bozmadan kullan. Ortak VM actor UID ve güncel görünen ad okuyucusuyla çalışsın. Yeni görev personal=false; tek seferlik, ileri atama/claim/rotation alanları yok. Tamamlamada gerçek actor, geri almada actor/time temizliği; tamamlanmış görev düzenlenemez. Tarih ve kişisel tekrar davranışı değişmesin. Ortak tarih Timestamp, tamamlanma server timestamp olur; pending null tarih geçmişe sahte an eklemez. AC-EV-18.1/2.

### P-EV-18.2 — Ortak revision adaptörünü yeniden kullan
Alışverişin çalışan wire şemasını/yolunu koruyarak paylaşılan koleksiyon listener/batch/metadata/close işini ortak altyapıya çıkar. Küçük shopping/task codec'leri ile alan/tip/kimlik doğrulaması ayrı kalsın. Save, kaynak revision'ı ilk await'ten önce sabitlesin; eski form/listeyi yeni gelen snapshot sürümüne sessiz rebase etmesin. Sync feed VM ile revision'ın aynı anlık görüntüde kalmasını sağlasın. UID/ev kapanışı ve pending/ack/red korunur. AC-EV-18.3/4.

### P-EV-18.3 — Backend tek seferlik görev kuralları
households/{home}/tasks/_state schemaVersion=1/revision+1; görev id/title/dueAt/done/completedAt/completedBy/completedByName/_revision. Güncel verified member okur/yazar. Yeni görev done=false, actor/time null. Tamamlama başlık/tarihi korur, request.auth.uid ve request.time kaydeder; ad null veya o UID'nin gerçek ev profil adı. Geri alma time/actor/name null yapar. Tamamlanmış kaydın geçmişini değiştirme, state silme, stale/yarım paket, bilinmeyen alanlar, kişisel veya ileri tekrar/atama alanları ret. Aktif görev ad/tarih düzenlenebilir; silme ortak state artışına bağlı. AC-EV-18.2/3/5.

### P-EV-18.4 — Kaynak seçimi ve mevcut görev görünümü
Evimiz görevleri için UID/home bazlı ayrı workspace/model bağla; mevcut alışveriş workspace yaşam döngüsünü ortaklaştır, üyeliği iki kez gereksiz başlatma. TaskPage kişisel/ortak kaynağı seçsin, gate/retry/kişisel dönüş ve cache/pending metni erişilebilir olsun. Kart yapan adını gösterir, kimlik/e-posta ifşa etmez. Ortak editörde Alan=Evimiz ve pending Kapat; desteklenmeyen ortak tekrar seçicisi açılmaz. Hesap/ev değişimi eski route/editörü kapatır; onay beklerken yeni kaynağa silme gitmez. Tasarım korunur. AC-EV-18.4/6.

### P-EV-18.5 — Kanıt ve teslim durumu
Eski alışveriş/hesap/ev regresyonu; ortak görev VM create/done/undo/delete/repeat ret, widget gate/CRUD/pending, workspace UID/home ve domain şema kontrolleri. Demo rules aktör/ad/tarih sahteciliği, tarih tipi, ileri alan, stale/yarım paket/yarış/üyelik kaybı ret; gerçek kullanıcı verisine yıkıcı test yapma. Analyze/full suite, normal imzalı iOS/Keychain/update ve kişisel JSON hash koruması. Yalnız yetkili Flutter rules yayını. Gerçek iki hesap/offline kabulünü bekliyor yaz. AC-EV-18.1…7.

## Kabul kriterleri

| Kimlik | Ölçülebilir sonuç |
|---|---|
| AC-EV-18.1 | Kişisel kayıt/tekrar aynı kalır; ortak create/edit/delete doğru kaynakta, personal=false; ortak tekrar/ileri alan ret |
| AC-EV-18.2 | Tamamlama gerçek actor/server time, ad sahte olamaz; undo tüm yapan alanlarını temizler; completed düzenleme ret |
| AC-EV-18.3 | State tam +1; stale/yarım paket atomik ret; değişiklik eski sürümü sabitler, sessiz rebase yok |
| AC-EV-18.4 | UID/home/verification değişimi kaynakları kapatır; geç sonuç eski listeyi geri getirmez; kişisel kayıt taşınmaz |
| AC-EV-18.5 | Güncel verified member CRUD; yabancı/unverified/ayrılan/kapalı ev ve kişisel yol ret |
| AC-EV-18.6 | Swift düzeninde gerçek Evimiz CRUD/actor/gate/retry/pending/Kapat; kişisel alana dönüş erişilebilir |
| AC-EV-18.7 | Eski alışveriş/ev regresyonu ve yeni anlamlı otomatik/native kanıt; iki hesap manuel sonucu ayrı |

## Çıktılar
core/data ortak Firestore koleksiyon altyapısı; shopping/task codec adaptörleri; core/app household kayıt workspace'i ve iki ince tipli wrapper; TaskVM/TaskPage/TaskEditor ve main/session/kabuk; firebase/firestore.rules; anlamlı Dart ve demo rules testleri; güncel modül/şema/AC/sonuç belgeleri. Yeni paket/mimari sistemi veya Swift mutasyonu yok. Alışverişin kabul edilmiş şeması değişmez.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-04 ve EV-17 sonrası kişisel listeyi ortak evden ayır. Ortak görev yazısı ürün listesinin revizyonunu tüketmez.

**Bağlam** · K-03-01 · K-03-02 · K-04-01 · K-12-01 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-020](kayitlar/DEV-020-ortak-gorev-temeli.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-18.1 | [shared_task_rules.dart](../../lib/features/tasks/domain/shared_task_rules.dart), [task_view_model.dart](../../lib/features/tasks/application/task_view_model.dart) |
| P-EV-18.2 | [firestore_task_repository.dart](../../lib/features/tasks/data/firestore_task_repository.dart), [firestore_record_repository.dart](../../lib/features/household/data/firestore_record_repository.dart) |
| P-EV-18.3 | [firestore.rules 823](../../firebase/firestore.rules#L823) |
| P-EV-18.4 | [shared_task_workspace.dart](../../lib/app/shared_task_workspace.dart), [task_page.dart](../../lib/features/tasks/presentation/task_page.dart) |
| P-EV-18.5 | [shared_task_test.dart](../../test/shared_task_test.dart), [check_task_rules.py](../../tool/check_task_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-020](../dogrulama/DEV-020.md)
