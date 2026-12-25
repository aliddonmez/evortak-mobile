# FL-17 — Alıcıya özel bildirim merkezi ve tercihler

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Gerçek kaynak olayına bağlı tekil özel bildirimleri, kalıcı tercihleri ve güvenli navigasyonu tamamla.

## Bağlam
Gereksinim:UR-10; K-10-01/02/04/05; DR-02/03/05. Önkoşul:FL-03…16. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

D09 users/{uid}/notificationPreferences/current:uid, schemaVersion1, revision pozitif int, inAppEnabled/taskChanges/payments/invitations bool, updatedAt serverTimestamp. Eksik belge tümü true varsayılan okunur, otomatik yaratılmaz; bozuk belge hata. Yalnız verified sahibi read ve transaction revision+1 update. Tercih olay üretimini silmez, merkezde kategori görünürlüğüdür; tekrar açınca saklanan olay görünür. invitations etiketi Ev yönetimi hareketleri davet+deviri içerir. OS izin/cihaz alarm anahtarı burada yok.
D10 users/{recipient}/notifications/{id}:id, recipientUID, homeID, type, sourceID, sourceRevision, actorUID, createdAt, readAt, hiddenAt. createdAt sunucu request.time; readAt/hiddenAt başlangıçnull, yalnız alıcı metadata değiştirir. Kimlik type:homeID.length:homeID:sourceID:sourceRevision; path alıcısı kimliğin kapsamıdır. İçerik/kaynak/actor/type immutable, fiziksel delete yok, gizle/geri göster. Başlık/kişisel serbest mesaj saklanmaz, güvenli Türkçe metin type'dan türetilir. createdAt desc cursor/50 sayfalama; gizlenenler filtreyle geri bulunur.
Type listesi:taskAssigned/taskClaimed/taskCompleted, payment_report/payment_approve/payment_reject/payment_withdraw/payment_requestReversal/payment_acceptReversal/payment_rejectReversal, invitationAccepted, adminTransfer_pending/adminTransfer_accepted/adminTransfer_rejected/adminTransfer_cancelled. TaskAssigned yeni/changed assignee actor dışındaki aktif kişiye; TaskClaimed boş→actor claim'de eski sorumlu actor dışındaysa ona; TaskCompleted gerçek completion'da eski sorumluya actor farklıysa. Ödeme eylemi yalnız actor dışındaki karşı tarafa, sourceID=giderID/sourceRevision=giderrevision. Davet kabulünde güncel davet sahibi yöneticiye, sourceID=davetID/revision1; token UI/loga yazılmaz. Devir alıcıları FL-18'de. Kendisine veya ayrılmış kişiye olay yok, broadcast yok; normal görev en çok2 ilgili olay, finans/join1. Toplu onarımda aynıtype/alıcı tek olay, ilk değişen görev source; metin tüm işlerin tamamlandığını/adet iddiasını söylemez.
Bildirim kaynak task/finance/invite/transfer ile aynı batch/transaction, rules get/getAfter geçişi+alıcı+revision+actor doğrular. Aynı olay duplicatecreate yok; eski kayıtlar backfill edilmez. Alıcı read/metadata dışında sender başkasının inbox'unu okuyamaz. Kaynağı açarken güncel server üyelik/home/UID/verified tekrar kontrol; eski ev bildirimi genel erişim yok etiketiyle kalabilir ama eski özel kayıt açılmaz.
E13 Bugün rozetli zil ve Hesabım tercih grubundaki görünür Bildirimler satırından aynı sayfa. Önce gerçek olay listesi/okundu/gizle/ilgili kaydı aç/sayfalama; sonra görünürlük anahtarları ve en altta yerel cihaz alarm ayarı linki. Bildirime basmak karar/ödeme onayı vermez. Silinmiş task olayı yetkili history'ye; ödeme güncel gider detayına; davet Evim'e; devir aynı source talebe gider. UID/home kaybı açık kaynak sayfasını gizler.

## Sıralı küçük promptlar

### P-FL-17.1 — Domain plan ve sıkı codec

```text
NotificationPreferences/InboxNotification/NotificationIntent modelleri ve deterministik saf kaynak-alıcı planını kur. Domain gerçek kaynak actor/revision'dan çalışır; arbitrary recipient/metin API'si verme. Tercih anahtarını native alarm iznine bağlama.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-17 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-17.2 — Kaynakla atomik repository ve rules

```text
Task/finance/invite/devir repository hook'larında intent'leri aktif alıcıysa ekle. D09 transaction, D10 paged watch/read/metadata portları; sahte actor/type/source/replay ve recipient dışı okuma/yazı backend ret. Maksimum finans/bulk task aynı atomik write bütçesinde doğrulanmalı.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-17 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-17.3 — Merkez ViewModel ve kaynak guard

```text
Paged inbox/tercih portlarını UID modeline bağla; scope/dispose ve gecikmiş sonuçlar eski veriyi gizlesin. Badge yalnız yüklenmiş görünür unread olaylardan, cache/pending açık. Kaynak açılışında server üyeliği doğrulanmadan route oluşturma; okundu/gizle/restore doğru metadata işlemleri.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-17 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-17.4 — E13 ve ortak bildirim girişi

```text
Bugün unread rozetli zil ve Hesabım tercihlerindeki belirgin satır aynı E13'ü açsın. Önce liste/ilgili kaydı aç/okundu/gizle/sayfalama, sonra kategori anahtarları ve yerel cihaz alarm linki. Gizlenenleri göster/geri göster ve loading/error/empty/320px; bildirime dokunmak karar vermez.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-17 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-17.5 — Alıcı ve tekrar testleri

```text
Mert Saner sorumlu görevi üstlenir→yalnızSaner; self olay yok. Ödeme karşı tarafı, invite manager, devir hedefi doğru. Duplicate aynıID, metadata persistence, kategori aç-kapa veri korunumu, üyelik kaybında link ve mevcut yerel alarm davranışını test et.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-17 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-17.1:** Gerçek source geçişi olmayan bildirim create/forged actor/alıcı/type/server tarih ret.
- **AC-FL-17.2:** Mert Saner görevini üstlenince Saner görür, Ali ilgisizse görmez; aynı olay tek kayıt.
- **AC-FL-17.3:** Yalnız alıcı okur/okundu-gizli-geri göster yapar; içeriği değiştiremez/fiziksel silemez.
- **AC-FL-17.4:** Tercih hesapla kalıcı; kategori kapatmak olayı veya OS alarm tercihini silmez/açmaz.
- **AC-FL-17.5:** Eski ev bildirimi kaynak erişimi vermez, link ödeme onayı değildir; liste ayarlardan önce gelir.

## Çıktılar
- `lib/features/notifications/`
- `lib/app/notification_workspace.dart`
- `firebase/firestore.rules`
- `test/notification_test.dart`
- `test/notification_entry_test.dart`
- `test/notification_workspace_test.dart`
- `test/finance_notification_wire_test.dart`
- `tool/check_notification_rules.py`

## Kapsam dışı
Uzaktan push/Functions, serbest mesajlaşma, bildirimden otomatik işlem onayı, eski olay üretme.
