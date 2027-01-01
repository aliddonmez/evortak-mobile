# Bildirim merkezi ve hesap tercihleri — DEV-038 / EV-36 v1.0

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../prompts/Rules/general_rules.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Koddan önce 23 Aralık 2026. UR-10/K-10-01…03, DR-02/03/04/07/08; AGENTS, KALAN-PLAN Faz 2, öğretmen PDD yöntemi, HTML Bildirimler/ilgili alıcı akışı referans. Kullanıcı yeni modülü açıkça istedi; DEV-037 kaybolma bulgusu ayrı açık kalır, çözüldü sayılmaz. Mevcut 8/12; hedef yalnız çalışan/testli olursa 10/13. Sonraki modül yok.

## Veri ve olay sözleşmesi
D09 `users/{uid}/notificationPreferences/current`: uid:String, schemaVersion:1, revision:pozitif int, inAppEnabled/taskChanges/payments/invitations:bool, updatedAt:server timestamp. İlk eksik belge varsayılan tümü true, otomatik yazılmaz; bozuk belge hata. Sahibi verified UID okur, transaction ile revision+1 değiştirir. Hesaplar arası tercih paylaşılmaz. Tercihler merkezde kategori görünürlüğüdür; olay kayıtları korunur, kapalı kategori yeniden açılırsa saklanan olaylar görünür. Bu açıkça UI'da belirtilir; tercih uzak OS/alarm anahtarına bağlanmaz.

D10 `users/{recipient}/notifications/{id}`: id, recipientUID, homeID, type, sourceID, sourceRevision, actorUID, createdAt, readAt, hiddenAt. Üç tarih nullable değil: createdAt request.time; diğerleri ilk null. Metin/kaynak başlığı kullanıcıdan alınmaz; type üzerinden güvenli olay metni UI'da türetilir. Görev/ödeme başlığını eski ev kartında göstermemek için saklanmaz. Kimlik `type:homeID.length:homeID:sourceID:sourceRevision`; alıcı yolu kimliğin parçasıdır. Kaynak kimlikleri mevcut UUID/davet ID'dir, toplam belge ID byte sınırı doğrulanır. Aynı revision/type/alıcı yalnız bir create, update immutable. Aynı notification ID ile metadata değişiminden başka update yok; physical delete yok, gizle/geri göster var. Liste createdAt desc, sayfalama cursor/50; gösterilmeyen geçmiş yok edilmiş sayılmaz.

| Olay | Atomik kaynak ve alıcı |
|---|---|
| taskClaimed | Açık task claimedBy null→actor; assignedTo başka aktif üye ise yalnız o sorumlu |
| taskAssigned | Yeni açık task veya değişen assignedTo, actor dışındaki yeni sorumlu |
| taskCompleted | open→done + gerçek actor/history; eski assignedTo actor dışındaysa o sorumlu |
| payment | Mevcut gider history son ödeme işlemi/revision actor ve paymentId; report/withdraw→creditor, approve/reject→debtor, reversal işlemleri→actor dışındaki taraf. Alt tür aynı kaynak revision/history kind ile gösterilir. Bildirim bakiye/onay değildir |
| invitationAccepted | invitation active→accepted, usedBy actor ve request.time, üyelik aynı batch; yalnız invite.createdBy (güncel yönetici), sourceRevision=1. Kaynak davet token'ı yalnız ilgili yöneticiye ait özel belge içindedir, UI/log/teslim örneklerine konmaz; route yalnız Evim |

Görev eyleminde en çok 2 farklı ilgili alıcı/olay, finans/join en çok 1 bildirim; broadcast/fan-out yok. Sorumlu/karşı taraf aktif değilse olay yönlendirilmez. Üretim yeni uygulamanın aynı batch/transaction'ında; rules get/getAfter ile gerçek geçişi doğrular, serbest mesaj/actor/alıcı veya sonradan geçmiş üretilemez. Eski client bildirim eklemeyebilir; geçmişe dönük backfill veya push garantisi verilmez. Yeni kaynak işleminde gönderi atomik olduğundan notification reddi işlem başarı sayılmaz. Deterministik kimlik transaction retry/aynı batch tekrarında çoğalmaz; yeni claim/re-complete yeni revision ile yeni olaydır.

## Yetki ve yaşam döngüsü
Yalnız alıcı kendi inbox'unu okuyabilir ve readAt (ilk server zamanı) / hiddenAt (server zamanı veya restore null) güncelleyebilir; içerik, actor, zaman/kaynak değiştirilemez. Oluşturucu sender kendi kaydını okuyamaz. Kaynak geçişi bağımsız mevcut görev/finans/üyelik kurallarıyla yetkilendirilir; notification bunları bypass etmez. 10/20 belge erişim ve 1000 ifade bütçesi, max finans katılımcısı senaryosu doğrudan test edilir. Resmî sınır: https://firebase.google.com/docs/firestore/quotas ; atomik doğrulama: https://firebase.google.com/docs/firestore/manage-data/transactions .

Inbox UID kapsamlı, tercih hesabı evsizken de kullanılabilir; eski ev olayı listede yalnız genel erişim yok etiketiyle, kaynak açılmaz. Kaynağa gitmede güncel UID/verified/home/member + server üyelik okuması doğrulanır; route boyunca workspace scope korunur. Üyelik kaybında açık eski kaynak gizlenir. Silinmiş görev kendi yetkili history'sine; silinmiş/iptal finans güncel detay durumuna yönlenir. Bildirim tıklamak ödeme veya başka işleme onay vermez.

## Ekran, hata ve kalıcılık
Hesabım → Bildirimler (ayrı E13 route), okunmamış rozeti, okundu/gizle/gizlenenleri göster/geri göster, İlgili kaydı aç. Hesap tercihleri aynı route ayar bölümü; E07 cihaz alarmı ayrı, ek ekran sayımı yok. Mevcut zil korunur, alt sekme eklenmez. Loading/error/empty, sayfalama/yenile, cache/pending mesajı, 320/2x ve scope kaybı. Gizlenen kayıtlar sayfalama ve açık filtre ile ulaşılır. Gizleme onaylı; iptal yazmaz. Aynı hesapta saklanan read/hidden/tercih oturum sonrası okunur. Offline metadata queued diye gösterilir, sunucu onayı yerine geçmez; eski scope sonucu yazılmaz.

## Katman ve test kapısı
Saf notification plan/domain, repository portu ve Firestore adaptörü; NotificationViewModel; UID workspace ve view yalnız sunum. Alarm repository/plan/OS izni kodu değiştirilmez. Hedefli domain/VM/widget/gerçek adapter batch + rules izin/ret/duplicate/yarış/hesap/üyelik, ilgili task backend regresyonu ve etkilenen finans/join paketleri. Normal imzalı iOS/Keychain/kaldırmadan güncelleme ve yerel kişisel JSON hash; yalnız Flutter rules yayını. Ücretli servis yok. Tek Ali/Saner/Mert manuel paket ve sonucu bekleme.

v1.1: Toplu görev onarımındaki aynı tür/alıcı atama olayları tek kayda indirgenir; ilk gerçekten değişen göreve bağlanır. Bu olay görev sayısı iddia etmez; asıl görev batch'i kısaltılmaz. Normal claim/complete ayrı türlerdir. Bu sınır koddan önce EV-36 v1.1'de tanımlandı.

DEV-039: kullanıcı modül testlerini geçti bildirdi. Yeni ortak NotificationEntry, Hesabım'da belirgin renkli giriş ve Bugün'de unread rozetli zil sunar; aynı protected merkez ve ayrı yerel alarm linki korunur. Inbox yoksa eski zil alarmı açar. Backend/hesap tercihleri/OS kuralı değişmedi; [UI kanıtı](../dogrulama/DEV-039.md).
