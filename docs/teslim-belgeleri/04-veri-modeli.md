# EvOrtak — Veri modeli ve ilişkiler

UID ve homeID yetki anahtarlarıdır; görünen adlar metin snapshot’ıdır. `?` opsiyonel alanı belirtir; ilgili codec açık null ile alan yokluğunun uyumunu denetler. Zorunlu alanın yanlış tipi, bilinmeyen şema ve geçersiz enum reddedilir. Paralar tam kuruş; server zamanı Timestamp, açıkça client-ms tanımlanan finans tarihleri int’tir.

## 16 anlamlı online iş yapısı

| Kimlik | Yol | İş gerekçesi | Alanlar | Kesin kurallar |
|---|---|---|---|---|
| D01 | `households/{home}` | Ev kimliği, yönetim ve aktif üye sınırı | name:String; ownerID:String; memberIDs:List<String>; createdAt:Timestamp; deletedAt?:Timestamp; adminTransferId?:String/null; adminEpoch?:String | [FL-04](prompts/04-ev-ve-uyelik.md) |
| D02 | `users/{uid}/membership/current` | Bir hesabın tek aktif evi ve üyelik nesli | householdID:String; inviteID?:String | [FL-04](prompts/04-ev-ve-uyelik.md) |
| D03 | `households/{home}/members/{uid}` | Ev içinde paylaşılabilen görünen ad | displayName:String | [FL-04](prompts/04-ev-ve-uyelik.md) |
| D04 | `invitations/{token}` | Süreli, tek kullanımlık katılım | householdID/householdName/createdBy:String; createdAt/expiresAt:Timestamp; status:String; ownerEpoch?:String; usedBy?:String; usedAt?:Timestamp | [FL-05](prompts/05-davet-ve-baglanti.md) |
| D05 | `households/{home}/tasks/{id}` | Planlanan görev ve ortak işlemleri | id/title:String; done:bool; completedAt?/dueAt?:Timestamp; completedBy?/completedByName?/completionId?/repetition?/nextTaskId?/previousTaskId?/assignedTo?/claimedBy?:String; rotationMemberIds?:List<String>; rotationIndex?:int; _revision:int | [FL-06](prompts/06-gorev-domain-ve-form.md), [FL-07](prompts/07-ortak-feed-offline-ve-yaris.md) |
| D06 | `households/{home}/shopping/{id}` | Ürün, miktar, satın alma ve üstlenme | id/name/quantity:String; purchased:bool; claimedBy?:String; _revision:int | [FL-09](prompts/09-alisveris.md) |
| D07 | `households/{home}/expenses/{id}` | Gider/fatura, pay ve finans projeksiyonu | 30 domain alanı + updatedAt:Timestamp; V2 schemaVersion:int=2 ve paymentIDs:List<String>. Ayrıntılı tipler FL-13 bağlamındadır. | [FL-13](prompts/13-gider-backend-ve-ekranlar.md), [FL-15](prompts/15-finans-semasi-ve-surum-uyumlulugu.md) |
| D08 | `households/{home}/taskCompletions/{eventID}` | Silinmeyen gerçekleşme/geri alma olayı | id/taskId/title/completedBy:String; assignedTo?/claimedBy?/completedByName?/repetition?/undoneBy?:String; dueAt?/undoneAt?:Timestamp; completedAt:Timestamp; rotationMemberIds?:List<String>; rotationIndex?:int; createdRevision/revision:int | [FL-08](prompts/08-gorev-ayrintisi-ve-gecmis.md) |
| D09 | `users/{uid}/notificationPreferences/current` | Hesap bazında bildirim görünürlüğü | uid:String; schemaVersion:int=1; revision:int; inAppEnabled/taskChanges/payments/invitations:bool; updatedAt:Timestamp | [FL-17](prompts/17-bildirim-merkezi-ve-tercihler.md) |
| D10 | `users/{recipient}/notifications/{id}` | Gerçek kaynak olayının alıcı kaydı | id/recipientUID/homeID/type/sourceID/actorUID:String; sourceRevision:int; createdAt:Timestamp; readAt/hiddenAt:Timestamp/null | [FL-17](prompts/17-bildirim-merkezi-ve-tercihler.md) |
| D11 | `households/{home}/adminTransfers/{id}` | Karşılıklı yönetici devri teklifi ve kararı | id/homeID/fromUID/toUID/targetMembershipKey/status:String; revision:int; createdAt:Timestamp; decidedAt:Timestamp/null; decidedBy:String/null | [FL-18](prompts/18-karsilikli-yonetici-devri.md) |
| D12 | `householdArchives/{home}` | Son üyeye verilmiş salt okunur kapanış hakkı | homeID/name/archivedBy/authorizedReaderUID/reason:String; schemaVersion:int=1; createdAt/archivedAt:Timestamp | [FL-19](prompts/19-ev-arsivi.md) |
| D13 | `households/{home}/expenses/{expense}/financePayments/{id}` | Canonical kısmi ödeme ve rezervasyonu | homeID/expenseID/correctionID:String; sourceRevision:int; payment:{id, debtor, creditor:String; amount:int; status, reversal, requester:String; revision:int} | [FL-14](prompts/14-odemeler-ve-duzeltmeler.md) |
| D14 | `households/{home}/expenses/{expense}/paymentCorrections/{id}` | Karşı taraf onaylı geri alma talebi | id/homeID/expenseID/paymentID/requester/counterparty/status:String; revision/sourceRevision/createdAt:int; decidedAt:int/null; decisionOp:String/null; legacy:bool | [FL-14](prompts/14-odemeler-ve-duzeltmeler.md) |
| D15 | `households/{home}/billTemplates/{series}` | Tutar taşımayan aylık dönem şablonu | id/creator/payer/title/category/lastOp/sourceID:String; anchor/revision/lastYear/lastMonth:int; active:bool | [FL-16](prompts/16-aylik-fatura-sablonlari.md) |
| D16 | `households/{home}/expenseReceipts/{expense}` | Tek özel JPEG/PNG/PDF belge yaşam döngüsü | schemaVersion:int=1; homeID/expenseID/creatorUID/uploadID/path/contentType/status:String; size:int; createdAt/updatedAt:Timestamp | [FL-20](prompts/20-masraf-belgesi-ve-inceleme.md) |

## İlişkiler ve bütünlük
Ev 1→n üye profili, görev, ürün, gider, gerçekleşme, devir ve şablon; hesap 0→1 aktif üyelik ve 1→n alıcı bildirimidir. Auth hesabı kimlik kaynağıdır, ayrı koleksiyon sayılmaz. Üye listesi ile current üyelik birlikte güncellenir. Görev parent/child bağları karşılıklıdır; gerçekleşme silinen göreve ait snapshot'ı korur. Gider 1→n ödeme ve düzeltme; şablon 1→n dönem gideri; gider 0→1 belge. Arşiv kaydı kaynak eve salt okunur hak verir, veri kopyası üretmez.

Owner memberIDs içinde olmalı; üyelik nesli tekrar katılmayı ayırır. Giderde participants/names/shares/cumulative tutarlı, yeni üye eski paylara eklenmez. Onaylı ödeme, pending rezerv ve düzeltme canonical kayıtlarla projeksiyon/guard eşleşmeden değişmez. Bildirim kaynak geçişiyle aynı atomik işlemde doğar. Belge Storage yolu metadata/uploadID ile birebir eşleşir.

## Teknik destek kayıtları — veri sayımına dahil değil
`tasks/_state`, `shopping/_state`: schemaVersion=1, revision, görev için optional historyTaskId. `finance/state`: revision, expenseId, lastOp, counts. `financeChecks/{expense}_{index}`: expenseId, operation, index. `financeLegacy/{expense}/versions/{revision}` immutable V1 snapshot. `financeMigrations/{expense}`: version=2, phase, sourceRevision, paymentIDs, cursor, lastRequests. `receiptQuota/global`: uploads, bytes, lastHome, lastExpense, lastUpload, updatedAt. Bunlar 16 iş varlığını yapay olarak artırmaz.

## Kişisel depolama
Guest ve base64url UID dizinlerinde tasks-v1.json/shopping-v1.json, zarf `{version:1, records:[…]}`. Görev yerel JSON alanları FL-02'de; ürün yalnız id/name/quantity/purchased. Son e-postalar en fazla 5; parola/token saklanmaz. Yerel veri merkezi ortak backend sayılmaz ve ortak eve otomatik taşınmaz.

## CRUD ve silme politikası
Görev/ürün iş kuralı altında create/read/update/delete; üyelik/profile/davet bitişi atomik yaşam döngüsüyle silinebilir. Gider iptali tombstone, ödeme/düzeltme/gerçekleşme/devir/arşiv kayıtları korunur. Bildirim silmek yerine hiddenAt; arşiv kaynakları readonly; belge kaldırma yalnız ek metadata/nesnesi. Kapalı ev kaynakları silinmez, sonradan arşiv hakkı üretilmez.

## Sorgu ve indeks
Finans collection-group filtreleri homeID'yi zorunlu taşır. Ödeme taraf/durum, düzeltme taraf/durum bileşik indekslerinin tam listesi FL-14'tedir. Alıcı bildirimleri 50'lik cursor; görev geçmişi evde son100, görev özelinde saklanan geçmiş; devir son50 ve bildirimden tekil kaynak odaklama. Ready belge listesi tek status==ready limit≤500; arşivde yalnız tekil yetkili belge get.
