# EvOrtak — Görevler

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.0 · 18 Aralık 2026 · Mevcut koddan geriye dönük tamamlanmış modül sözleşmesi. UR-04/05; EV-02/04.

## Amaç ve veri sözleşmesi

Kişisel görev oluşturma, listeleme, tarih/tekrar düzenleme, tamamla/geri al ve silme. HomeTask alan sözlüğü 04 belgesindedir. Kayıt kimliği oluştururken UUID; başlık trim sonrası 1–500 Dart UTF-16 birimidir. UI alanı doğrulasa da TaskRules.validateTitle kuralı korunur. Güncel kişisel form ortak üye atamaz.

## İşlem akışları

| İşlem | Önkoşul ve giriş | Değişim | Hata / iptal |
|---|---|---|---|
| Liste aç | Oturum kaynağı hazır | load; tarihliler önce, tarihsizler sonra; tamamlananlar completedAt azalan | Okuma hatasında loaded=false, yazma kapalı, yeniden dene |
| Ekle | Yüklenmiş, busy=false; geçerli başlık/timing | Yeni id, personal=true, done=false; repository save sonrası görünür | Boş/uzun başlık reddedilir; iptal kaydetmez |
| Düzenle | id bulunur ve done=false | Aynı id; başlık/timing; ortak alanlar korunur | Kayıt kayıpsa veya tamamlandıysa açık hata; kayıt hatasında form kapanmaz |
| Ertele | Açık görevin timing alanını değiştir | Aynı id, yeni tekrar yok; sorumlu/sıra korunur | Geçersiz işlem önceki arşivi bozmaz |
| Tamamla | id bulunur | done=true, completedAt; tekrar varsa tek açık successor ve nextTaskId | Tek yerel dosyada bütün liste kaydı; yazma hatası görünümü eski halde tutar |
| Geri al | Sonraki kayıt yok veya açık | Sonraki açık kayıt kaldırılır; önceki yeniden açılır; düzenlenmiş tercihler korunur | Sonraki de tamamlandıysa reddedilir, eylem yerinde uyarı |
| Sil | UI silme onayı | Seçili id kaldırılır; ona işaret eden önceki nextTaskId/tekrar bağı temizlenir | Vazgeç değişiklik yapmaz; sonraki kayıt otomatik zincir silinmez |

## Tekrar algoritması ve örnekler

Günlükte planlanan tarihe takvim günü +1, haftalıkta +7 eklenir; tamamlanma zamanından ileri ilk tarih bulunana kadar adım artırılır. Planlanan saat korunur; geç tamamlanan her gün için yeni görev çoğaltılmaz. Yerel DateTime kendi yerel/UTC niteliğini korur; ay/yıl taşması takvim kurucusuyla hesaplanır.

Örnek: A sıralı işi B tamamlarsa assignedTo=A, completedBy=B olur; sonraki sırada B vardır. Üstlenme/erteleme sırayı değiştirmez. order benzersiz 2–50 aktif üye, index geçerli ve assignedTo=order[index] olmalı. Üye dışı aktör, tutarsız sıra veya kişisel dönüşüm reddedilir. Bu ortak kurallar saf Dart'ta var; kişisel TaskViewModel.toggle ortak actor sağlamaz, ortak UI/backend hazır sayılmaz.

Geri almada sonraki görevde açıkça kapatılmış tarih null olarak korunur. Sonraki tarih hâlâ otomatik üretilen tarihse önceki planlanan tarih geri gelir; kullanıcının değiştirdiği tarih korunur. Tamamlanmış görev doğrudan düzenlenmez, önce geri alınır.

## Katman, çıktı ve kabul

[TaskRules](../../lib/features/tasks/domain/task_rules.dart), [TaskViewModel](../../lib/features/tasks/application/task_view_model.dart), [TaskEditor](../../lib/features/tasks/presentation/task_editor.dart), [TaskPage](../../lib/features/tasks/presentation/task_page.dart). Kayıt işlemi RecordViewModel.change ile koordine edilir. AC-EV-02.1…10 ve AC-EV-04.1…6; gerçek test adları [eşleştirmede](../teslim-belgeleri/08-izlenebilirlik.md). DEV-001/003/004/005 tarihsel kanıtı ve kişisel manuel kabul vardır. DEV-018 güncel suite içinde mevcut testler yeniden geçti; yeni gerçek cihaz görevi oluşturulmadı. Ortak iki cihaz atomik tamamlama ve üyelik sunucu kabulü henüz Flutter'da yok.


[Veri modeli](../teslim-belgeleri/04-veri-modeli.md) · [Yetki](../teslim-belgeleri/06-yetkilendirme.md) · [Kabul matrisi](../teslim-belgeleri/12-pdd-denetimi.md) · [Belge kapsamı](../teslim-belgeleri/07-pdd-calisma-kurallari.md)

## EV-18 — ortak tek seferlik görev

SharedTaskWorkspace UID/home/verification sınırında ayrı TaskViewModel oluşturur. personal=false ortak görev yalnız yeni ev kaynağında doğar; kişisel dosya aktarılmaz. Tarihsiz/tarihli ekle/düzenle, onaylı silme, tamamla/geri al vardır. VM actor UID ve gerçek profil adı okuyucusu kullanır. “Ev üyesi N” sunum adı recordedName=null olur; sahte tarihsel ad üretilmez. Backend actor ve sunucu zamanını doğrular. Tamamlanan görev düzenlenmez, önce geri alınır; undo başlık/tarihi koruyup tamamlanma alanlarını temizler.

Ortak repeat/nextTask/assignment/claim/rotation alanları bu ilk şemada kabul edilmez. Kişisel TaskRules tekrar/geri alma kodu aynıdır. Ortak tekrar seçicisi henüz açılmaz; sonraki dilimde schema/backward-read geçişiyle ele alınır. Pending, cache, ret, Kapat ve erişim kaybında kişisel dönüş davranışı alışverişle aynı altyapıyı kullanır. [EV-18](../prompts/18-ortak-gorev-temeli.md), [DEV-020](../dogrulama/DEV-020.md), [manuel test](../dogrulama/ORTAK-GOREV-MANUEL-TESTLER.md).


## EV-19 — sorumlu / üstlenen / yapan

TaskVM güncel UID→görünen ad callback'inden seçilebilir üyeleri sunar; somut kaynak yalnız main composition'dadır. Kişisel task'ta atama/claim yasak. Shared form nullable sorumlu seçer; iptal seçimi korur. Domain TaskRules claim/release yalnız güncel actor ve kendi claim'ini yönetir; üstlenme completion veya sıra ilerletme değildir. Kartta Sorumlu/Üstlenen/Yapan ayrı gösterilir; yabancı claim'de release/takeover düğmesi yoktur. Başka güncel üye işi gerçekten yaptıysa tamamlayabilir; claim temizlenir, assignment korunur. Undo completion alanlarını temizler, assignment'ı korur. Form açıkken aynı görev ad/tarih/assignment/claim/done değişmişse eski form yazmaz.

Wire'da assignedTo/claimedBy optional nullable UID'dir. Eski EV-18 belgeleri null varsayımla okunur; bulk migration yoktur. Yeni assignee aktif üye olmalı. Değişmeyen eski üye referansları geçmiş/sunum olarak kalabilir ve eski üyeye erişim vermez; inaktif eski claim'i başka bir hesaba devralma bu dilimde yoktur. Güncel üye completion ile claim'i temizleyebilir, açık görevi yeni aktif sorumluya atayabilir. Backend aynı actor geçişlerini ve revision'ı doğrular. [EV-19](../prompts/19-gorev-atama-ustlenme.md), [DEV-021](../dogrulama/DEV-021.md), [manuel testler](../dogrulama/GOREV-ATAMA-MANUEL-TESTLER.md).

## DEV-022 — offline claim hata düzeltmesi
A'nın offline claim'i sırasında load'un busy nedeniyle sessiz dönmesi giderildi. Mevcut SDK kuyruğuna yeniden bağlantı ve görünür pending/timeout yolu eklendi; actor politikası değişmez. [EV-20](../prompts/20-offline-kuyruk-toparlanma.md), [sonuç](../dogrulama/DEV-022.md). Kullanıcı manuel 9'u tekrar denemelidir.

## DEV-023 — ortak tekrar güncellemesi
Günlük/haftalık ortak tekrar yerelde uygulandı. Tamamlama tek açık child doğurur; geri alma açık child düzenlemelerini korur ve child tamamlandıysa engellenir. Silme komşu bağları ayırır, zinciri kendiliğinden silmez. Yeni optional wire eski belgeleri okur; rotation ayrı bekler. Mevcut completion cihazının takvim hesabı korunur; ev çapında sabit IANA/DST politikası AK-06 halen açık. [Gerçek durum](../dogrulama/DEV-023.md).

## DEV-025 — dönüşümlü sıra
Tarihli daily/weekly ortak görev 2–50 farklı aktif kişilik order/index taşır. Sorumlu order[index], actual actor bağımsızdır; completion bir ilerletir, claim/erteleme ilerletmez. Undo eski planlanan sıraya döner; repeat kapalıysa rotation temizlenir. İnaktif üyeyi sessiz atlama yok; eski wire null okunur. [EV-23](../prompts/23-donusumlu-gorev-sirasi.md), [hedefli sonuç/yayın durumu](../dogrulama/DEV-025.md).

## DEV-026 — ayrılmış sorumlu/sıra üyesi
Açık ortak görevde inactive assignee veya order üyesi için erken uyarı ve mevcut editöre repair eylemi vardır. Üyelik ID kümesi esas, profile adı değil. Tek aktif üyeyle açıkça sırayı kapatma formdaki ayrılmış assignee'ı temizler; Kaydet/Vazgeç korunur. [EV-24](../prompts/24-ayrilan-uye-gorev-uyarisi.md), [hedefli sonuç](../dogrulama/DEV-026.md).

## DEV-029 — toplu düzeltme
Ayrılan üyelerin açık görevleri önizleme→Uygula ile tek pakette düzeltilir; mevcut sıra ve geçmiş koruma kuralları, stale/üyelik/scope kontrolü ve 100 kayıt sınırı [EV-27](../prompts/27-ayrilan-uye-toplu-gorev-duzenleme.md) içindedir. [Hedefli sonuç](../dogrulama/DEV-029.md); yeni manuel kabul bekler.

DEV-036: mevcut görev kuralları korunarak [ayrı görev ayrıntısı ve gerçek gerçekleşme geçmişi](gorev-ayrintisi-gecmis.md) eklendi. Yeni complete/undo bağlı olay kaydı atomik; silinen görevin saklanan geçmişi okunabilir. [Gerçek kanıt](../dogrulama/DEV-036.md).

DEV-051: Çakışan tekrar yazısındaki geçici parse hatası canlı listeyi kapatmaz; geçerli feed ile toparlanır. [Kaynak/test/kabul](../dogrulama/DEV-051.md).
