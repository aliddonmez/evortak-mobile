# EvOrtak — Veri modeli ve ilişkiler

> Güncel teslim eki · Bu belgedeki yönlendirme ve açıklamalar sonradan düzenlendi. Özgün geliştirme girdileri [DEV dizininde](../prompts/kayitlar/README.md) korunur.

## Güncel kullanım / okuma eki · Firestore alanları

| Gösterim | Anahtar | Değer |
|---|---|---|
| `field: Type \| null` | Zorunlu | Geçerli değer veya açık null |
| `field?: Type \| null` | Atlanabilir | Varsa geçerli değer veya açık null |
| `field: Type` | Zorunlu | Geçerli, null olmayan değer |
| `field?: Type` | Atlanabilir | Varsa null olmayan değer |

Türü ortak yazılan adlarda her anahtar ayrı değerlendirilir. Durum geçişleri bu tablodan daha dar olabilir. Örneğin açık görevde tamamlanma alanları null, tamamlanan görevde yapan UID ve onaylı sunucu zamanı zorunludur. Geçici bekleyen SDK görünümü kalıcı şemayı değiştirmez.

UID ve homeID yetki anahtarlarıdır. Tutarlar tam kuruştur. Sunucu zamanları Timestamp, D14 işlem zamanları milisaniye cinsinden int değerlerdir.

## 16 anlamlı online iş yapısı

| Kimlik | Yol | İş gerekçesi | Alanlar | Kesin kurallar |
|---|---|---|---|---|
| D01 | `households/{home}` | Ev kimliği, yönetim ve aktif üye sınırı | name: String, ownerID: String, memberIDs: List<String>, createdAt: Timestamp. Yalnız bu dört alanla kurulur. Sonradan deletedAt?: Timestamp, adminTransferId?: String \| null, adminEpoch?: String | [Kural](../../firebase/firestore.rules#L710) · [EV-15](../prompts/Modules/Household/base.md#ev-15), [EV-16](../prompts/Modules/Household/base.md#ev-16), [EV-38](../prompts/Modules/Household/authz.md#ev-38), [EV-41](../prompts/Modules/Household/authz.md#ev-41) |
| D02 | `users/{uid}/membership/current` | Bir hesabın tek aktif evi ve üyelik nesli | householdID: String. Kurucuda tek alan, davetle katılımda ayrıca inviteID: String zorunlu | [Kural](../../firebase/firestore.rules#L679) · [EV-15](../prompts/Modules/Household/base.md#ev-15), [EV-16](../prompts/Modules/Household/base.md#ev-16) |
| D03 | `households/{home}/members/{uid}` | Ev içinde paylaşılabilen görünen ad | displayName: String (tek alan) | [Kural](../../firebase/firestore.rules#L754) · [EV-15](../prompts/Modules/Household/base.md#ev-15), [EV-16](../prompts/Modules/Household/base.md#ev-16) |
| D04 | `invitations/{token}` | Süreli, tek kullanımlık katılım | householdID, householdName, createdBy, status: String. createdAt, expiresAt: Timestamp. ownerEpoch?: String (yoksa boş dönem). Yalnız kabulde usedBy: String ve usedAt: Timestamp birlikte eklenir | [Kural](../../firebase/firestore.rules#L1032) · [EV-15](../prompts/Modules/Household/base.md#ev-15), [EV-38](../prompts/Modules/Household/authz.md#ev-38) |
| D05 | `households/{home}/tasks/{id}` | Planlanan görev ve ortak işlemleri | id, title: String. done: bool. _revision: int. dueAt, completedAt: Timestamp \| null. completedBy, completedByName: String \| null. completionId?, assignedTo?, claimedBy?, repetition?, nextTaskId?, previousTaskId?: String \| null. rotationMemberIds?: List<String> \| null. rotationIndex?: int \| null | [Kural](../../firebase/firestore.rules#L834) · [EV-18](../prompts/Modules/Tasks/base.md#ev-18), [EV-19](../prompts/Modules/Tasks/authz.md#ev-19), [EV-21](../prompts/Modules/Tasks/base.md#ev-21), [EV-23](../prompts/Modules/Tasks/base.md#ev-23), [EV-34](../prompts/Modules/Tasks/base.md#ev-34) |
| D06 | `households/{home}/shopping/{id}` | Ürün, miktar, satın alma ve üstlenme | id, name, quantity: String. purchased: bool. _revision: int. claimedBy?: String \| null. Satın alınmış üründe etkin üstlenme yok | [Kural](../../firebase/firestore.rules#L996) · [EV-17](../prompts/Modules/Shopping/base.md#ev-17), [EV-26](../prompts/Modules/Shopping/authz.md#ev-26) |
| D07 | `households/{home}/expenses/{id}` | Gider/fatura, pay ve finans projeksiyonu | V1 tam 31, V2 tam 33 anahtar. 30 alan ve updatedAt: Timestamp. V2 ayrıca schemaVersion: int = 2, paymentIDs: List<String> içerir. V2 payments boş haritadır. Aşağıdaki tip dökümünü kullan | [Kural](../../firebase/firestore.rules#L317) · [EV-31](../prompts/Modules/Expenses/base.md#ev-31), [EV-39](../prompts/Modules/Expenses/base.md#ev-39) |
| D08 | `households/{home}/taskCompletions/{eventID}` | Silinmeyen gerçekleşme/geri alma olayı | Tam 16 zorunlu anahtar. id, taskId, title, completedBy: String. completedAt: Timestamp. createdRevision, revision: int. assignedTo, claimedBy, completedByName, repetition, undoneBy: String \| null. dueAt, undoneAt: Timestamp \| null. rotationMemberIds: List<String> \| null. rotationIndex: int \| null | [Kural](../../firebase/firestore.rules#L800) · [EV-34](../prompts/Modules/Tasks/base.md#ev-34), [EV-35](../prompts/Modules/Tasks/base.md#ev-35) |
| D09 | `users/{uid}/notificationPreferences/current` | Hesap bazında bildirim görünürlüğü | Tam 8. uid: String. schemaVersion: int = 1. revision: int. inAppEnabled, taskChanges, payments, invitations: bool. updatedAt: Timestamp | [Kural](../../firebase/firestore.rules#L190) · [EV-36](../prompts/Modules/Notifications/base.md#ev-36) |
| D10 | `users/{recipient}/notifications/{id}` | Gerçek kaynak olayının alıcı kaydı | Tam 10. id, recipientUID, homeID, type, sourceID, actorUID: String. sourceRevision: int. createdAt: Timestamp. readAt, hiddenAt: Timestamp \| null | [Kural](../../firebase/firestore.rules#L173) · [EV-36](../prompts/Modules/Notifications/base.md#ev-36), [EV-38](../prompts/Modules/Household/authz.md#ev-38), [EV-39](../prompts/Modules/Expenses/base.md#ev-39) |
| D11 | `households/{home}/adminTransfers/{id}` | Karşılıklı yönetici devri teklifi ve kararı | Tam 10. id, homeID, fromUID, toUID, targetMembershipKey, status: String. revision: int. createdAt: Timestamp. decidedAt: Timestamp \| null. decidedBy: String \| null. Beklerken son iki alan null | [Kural](../../firebase/firestore.rules#L214) · [EV-38](../prompts/Modules/Household/authz.md#ev-38) |
| D12 | `householdArchives/{home}` | Son üyeye verilmiş salt okunur kapanış hakkı | Tam 8. homeID, name, archivedBy, authorizedReaderUID, reason: String. schemaVersion: int = 1. createdAt, archivedAt: Timestamp | [Kural](../../firebase/firestore.rules#L68) · [EV-41](../prompts/Modules/Household/authz.md#ev-41) |
| D13 | `households/{home}/expenses/{expense}/financePayments/{id}` | Canonical kısmi ödeme ve rezervasyonu | Tam 5. homeID, expenseID, correctionID: String. sourceRevision: int. correctionID işaretçi yokken boş dizge. payment tam 8 alanlı harita (id, debtor, creditor, status, reversal, requester: String. amount, revision: int) | [Kural](../../firebase/firestore.rules#L591) · [EV-39](../prompts/Modules/Expenses/base.md#ev-39) |
| D14 | `households/{home}/expenses/{expense}/paymentCorrections/{id}` | Karşı taraf onaylı geri alma talebi | Tam 13. id, homeID, expenseID, paymentID, requester, counterparty, status: String. revision, sourceRevision, createdAt: int. decidedAt: int \| null. decisionOp: String \| null. legacy: bool | [Kural](../../firebase/firestore.rules#L605) · [EV-39](../prompts/Modules/Expenses/base.md#ev-39) |
| D15 | `households/{home}/billTemplates/{series}` | Tutar taşımayan aylık dönem şablonu | Tam 12. id, creator, payer, title, category, lastOp, sourceID: String. anchor, revision, lastYear, lastMonth: int. active: bool | [Kural](../../firebase/firestore.rules#L642) · [EV-39](../prompts/Modules/Expenses/base.md#ev-39) |
| D16 | `households/{home}/expenseReceipts/{expense}` | Tek özel JPEG/PNG/PDF belge yaşam döngüsü | Tam 11. schemaVersion: int = 1. homeID, expenseID, creatorUID, uploadID, path, contentType, status: String. size: int (1–1.048.576). createdAt, updatedAt: Timestamp | [Kural](../../firebase/firestore.rules#L20) · [EV-45](../prompts/Modules/Expenses/authz.md#ev-45), [EV-46](../prompts/Modules/Expenses/base.md#ev-46), [EV-47](../prompts/Modules/Expenses/base.md#ev-47) |

**D07** · **Kesin finans alan tipleri:** title trim1…500; category/split sınırlı String; id/creator/payer/series/base/lastOp String; names Map<String, String>; participants List<String>; shares/approved/pending Map<String, int> kuruş; cumulative List<int> (shares değerlerinin participants sırasındaki birikimli toplamı); reversing Map<String, int> bekleyen geri alma sayısı; locks List<String>; total/revision/year/month/day/anchor int; paid/cancelled/draft/monthly bool; payments Map<String, ödeme>; history List<olay>; opIds List<String>. V2 wire paymentIDs List<String>, schemaVersion int=2. Cumulative sonu total, opIds birebir history uzunluğu ve tekil, lastOp history son op; para projeksiyonları canonical ledger ile aynı olmalı. Draft total0, paid=false, participants/shares boş; draft olmayan total>0 ve dağıtım tamdır. Creator kendi payına borç ödeme bildirimi oluşturmaz; borçlu payer dışında kalan katılımcıdır.
## İlişkiler ve bütünlük
Ev 1→n üye profili, görev, ürün, gider, gerçekleşme, devir ve şablon; hesap 0→1 aktif üyelik ve 1→n alıcı bildirimidir. Auth hesabı kimlik kaynağıdır, ayrı koleksiyon sayılmaz. Üye listesi ile current üyelik birlikte güncellenir. Görev parent/child bağları karşılıklıdır; gerçekleşme silinen göreve ait snapshot'ı korur. Gider 1→n ödeme ve düzeltme; şablon 1→n dönem gideri; gider 0→1 belge. Arşiv kaydı kaynak eve salt okunur hak verir, veri kopyası üretmez.

Owner memberIDs içinde olmalı; üyelik nesli tekrar katılmayı ayırır. Giderde participants/names/shares/cumulative tutarlı, yeni üye eski paylara eklenmez. Onaylı ödeme, pending rezerv ve düzeltme canonical kayıtlarla projeksiyon/guard eşleşmeden değişmez. Bildirim kaynak geçişiyle aynı atomik işlemde doğar. Belge Storage yolu metadata/uploadID ile birebir eşleşir.

## Teknik destek kayıtları — veri sayımına dahil değil
`tasks/_state`, `shopping/_state`: schemaVersion=1, revision, görev için optional historyTaskId. `finance/state`: revision, expenseId, lastOp, counts. `financeChecks/{expense}_{index}`: expenseId, operation, index. `financeLegacy/{expense}/versions/{revision}` immutable V1 snapshot. `financeMigrations/{expense}`: version=2, phase, sourceRevision, paymentIDs, cursor, lastRequests. `receiptQuota/global`: uploads, bytes, lastHome, lastExpense, lastUpload, updatedAt. Bunlar 16 iş varlığını yapay olarak artırmaz.

## Kişisel depolama
Guest ve base64url UID dizinlerinde tasks-v1.json/shopping-v1.json, zarf `{version:1, records:[…]}`. Yerel görev alanları [ortak bağlamın kişisel kalıcılık bölümünde](../prompts/Rules/general_rules.md) ve [modelde](../../lib/features/tasks/domain/home_task.dart) bulunur. Ürün yalnız id/name/quantity/purchased içerir. Son e-postalar en fazla 5; parola/token saklanmaz. Yerel veri merkezi ortak backend sayılmaz ve ortak eve otomatik taşınmaz.

## CRUD ve silme politikası
Görev/ürün iş kuralı altında create/read/update/delete; üyelik/profile/davet bitişi atomik yaşam döngüsüyle silinebilir. Gider iptali tombstone, ödeme/düzeltme/gerçekleşme/devir/arşiv kayıtları korunur. Bildirim silmek yerine hiddenAt; arşiv kaynakları readonly; belge kaldırma yalnız ek metadata/nesnesi. Kapalı ev kaynakları silinmez, sonradan arşiv hakkı üretilmez.

## Sorgu ve indeks
Finans collection-group filtreleri homeID'yi zorunlu taşır. Ödeme taraf/durum, düzeltme taraf/durum bileşik indeksleri aşağıda verilmiştir. Alıcı bildirimleri 50'lik cursor; görev geçmişi evde son100, görev özelinde saklanan geçmiş; devir son50 ve bildirimden tekil kaynak odaklama. Ready belge listesi tek status==ready limit≤500; arşivde yalnız tekil yetkili belge get.

## Güncel indeks eki

[İndeks tanımları](../../firebase/firestore.indexes.json) sorgu alanlarının sırasını belirler. Filtrede ev kimliği zorunludur. İndeks izin vermez. Okuma sınırları için [06](06-yetkilendirme.md) geçerlidir.

| Grup | Kapsam | Sıralı alanlar |
|---|---|---|
| financePayments | COLLECTION_GROUP | homeID ASCENDING, payment.status ASCENDING |
| financePayments | COLLECTION_GROUP | homeID ASCENDING, payment.debtor ASCENDING |
| financePayments | COLLECTION_GROUP | homeID ASCENDING, payment.creditor ASCENDING |
| financePayments | COLLECTION_GROUP | homeID ASCENDING, payment.debtor ASCENDING, payment.status ASCENDING |
| financePayments | COLLECTION_GROUP | homeID ASCENDING, payment.creditor ASCENDING, payment.status ASCENDING |
| paymentCorrections | COLLECTION_GROUP | homeID ASCENDING, status ASCENDING |
| paymentCorrections | COLLECTION_GROUP | homeID ASCENDING, requester ASCENDING |
| paymentCorrections | COLLECTION_GROUP | homeID ASCENDING, counterparty ASCENDING |
| paymentCorrections | COLLECTION_GROUP | homeID ASCENDING, requester ASCENDING, status ASCENDING |
| paymentCorrections | COLLECTION_GROUP | homeID ASCENDING, counterparty ASCENDING, status ASCENDING |
