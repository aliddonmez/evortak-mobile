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
