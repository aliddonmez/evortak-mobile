# EvOrtak — Flutter veri modeli ve kalıcılık sözleşmesi

**Güncel ek — DEV-041:** [Finans V2](../modules/finans-v2.md), [gerçek kanıt](../dogrulama/DEV-041.md). Gerçek 14 yapı/14 ekran; 12 UR/56 K/8 DR. Tarihli eski kayıtlar kendi aşamasına aittir.

Sürüm: 0.4 · 20 Aralık 2026 · Flutter'a aktarılmış mevcut veri yapılarının tam sözleşmesi. İlk modeller, JSON kalıcılığı ve sonradan eklenen hesap izdüşümü birlikte açıklanır. Flutter alanları önce, planlanan online tasarım ve Swift kaynak eki sonra gelir.

## Mevcut çalışan veri

| Yapı | Alanlar | İlişki / yaşam döngüsü |
|---|---|---|
| HomeTask | id, title, personal, timing(dueDate, repetition: daily/weekly veya null), done, completedAt, nextTaskId, assignedTo, claimedBy, completedBy, completedByName, rotationMemberIds, rotationIndex | id kimliktir; nextTaskId sonraki gerçekleşmeye bağlantıdır. Sorumlu/üstlenen/yapan ayrıdır. Ortak alanların modelde olması ortak UI/backend'in çalıştığını göstermez. |
| ShoppingItem | id, name, quantity, purchased | Miktar metindir; alındı/geri alma/yine lazım kimlik ve miktarı korur. |
| Account | id, email, verified | Firebase Auth kullanıcısının uygulama izdüşümüdür; Firestore profil koleksiyonu değildir. Parola/token bu modelde tutulmaz. |
| Cihaz e-posta geçmişi | En çok 5 tekil e-posta | Yerel kolaylık; kaldırmak hesabı silmez. Parola veya oturum sırrı saklamaz. |

Kaynaklar: [HomeTask](../../lib/features/tasks/domain/home_task.dart), [ShoppingItem](../../lib/features/shopping/domain/shopping_item.dart), [Account](../../lib/features/account/domain/account.dart), [yerel kaynak seçimi](../../lib/app/personal_workspace.dart), [JSON repository](../../lib/core/data/json_file_repository.dart). Tarihler JSON'da ISO-8601 metin, repetition enum adı olarak serileştirilir. DueDate yoksa TaskTiming yoktur. Yeni zaman dilimi/tekrar davranışı AK-06 çözülmeden varsayılmaz.

`tasks-v1.json` ve `shopping-v1.json` sürüm 1 zarfla saklanır. Misafir `guest/`, hesap `accounts/<base64url UID>/` altında ayrı dizindedir; bu kodlama şifreleme değildir. Ana dosya yokken mevcut yedekten okuma ve geçici dosyayla yazma vardır. Ana dosya mevcut fakat bozuksa yedeğe sessiz geçilmez; hata verilir. Bozuk/okunamayan dosya boş listeye çevrilip üzerine yazılmaz; desteklenmeyen şema açık hata verir. Yeni şemada göç, yedek, geri alma ve eski kayıttan okuma planı zorunludur. Mevcut dosyalar kendiliğinden hesaba/eve taşınmaz.

**Online durum (20 Aralık):** Auth bağlı; aşağıdaki dört ev/üyelik/ad/davet belge yolu için Firestore adaptörleri ve rules hazır. DEV-015 ile canlı default Standard veritabanı Frankfurt ücretsiz kota ile kuruldu ve kurallar yayımlandı; ilk kurulum adımı kullanıcı adına hesap/ev belgesi yaratmadı. Kullanıcı sonrasında ev/ad işlemlerini denedi; bu denetim özel ev belgelerini saymadı. Dört şema yolu 15 anlamlı yapı şartını veya tam canlı kabulü karşılamaz. İki yerel liste/Auth alanı/VM, 15 online yapı şartını karşılamaz.


## Flutter tam alan sözlüğü

18 Aralık 2026. Bu bölüm mevcut Flutter JSON'unu tam tarif eder; aşağıdaki online aday listesi plan niteliğini korur.

| Alan | Tür / null | Kural ve serileştirme |
|---|---|---|
| HomeTask.id | String / zorunlu | UUID üretilir; değişmez kayıt kimliği |
| title | String / zorunlu | trim sonrası 1–500 UTF-16 birimi |
| personal | bool / zorunlu | Varsayılan true; yalnız model alanıdır, backend yetkisi değildir |
| timing | TaskTiming? | JSON'da iç nesne değil dueDate/repetition alanlarına açılır |
| dueDate | ISO-8601 String? | Null ise timing yok; DateTime.parse ile okunur |
| repetition | String? | daily/weekly; enum adı; bilinmeyen değer parse hatası |
| done | bool / zorunlu | Varsayılan false; read sırasında tür zorunlu |
| completedAt | ISO-8601 String? | Tamamlama zamanı; geri almada kaldırılır |
| nextTaskId | String? | Sonraki açık gerçekleşmenin kimliği; aynı arşivde bağlantı |
| assignedTo | String? | Planlanan sorumlu UID; ortak domain kuralında aktif üye |
| claimedBy | String? | Üstlenen UID; yalnız kendisi bırakır; tamamlamada temizlenir |
| completedBy | String? | Gerçek yapan UID; kişiselde null |
| completedByName | String? | Tamamlamadaki adın tarihsel kopyası; eski geçmiş için uydurulmaz |
| rotationMemberIds | List<String>? | Değişmez liste; 2–50 benzersiz aktif üye; personal görevde kullanılamaz |
| rotationIndex | int? | order sınırı içinde; assignedTo=order[index] |
| ShoppingItem.id | String / zorunlu | UUID, durum değişiminde korunur |
| name | String / zorunlu | trim sonrası 1–500 UTF-16 birimi |
| quantity | String / zorunlu | trim sonrası 1–200; sayısal toplama yok |
| purchased | bool / zorunlu | Varsayılan false; alındı/geri alma/yine lazım aynı kaydı değiştirir |
| Account.id | String / zorunlu | Firebase Auth UID; yerel kaynak seçer |
| email | String / zorunlu | Auth e-postası; ortak ev profiline kopyalanmaz |
| verified | bool / zorunlu | Auth kaynağı; gerçek refresh sonucu; yönetici rolü değildir |

fromJson alanları beklenen türlere cast eder; model dönüşüm hatası repository yüklemesini durdurur. Validasyon yalnız JSON decode tarafından tam yapılmış sayılmaz: iş kuralları TaskRules/AccountRules/ViewModel sınırındadır. Kayıt kimliğini başka kayda/hesaba dönüştürmek desteklenen işlem değildir.

### İlişkiler ve tutarlılık

TaskTiming, HomeTask'ın değer nesnesidir; tablo/koleksiyon sayılmaz. HomeTask.nextTaskId kendi listesine bağlantıdır. Account→yerel klasör sahiplik bağıdır; JSON görevine ayrıca userId eklenmedi. Sahiplik yol seçimiyle belirlenir; doğrudan cihaz dosyası erişimini engelleyen bir şifreleme değildir. ShoppingItem bağımsız listede yaşar; henüz shoppingListId veya claimedBy alanı yoktur. Tamamlama ve successor tek arşivde birlikte kaydedilir; çok cihaz atomikliği yoktur.


## Repository/API ve örnek kayıt

Yerel port: `Future<List<T>> load()` ve `Future<void> save(List<T>)`. API HTTP değil uygulama içi Dart repository sözleşmesidir. Save bütün listeyi tek yerel arşivde saklar. Auth SDK API'si [hesap modülünde](../modules/hesap.md) ayrıdır.

```json
{"version":1,"records":[{"id":"ornek-gorev","title":"Mutfak","personal":true,"dueDate":null,"repetition":null,"done":false,"completedAt":null,"nextTaskId":null,"assignedTo":null,"claimedBy":null,"completedBy":null,"completedByName":null,"rotationMemberIds":null,"rotationIndex":null}]}
```

Bu örnek yalnız şemayı anlatır; gerçek kullanıcı dosyası veya kaynak UUID üretiminin örneği değildir. Görev id üretimi gerçek kodda UUID'dir; decoder String türünü kabul eder. Validation UI/VM/domain sınırındadır; decode tek başına bütün iş kurallarını kanıtlamaz.

## Planlanan anlamlı yapı adayları

Aşağıdaki 18 aday aktarım planından alınmıştır. Bunlar açılmış koleksiyonlar veya kesinleşmiş alan şemaları değildir. Her biri için koddan önce alan/tür/null, sahiplik, sorgu/index, create/read/update/delete, silme/göç, transaction ve test sözleşmesi hazırlanmalıdır. Yeni gereksinim olmadan sayı için bölme yapılmaz.

| Aday | İş gerekçesi / ilişki | Kritik tutarlılık ve sorgu |
|---|---|---|
| Profil | UID'ye bağlı uygulama bilgisi | Kullanıcı sahipliği; Auth ile silme/eşleme kararı |
| Ev | Ortak alanın kökü | Ev ve kurucu üyeliği birlikte oluşur |
| Üyelik | UID–ev–rol/aktiflik | Kullanıcının evleri ve evin aktif üyeleri; kendine rol yükseltemez |
| Davet | Süreli katılma teklifi | Ev bağlantısı; görüntüleme tüketmez, tek kabul atomiktir |
| Görev tanımı | Tekrarlanan işin kalıcı tanımı | Kişisel/ev sahibi ve durum; gerçekleşmeden ayrımı kesinleştirilecek |
| Görev gerçekleşmesi | Belirli tamamlanma ve yapan | Görev bağlantısı; ilk sunucu kabulü, tek sonraki kayıt |
| Dönüşüm planı | Sıralı üye planı | Görev ve üyelik ilişkisi; sıra yalnız uygun geçişte ilerler |
| Alışveriş listesi | Kişisel/ev listesi | Sahip/ev bazlı sorgu ve bağımsız yaşam döngüsü |
| Alışveriş kalemi | Ürün, miktar, durum/üstlenen | Liste bağlantısı; miktar ve kimlik korunur |
| Gider | Tutar, ödeyen, dönem ve durum | Ev ve oluşturan; bekleyen ödeme varken düzenleme sınırı |
| Gider payı | Üye başına borç payı | Gider–üye; kuruş toplamı tam tutara eşit |
| Aylık fatura şablonu | Yeni dönem hazırlama tercihi | Eski tutardan kendiliğinden borç üretmez |
| Ödeme bildirimi | Borçlu–alacaklı–tutar–durum | Bekleme bakiyeyi azaltmaz, onay tek kez etkiler |
| Ödeme düzeltme talebi | Onaylı kayıt için karşı taraf kararı | Bildirime bağlantı; isteyen kendi talebini onaylayamaz |
| Ek metadatası | Fotoğraf/fiş sahibi ve depolama referansı | Görev/gider bağlantısı; yükleme/silme/kota tutarlılığı |
| Bildirim | İlgili alıcı ve olay | Alıcı sorgusu; ilgisiz kişiye görünmez |
| Bildirim tercihi | Kullanıcı seçimi | UID sahibi; yeniden oturumda korunur |
| Yönetici devir talebi | Kabul bekleyen rol geçişi | Ev ve iki üye; kabulde roller birlikte değişir |

## Tasarım kapısı

UR-02…12 ve AK-03…12 çözülmeden kesin fiziksel şema seçilmez. Davet süresi/tek aktif ev/üyelik çıkarma-kapatma ve finans olmayan sıradan ayrılma kesinleşti. Para/kuruş dağıtımı, borçla ayrılma, devir/salt-okunur arşiv, ortak offline kuyruk ve ek kotası açıktır. Her aday gerçek CRUD/ilişki/yetki gerekçesiyle doğrulanınca DR-02 envanterine alınacak. Taslak bir tabloyu oluşturulmuş sayma.

İlgili kümeler: [EV-02](../prompts/02-gorev-domain.md), [EV-03](../prompts/03-yerel-veri.md), [EV-08](../prompts/08-hesap.md), [EV-09](../prompts/09-ev-backend.md). [Yetki sözleşmesi](06-yetkilendirme.md).


## Swift referansının gerçek fiziksel veri sözleşmesi

Aşağıdaki yollar Flutter'da oluşturulmuş koleksiyonlar değildir. Kaynak: Swift Models/Data ve Firebase/firestore.rules. `users` yolunun varlığı ayrı bir uygulama profil belgesi bulunduğunu kanıtlamaz.

| Yol / yapı | Alanlar / ilişki | Yazma bütünlüğü |
|---|---|---|
| users/<uid>/membership/current | householdID; davetle katılmada inviteID | Tek aktif ev; create ev veya kabul transaction'ıyla eşleşir |
| households/<home> | name(2–60), ownerID, memberIDs, createdAt | Kurucu=self, ilk üyeler=[self]; kabulde yalnız alıcı eklenir |
| households/<home>/members/<uid> | displayName(1–40) | Güncel üye yalnız kendi adını create/update eder; e-posta yok |
| invitations/<token> | householdID, householdName, createdBy, createdAt, expiresAt, status; kabulde usedBy/usedAt | 64 küçük hex kimlik; active→accepted/revoked; en fazla 7 gün |
| users/<uid>/tasks | Swift HomeTask | Yalnız sahibi; eski private false kayıtları bile eve taşınmaz |
| users/<uid>/shopping | Swift ShoppingItem | Yalnız sahibi; bulut kişisel koleksiyonu |
| households/<home>/tasks/<id> | HomeTask + _revision | Üyelik, alan/aktör/sıra ve aynı pakette yeni state revision |
| households/<home>/shopping/<id> | id,name,quantity,personal=false,purchased,_revision | Üyelik/şema + yeni state revision; tasks'ten bağımsız |
| Ortak koleksiyon _state | schemaVersion=1, revision | Create revision=0; update yalnız +1; sıradan kayıt gibi silinemez |

Swift HomeTask'ta Flutter modelinden ayrıca detail (eski uyumluluk alanı) ve reminderEnabled bulunur. Swift UUID/Date/nextTaskID/rotationMemberIDs ile Flutter String/ISO/nextTaskId/rotationMemberIds bire bir bayt uyumu değildir. Swift ShoppingItem ayrıca personal taşır; Flutter alışverişi kaynak bazlı kişisel tutar. Bu nedenle Swift arşivini Flutter klasörüne kopyalamak veri göçü değildir. Kaynak alan adı/tür/id dönüşümü, eski dosya örnekleri ve rollback testi tasarlanmadan içe aktarılmaz.

### Veri göçü ve sorgu sözleşmesi

Mevcut Flutter'da otomatik Swift→Flutter veya guest→hesap/ev göçü yoktur. Gelecekte göç kararı verilirse sürüm tanıma, kayıp alan politikası, kimlik dönüşümü, tekrar bağlantıları, çift içe aktarma engeli, hata halinde eski dosyayı koruma ve geri alma kanıtı gereklidir. Mevcut kayıtları silerek göç yapılmaz.

Swift üyelik current belgesinden ev seçer; aktif üyeler ev memberIDs + members adlarıyla birleştirilir. Davet listesi createdBy=currentUser koşuluyla sorgulanır. Ortak koleksiyon snapshot akışı _state revizyonunu ve kayıtları birlikte takip eder. Bu sorguların index ve izin koşulları Flutter backend'e aktarımda ayrı doğrulanır; bugünkü Flutter dosya filtreleri sunucu sorgusu değildir.

## Doğrulama ve değişiklik

AC-EV-02.10 ile AC-EV-03.1…7 alan/persistans sınırları [tekil eşleştirmede](PDD-ESLESTIRME.md). Mevcut LR01 testi tüm optional alanları round-trip yapmaz; kimlik/trim başlık/repetition assertion'ları vardır. Tam alan göç/round-trip kontrolü ayrıca açıkça belirtilir. DEV-013'te şema değişikliği yapılmadı ve dosyalar taşınmadı; mevcut Flutter belgesi düzenlendi.

## Uygulanmış Flutter ev/davet şeması — EV-15

Bu yollar Swift kaynak tablosundan ayrı, yeni Flutter ortamı içindir. Tam kural ve API [modülde](../modules/ev-davet.md); asıl alan izinleri [firestore.rules](../../firebase/firestore.rules) içindedir.

| Yol / model | Alan/tür/null | İlişki ve değişim |
|---|---|---|
| households/<home> / Household | name String 2–60 UTF-16, ownerID String, memberIDs List<String>, createdAt Timestamp; tümü zorunlu | Auto-ID; owner ilk üye; yalnız doğrulanmış kurucu üyeliğiyle birlikte create. Üye kabulünde yalnız memberIDs büyür; bu dilimde rename/delete/leave yok |
| users/<uid>/membership/current | householdID String zorunlu; inviteID String? yalnız davetle katılımda | Tek aktif ev; kurucuda inviteID yok. home/accepted invite ile atomik create; replace/delete yok |
| households/<home>/members/<uid> / HouseholdMember | displayName String 1–40 UTF-16 zorunlu | Kendi adını create/update; üyeler read. E-posta alanı yok; profil oluşmamışsa “Ev üyesi N” türetilir |
| invitations/<token> / HouseholdInvitation | householdID, householdName, createdBy String; createdAt/expiresAt Timestamp; status active/revoked/accepted | 64 küçük hex token. Başlangıçta usedBy/usedAt yok; kabulde ikisi zorunlu String/Timestamp. En fazla 7 gün; tek kullanım; revoke yalnız active→revoked |

Dart Household createdAt'ı sunmaz; snapshot doğrulaması server alanını kontrol eder. Invitation expiresAt Dart DateTime'a çevrilir; yaratma/kabul serverTimestamp kullanır. Sahiplik current membership ve home.memberIDs birlikte kontrol edilir. Online davet listesi createdBy+householdID filtreli, expiresAt istemcide sıralıdır. JSON v1 modelleri ve mevcut dosya yolu/göç politikası değişmedi. Bu dört anlamlı yol ürünün 15 online yapı hedefinin tamamı değildir.

## EV-16 şema ve veri koruma eki

Households mevcut dört alanı korur; owner kapatınca isteğe bağlı deletedAt: Timestamp eklenir ve değişmez. Böyle ev aktif üyelik yetkisi vermez. Owner current aynı commit'te silinir; kalan UID current'leri server kapatma işareti okununca yalnız kendileri tarafından temizlenir. Ev kapatma fiziksel alt koleksiyon purge'ü değildir. Üye çıkarma ev.memberIDs + target current + target adını atomik değiştirir/siler. Bitmiş tek davet creator/owner tarafından silinebilir; kabul edilmiş current üyeliği bundan etkilenmez. Kişisel JSON/hesap şeması ve içerikleri değişmez. [Ayrıntılı modül](../modules/ev-davet.md).

## DEV-017 — mevcut şemada gönüllü ayrılma

Yeni alan/şema eklenmez. Aktif sıradan üyenin UID'si memberIDs'den çıkarılır; yalnız kendi current ve members/<uid> profili aynı transaction'da silinir. OwnerID, evin diğer üyeleri, davet geçmişi, kişisel JSON ve Auth hesabı değişmez. Yönetici gönüllü ayrılma yapamaz. Eski kapatma/çıkarma akışları korunur; kişisel veri göçü/silmesi yoktur.

## DEV-019 — uygulanan ortak alışveriş şeması

21 Aralık: önceki dört online şema yoluna `households/{home}/shopping/{id}` eklendi. Ürün alanları `id:String` (belgeyle aynı; `_state` rezerve), `name:String(1–500)`, `quantity:String(1–200)`, `purchased:bool`, `_revision:int>=1`. Baş/son boşluk yasak; bilinmeyen/eksik alan ret. `_state` aynı koleksiyondadır: `schemaVersion:1,revision:int>=1`; ayrı iş varlığı veya 15 yapı sayısını dolduran bir koleksiyon değildir. Yeni koleksiyon boşken revizyon 0'dır. Tüm pakette state tam +1, item revision yeni state, delete aynı state geçişi şartıyla atomiktir. Ürün ID/durum/miktar geri almada korunur.

Böylece 5 anlamlı online belge yolu vardır; 15 yapı şartı tamamlanmadı. Görev/finans/ek/bildirim adayları halen plandır. Kişisel JSON dosyalarına veya Swift belgelerine göç yapılmaz. Metadata/cache/ret davranışı [alışveriş modülündedir](../modules/alisveris.md).


## DEV-020 — ortak görev ilk şema

Altıncı anlamlı online yol: `households/{home}/tasks/{id}`. Alanlar: `id:String`, `title:String(1–500 trim)`, `dueAt:Timestamp?`, `done:bool`, `completedAt:Timestamp?`, `completedBy:UID?`, `completedByName:String?(1–40 gerçek profil adı)`, `_revision:int`. Personal=false örtük kaynak kuralıdır; JSON kişisel modeli değişmez. Ortak state aynı koleksiyonda `_state {schemaVersion:1,revision}`; yeni koleksiyon boşken 0, her yazı tam +1. State bağımsız iş varlığı olarak sayılmaz.

Create açık görev/actor alanları null. Complete başlık/tarihi koruyup server timestamp/request UID yazar; pending timestamp henüz bilinmiyorsa sahte geçmiş zamanı oluşturulmaz. Undo done=false ve tüm completion alanları null; tarih/başlık korunur. Completed geçmişi yerinde yeniden yazılamaz. Repeat/atama/claim/rotation/nextTask bu sürümde yoktur. İleride şema genişlemesi eski kayıt okumasını korumalıdır. 6 yol, 15 veri yapısı şartını tamamlamaz.


## DEV-021 optional görev aktörleri

Mevcut tasks şemasına `assignedTo:String?` ve `claimedBy:String?` eklendi. Eski yedi iş alanı + _revision zorunlu, yalnız iki yeni alan optional; bilinmeyen alan ret. Eski kayıtta yoksa null; yeni encode açık null veya UID yazar. schemaVersion=1 için geriye uyumlu optional genişleme; bulk yeniden yazma yoktur. State/revision ve shopping alanları aynı kalır. Yeni atama aktif üyeye, claim yalnız auth.uid. Complete claim=null ve assignment aynı; undo completion alanları null ve assignment aynı. Kişisel JSON alanları zaten optional'dı, dosya şeması değişmedi. Yeni iş koleksiyonu yok; online yol sayısı 6'dır.

## DEV-023 — ortak tekrar güncellemesi
Ortak task wire'a optional nullable repetition (`daily`/`weekly`), nextTaskId ve previousTaskId eklendi. Eski belgelerde alan yoksa null; bilinmeyen alan/bozuk tarih/bağlantı ret. Açık görev nextTaskId taşımaz; tamamlanan tekrar parent child'a işaret eder, child previousTaskId ile geri bağlanır. Child her zaman aynı pakette doğar; undo/delete bağ temizliği de aynı revision'dadır. Kişisel JSON'da previousTaskId yazılmaz; bulk migration yoktur. Bunlar yeni koleksiyon sayılmaz. [Gerçek durum](../dogrulama/DEV-023.md).

## DEV-025 — dönüşümlü görev
Ortak task wire rotationMemberIds/rotationIndex optional nullable alanları eklendi; eski alanı olmayan belgeler null okunur. Rotation yalnız tarihli repeat ile ve assignedTo=order[index] şeklinde yapısal geçerlidir. Tarihsel eski üye referansı okunabilir; yeni/ilerleyen sıra aktif üyeler gerektirir. Yeni koleksiyon yoktur. [Gerçek sonuç](../dogrulama/DEV-025.md).

## DEV-027 — hesap ad soyad
Account.displayName optional nullable Firebase Auth profil adıdır; eski hesap adı yoksa Eklenmedi görünür. Yeni Firestore koleksiyonu/şema göçü/kişisel JSON değişikliği değildir. Ev member displayName 1–40 alanı ve tarihi actor adları ayrı kalır. [Gerçek sonuç](../dogrulama/DEV-027.md).

## DEV-028 — alışveriş üstlenme
Shared shopping wire optional nullable claimedBy UID alanı ekler; eski shared belgeler null okunur, kişisel JSON dört alanlı kalır. Purchase/reopen claim temizler; ayrı collection/actor geçmişi eklenmedi. [Gerçek sonuç](../dogrulama/DEV-028.md).


## DEV-030 — Cihaz tercihi
Görev JSON/Firestore alanları değişmedi. UserDefaults evortak.reminders.<guest veya account:UID> boolean tercihi yalnız bu cihaz ve hesaba aittir; native bekleyen alarm türetilmiş plandır, yeni online veri yapısı sayılmaz. [Kapsam/koruma](yardimci-referanslar/hatirlatma-referansi.md).


## DEV-031 — Para ve pay önizlemesi
TryMoney int kuruş (0…2^53−1), ExpenseShare UID/tutar, immutable ExpenseSplit toplam/sıralı paylar; yalnız bellekte hesaplama. Yeni Firestore yolu veya JSON yok; bunlar 15 online yapı sayımını artırmaz. [Alan/yaşam döngüsü](../modules/masraf-paylastirma.md).

## DEV-033 — Güncel kalıcı finans şeması
Yedinci anlamlı online yol `households/<ev>/expenses/<id>` uygulandı: tam alan/tür, gömülü ödeme ve tarihçe, ilişki/CRUD/iptal, guard/proof metadata, sorgu/index, göç/geri dönüş ve atomiklik sözleşmesi [Masraflar](../modules/masraflar.md) içindedir. `finance/state` ve `financeChecks` bağımsız iş varlığı sayılmaz; ödeme sözlüğü ayrı açılmış koleksiyon sayılmaz. Kişisel JSON'lar taşınmadı. Firestore yeni gider başına en çok 12 katılımcıyı ve old/new bütün kilitlerin atomik değişimini doğrudan doğrular. Fiş dosyası/Storage yok; ücretsiz plan kullanıcı kararı korunur. 7 yol final 15 anlamlı yapı şartını karşılamaz.

## DEV-034 — Güncel 15 yapı tasarım hedefi
Mevcut uygulanmış 7 yol aynı kaldı. Önceki 18 aday geniş fikir envanteri yerine, kalan geliştirmede [KALAN-PLAN D01…D15](KALAN-PLAN.md) esas alınır: sekiz yeni hedef gerçekleşme geçmişi, hesap bildirim tercihi, alıcı bildirimi, yönetici devir talebi, ev arşivi, bağımsız ödeme bildirimi, karşılıklı ödeme düzeltme talebi ve aylık fatura şablonudur. Her hedefin yolu, ana alanı, iş gerekçesi, işlem/yetkisi, sorgu ve test kapısı plandadır; kesin tür/null/sınır/indeks ve geçiş modülün kodundan önce kendi sözleşmesinde tamamlanır.

Gömülü ödeme ve aylık alanlar bugün bağımsız yeni koleksiyon sayılmaz. V1 veri/gider/pay/guard korunarak canonical kaynağa güvenli geçiş ve gerçek sorgu/yaşam döngüsü çalışmadan D13…D15 envantere eklenmez. Teknik mirror/guard/proof sayılmaz. Bu belge değişimi backend şeması veya gerçek sayı değişikliği değildir.

## DEV-036 — D08 gerçek gerçekleşme geçmişi
Sekizinci anlamlı online şema `households/{home}/taskCompletions/{event}` uygulandı. Tam 16 alan/tür/null/ilişki/yetki/CRUD, query/index ve eski şema sözleşmesi [görev ayrıntısı modülündedir](../modules/gorev-ayrintisi-gecmis.md). Task optional completionId, tasks/_state optional historyTaskId metadatadır; ayrı yapı sayılmaz. Kişisel JSON değişmedi, eski kayıtlara toplu history üretilmedi. Yeni complete/undo aynı batch; history task delete'den bağımsız yaşar. [Gerçek doğrudan/adaptör kanıtı](../dogrulama/DEV-036.md). 8/15, final veri şartı hâlâ açık.

## DEV-038 — D09/D10 gerçek iki şema
`users/{uid}/notificationPreferences/current` (8 alan) ve `users/{uid}/notifications/{id}` (10 alan) gerçek okuma-yazma/yaşam döngüsü/yetkiyle uygulandı. Tam tür/null/revision/kimlik, kaynak ilişkisi/CRUD, timestamp, cursor ve eski eksik tercih davranışı [modül sözleşmesinde](../modules/bildirim-merkezi.md); örnek kayıt/sır veya geçmiş backfill yok. Kullanılan inbox createdAt tek alanlı sırası varsayılan index kullanır; yeni composite index yok. read/hidden alanları fiziksel silme yerine metadata yaşam döngüsüdür. Artık **10/15 anlamlı online yapı**; parent users ve helper intent/state ek yapı sayılmadı. [Gerçek kanıt](../dogrulama/DEV-038.md).

## DEV-040 — D11 yönetici devir talebi
[D11 on alan/tür/null/revision/üyelik nesli ve atomik yaşam döngüsünün tek sözleşmesi](../modules/yonetici-devri.md). Gerçek yol `households/{home}/adminTransfers/{id}`; create/read/karar update, terminal immutable ve fiziksel delete yasak. `adminTransferId/adminEpoch` ev teknik metadatası, `ownerEpoch` davet dönemi; ayrı yapı sayılmaz. Eski eksik alanlar null/boş varsayılanla okunur, geçmiş uydurulmaz. Son 50 createdAt sorgusu tek alan indeksi; bildirim sourceID'si ayrıca aynı ev server get. Finans/üyelik kayıtlarına göç veya yeniden yazım yok. [Gerçek kanıt](../dogrulama/DEV-040.md); **11 yapı/14 ekran**.

## DEV-041 — Canonical D13/D14/D15 ve sürüm
D13 `households/{home}/expenses/{expense}/financePayments/{paymentID}`, D14 aynı gider altında `paymentCorrections/{requestOpID}`, D15 `households/{home}/billTemplates/{seriesID}` gerçek iş kayıtlarıdır. [Tam alan/tür/null/kimlik/sürüm/sorgu/işlem sözleşmesi](../modules/finans-v2.md). Gider V2 eski 31 wire alanına schemaVersion=2 ve paymentIDs ekler (33); payments boş, aggregate guard ile doğrulanmış projeksiyondur. Modelde storageVersion yalnız UI metadatası, fazladan iş yapısı değildir. Source old revision/history/opIds/pay/period IDs arşivde ve canlı kayıtta korunur. Tamamlanmış V2 eski para snapshot'ına dönmez. financeMigrations/financeLegacy teknik kanıt/arşiv, ayrı D12 veya yeni iş yapısı sayılmaz. V1/V2 karma okuma tek borç hesabı; yalnız ilgili işlemde resumable geçiş. **14/14**; [gerçek kanıt](../dogrulama/DEV-041.md).

## DEV-043 — D12 ev arşivi
`householdArchives/{home}` gerçek sekiz alanlı immutable hak/keşif kaydı: homeID/name/archivedBy/authorizedReaderUID/reason, schemaVersion1, createdAt/archivedAt. Kaynak ev+üyelik+arşiv tek atomik geçiştir; eski kapalı eve otomatik hak verilmez. Teknik financeLegacy ile karıştırılmaz. [Tam alan/işlem sözleşmesi](../modules/ev-arsivi.md), [gerçek kanıt/yayın durumu](../dogrulama/DEV-043.md). D12/E15 uygulaması ve açık onaylı canlı rules yayını tamam: 15/15; manuel/final kabul değildir.


## DEV-047 — Gider fişi
D16 yerel uygulama: `households/{home}/expenseReceipts/{expense}`;11 alanlı bağımsız pending/ready/deleting yaşam döngüsü ve authenticated Storage nesnesi. Ayrıntılı alan/tür/sorgu/ilişki/işlem [EV-45](../prompts/45-gider-fisi.md). Gider/kuruş kimlikleri aynı, göç/backfill yok; eksik metadata boş, bozuk metadata hata. `receiptQuota/global` teknik monoton toplam bütçedir, ek ders veri yapısı değildir. Uygulanan16 veri yapısı/15 ekran; D16 canlıda, manuel kabul bekler.


## DEV-049 — Masraf belgesi ve inceleme
D16 metadata aynı11 alan/schemaVersion1/expenseID/uploadID/path; yalnız contentType enum JPEG/PNG/PDF. Eski receipt isimleri ve Storage `/image` son eki teknik uyumluluktur, yeni göç/taşıma/kopya yok. Eski resimler okunur; eski istemci PDF bilmezse hata verir, boş sayıp üzerine yazamaz.16 yapı/15 ekran aynı. [EV-47](../prompts/47-masraf-belgesi.md).
