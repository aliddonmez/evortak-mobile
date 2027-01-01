# Görev ayrıntısı ve gerçekleşme geçmişi

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../prompts/Rules/general_rules.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

23 Aralık 2026 · DEV-036 / EV-34 v1.1 · UR-04/05/12, DR-02…08. HTML görev ayrıntısı/tamamlama akışı yardımcı referans; mevcut Swift görünümü ve görev kuralları korunur. [PDD](../prompts/Modules/Tasks/base.md#ev-34), [gerçek kanıt](../dogrulama/DEV-036.md), [tek manuel paket](../dogrulama/GOREV-AYRINTISI-GECMIS-MANUEL-TESTLER.md).

## Ekran ve veri kapsamı

Bugün'de her kartın **Ayrıntılar** eylemi ayrı route açar; mevcut hızlı tamamla/undo ve menü değişmez. Detay gerçek görev durumunu, sorumlu/üstlenen/yapan, tarih/tekrar/sıra ve kayıtlı olayları gösterir. Tamamla/undo, açık görevi düzenle, üstlen/bırak ve onaylı sil mevcut TaskViewModel kurallarıyla çalışır. Stale detayın toggle/delete işlemi güncel görevi kontrol etmeden uygulanmaz. Silmede Vazgeç yazmaz.

Ortak Evimiz listesinin altında **Görev geçmişi** girişi evdeki son 100 olayı listeler. Bir olayın Görev ayrıntısını aç eylemi o taskId'nin bütün kayıtlı olaylarını getirir. Silinen görev de bu yoldan açılır; artık görev listesinde olmadığı belirtilir, olaylar korunur. Global liste sınırı açıkça gösterilir; tek görev sorgusunda sessiz 100 olay kesme yoktur. Bu iki gezinme durumu aynı detay/geçmiş ekran türüdür, sayımda tek yeni ekran.

Kişisel görev için yalnız yerel kayıttaki gerçek mevcut metadata gösterilir; sunucu geçmişi varmış gibi davranılmaz. Ortak eski kayıtta completionId yoksa mevcut tamamlanma bilgisi gösterilir, ayrı geçmiş tutulmadığı açıkça yazılır. Modül öncesindeki bilinmeyen olaylar otomatik oluşturulmaz/yeniden tarih verilmez; toplu veri taşıma yapılmaz. Korunan bağımsız geçmiş bu modülle gerçekten kaydedilen olaylardır. Tarihsel başlık ve yapan adı snapshot'tır; diğer kişi alanları UID snapshot'ı olup arayüzde güncel ev adı veya Eski ev üyesi ile gösterilir, geçmiş ad uydurulmaz.

## Gerçek backend alanları — D08

Yol: `households/{home}/taskCompletions/{event}`. Event kimliği `taskId_revision`; revision evin tasks/_state sayacından alınır. UUID üreten mevcut görev kimliği düzeni korunur.

| Alan | Tür / kural |
|---|---|
| id / taskId | String; belge kimliği / kaynak gerçekleşmenin görev kimliği |
| title | String 1–500; tamamlamadan önceki başlık |
| assignedTo / claimedBy | UID?; o andaki planlanan ve üstlenen |
| completedBy / completedByName | UID / String? 1–40; gerçek yapan, o anda kaydedilmiş adı. Ad yoksa null |
| dueAt / repetition | Timestamp? / daily, weekly veya null; kaynak vade/tekrar |
| rotationMemberIds / rotationIndex | List<UID>? / int?; kaynak sıra ve o andaki konum, 2–50 tekil kişi |
| completedAt | Sunucu Timestamp; yerel pending snapshot'ta henüz null olabilir |
| undoneAt / undoneBy | Timestamp? / UID?; geri alınırsa karar zamanı ve gerçek aktör, pending zamanda tarih null olabilir |
| createdRevision / revision | Pozitif int; doğuş revision'ı ve varsa undo'nun sonraki revision'ı |

Create immutable snapshot'tır. Yalnız undoneAt/undoneBy/revision, bağlı gerçek undo ile bir kez değişir; serbest geçmiş düzenleme ve delete kapalıdır. Yeniden tamamlama farklı revision ile yeni event üretir; eski geri alma kaydı aynı kalır. Kaynak görevin fiziksel silinmesi event'e cascade delete uygulamaz. Read yalnız verified güncel ev üyesine; ayrılma/ev değişimi eski erişimi açmaz. İlerideki ev arşivi hakkı bu modülde uygulanmadı.

## Atomik ilişki ve eski şema

Ortak task'a optional shared-only `completionId` eklendi. Kişisel JSON aynı kalır. Yeni complete'te task pointer, event ve tasks/_state aynı WriteBatch'te yazılır. Undo pointer'ı temizler, aynı event'i işaretler, varsa açık successor'ı mevcut kuralla siler ve sırayı geri getirir. Sonraki tekrar tamamlanmışsa undo mevcut kuralla reddedilir. Planlanan kişi ile gerçek yapan farklı olabilir; sıra hâlâ planlanan kişiden ilerler.

State eski `{schemaVersion:1,revision}` veya optional `historyTaskId` içeren üç alanlı biçimde okunur. Marker yalnız complete/pointer'lı undo için ilgili task'ı belirtir; state belgesinin kendi kuralı history ile server actor/time/revision bağını doğrular. Her task kuralı hafif marker bağını zorunlu tutar; pahalı tarihçe denetimi her görev ifadesinde tekrarlanmaz. Bir batch en çok bir complete/undo taşır; mevcut toggle zaten tek görevlidir. Çok görevli açık onarım ve shopping değişmez.

Eski task'ta pointer bulunmaması okuma hatası değildir; eski completed kaydın undo'su sahte event üretmeden çalışır. Yeni istemci tamamlamaları history'siz kabul edilmez. Eski uygulama yeni geçmişi atlayamaz veya pointer'ı silemez; kullanıcılar yeni sürüme geçmelidir. Şema düşürülüp geçmiş temizlenerek geri dönüş yapılmaz. Bu yeni kayıtlar için güvenlik uyumluluğudur, her eski binary'nin yeni state'i okuyabildiği iddiası değildir.

## MVVM, sorgu, pending ve hata

HomeTask/TaskCompletion/TaskRules/SharedTaskRules domain; TaskViewModel görev eylemlerini, TaskDetailViewModel route'a ait history durumu ve subscription'ı yönetir. TaskHistoryRepository capability portudur; FirestoreTaskRepository uygular. Generic FirestoreRecordRepository'nin recordWrite/stateWrite/relatedWrites kancaları shopping için default no-op davranışı korur; task adaptörü gerçek event payload'ını aynı batch'e bağlar. Widget SDK yolu/para/üyelik kuralı çalıştırmaz.

Tek görev sorgusu taskId eşitliği, genel sorgu completedAt azalan/limit100; mevcut otomatik tek-alan indeksleri yeterli, composite index eklenmedi. Tarih modeli timestamp'leri doğrular, bozuk kayıt boş başarı sayılmaz. Cihaz cache'i ve pending history sunucu kabulünden ayrı etiketlenir. Mevcut görev offline kuyruğu/otomatik reconnect korunur; onay beklerken ikinci eylem kapalıdır. Sayfa kapanınca history subscription biter; eski refresh canlı yeni sonucu ezmez. Hesap/ev kaybında detay/history gizlenir, yanlış scope'a işlem gönderilmez.

Üretimde gerçek kayıt oluşturulması kullanıcının eylemine bağlıdır; testlerde yalnız demo seed kullanıldı. Ücretli servis, yeni zamanlayıcı, Storage veya fotoğraf yok. Sonraki modül kullanıcı manuel sonucundan önce başlamaz.

## DEV-037 kullanıcı bulgusu
Tamamlama gerçek isimli sıralı batch 1000 ifade sınırını aşabiliyordu; task update dispatch ile düzeltildi. Snapshot eski adı korur. Ayrı kaybolma bulgusu yeniden üretilemedi ve açık tutuldu; [kanıt/manuel tekrar](../dogrulama/DEV-037.md).
