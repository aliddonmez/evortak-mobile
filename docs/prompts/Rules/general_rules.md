# EvOrtak — Güncel ürün bağlamı

### Yeniden Üretim ve Okuma Kuralı

1. **Tarihsel Swift atıfları:** EV-12…14 ve prompt içindeki "Swift görünümünü/kurallarını koru" gibi ifadeler tarihsel referanslardır; projede Swift kodu aranmaz. Bunun yerine [teknik mimari](../../teslim-belgeleri/03-teknik-mimari.md), [veri modeli](../../teslim-belgeleri/04-veri-modeli.md), [ekranlar ve akışlar](../../teslim-belgeleri/05-ekranlar-ve-akislar.md) ve [yetkilendirme](../../teslim-belgeleri/06-yetkilendirme.md) belgeleri uygulanır.
2. **Özgün metin ve güncel ek önceliği:** Aynı dosyada özgün prompt metni ile güncel okuma eki çelişirse bu dosya (`general_rules.md`) ve `docs/teslim-belgeleri/01…06` belgeleri önceliklidir.
3. **Arayüz/tasarım:** Sıfırdan üretimde [ekranlar ve akışlar](../../teslim-belgeleri/05-ekranlar-ve-akislar.md) belgesindeki Türkçe Cupertino, sekme sırası (Bugün, Alışveriş, Masraflar, Evim, Hesabım) ve renk kuralları esas alınır.

## Güncel kullanım / okuma eki · Firestore alanları

| Gösterim | Anahtar | Değer |
|---|---|---|
| `field: Type \| null` | Zorunlu | Geçerli değer veya açık null |
| `field?: Type \| null` | Atlanabilir | Varsa geçerli değer veya açık null |
| `field: Type` | Zorunlu | Geçerli, null olmayan değer |
| `field?: Type` | Atlanabilir | Varsa null olmayan değer |

Türü ortak yazılan adlarda her anahtar ayrı değerlendirilir. Durum geçişleri bu tablodan daha dar olabilir. Örneğin açık görevde tamamlanma alanları null, tamamlanan görevde yapan UID ve onaylı sunucu zamanı zorunludur. Geçici bekleyen SDK görünümü kalıcı şemayı değiştirmez.


**Alan sözlüğü** · Her satır tek bir iş belgesini tanımlar. Teknik durum ve kota kayıtlarını sayıya katma. D07 tip dökümü finans bölümündedir.

- **D01** · name: String, ownerID: String, memberIDs: List<String>, createdAt: Timestamp. Yalnız bu dört alanla kurulur. Sonradan deletedAt?: Timestamp, adminTransferId?: String | null, adminEpoch?: String
- **D02** · householdID: String. Kurucuda tek alan, davetle katılımda ayrıca inviteID: String zorunlu
- **D03** · displayName: String (tek alan)
- **D04** · householdID, householdName, createdBy, status: String. createdAt, expiresAt: Timestamp. ownerEpoch?: String (yoksa boş dönem). Yalnız kabulde usedBy: String ve usedAt: Timestamp birlikte eklenir
- **D05** · id, title: String. done: bool. _revision: int. dueAt, completedAt: Timestamp | null. completedBy, completedByName: String | null. completionId?, assignedTo?, claimedBy?, repetition?, nextTaskId?, previousTaskId?: String | null. rotationMemberIds?: List<String> | null. rotationIndex?: int | null
- **D06** · id, name, quantity: String. purchased: bool. _revision: int. claimedBy?: String | null. Satın alınmış üründe etkin üstlenme yok
- **D07** · V1 tam 31, V2 tam 33 anahtar. 30 alan ve updatedAt: Timestamp. V2 ayrıca schemaVersion: int = 2, paymentIDs: List<String> içerir. V2 payments boş haritadır. Aşağıdaki tip dökümünü kullan
- **D08** · Tam 16 zorunlu anahtar. id, taskId, title, completedBy: String. completedAt: Timestamp. createdRevision, revision: int. assignedTo, claimedBy, completedByName, repetition, undoneBy: String | null. dueAt, undoneAt: Timestamp | null. rotationMemberIds: List<String> | null. rotationIndex: int | null
- **D09** · Tam 8. uid: String. schemaVersion: int = 1. revision: int. inAppEnabled, taskChanges, payments, invitations: bool. updatedAt: Timestamp
- **D10** · Tam 10. id, recipientUID, homeID, type, sourceID, actorUID: String. sourceRevision: int. createdAt: Timestamp. readAt, hiddenAt: Timestamp | null
- **D11** · Tam 10. id, homeID, fromUID, toUID, targetMembershipKey, status: String. revision: int. createdAt: Timestamp. decidedAt: Timestamp | null. decidedBy: String | null. Beklerken son iki alan null
- **D12** · Tam 8. homeID, name, archivedBy, authorizedReaderUID, reason: String. schemaVersion: int = 1. createdAt, archivedAt: Timestamp
- **D13** · Tam 5. homeID, expenseID, correctionID: String. sourceRevision: int. correctionID işaretçi yokken boş dizge. payment tam 8 alanlı harita (id, debtor, creditor, status, reversal, requester: String. amount, revision: int)
- **D14** · Tam 13. id, homeID, expenseID, paymentID, requester, counterparty, status: String. revision, sourceRevision, createdAt: int. decidedAt: int | null. decisionOp: String | null. legacy: bool
- **D15** · Tam 12. id, creator, payer, title, category, lastOp, sourceID: String. anchor, revision, lastYear, lastMonth: int. active: bool
- **D16** · Tam 11. schemaVersion: int = 1. homeID, expenseID, creatorUID, uploadID, path, contentType, status: String. size: int (1–1.048.576). createdAt, updatedAt: Timestamp

> Sonradan eklenen kullanım açıklaması. Uygulama sırası [ana dizindedir](../README.md). Her modülde ilk olarak ortak kuralları, sonra ilgili bölümün davranışlarını ve EV dosyasındaki güncel eki oku.

Bu belge mevcut ürünün analiz/tasarım ayrıntılarını tek ana bankaya bağlar. Özgün P-EV/AC kimliklerini, DEV girdilerini veya test sonuçlarını değiştirmez. Her EV kümesi kendi yazıldığı aşamayı ve sürümü anlatır; birden fazla aşamada güncellenmiş özellikte son kabul edilmiş davranış bu ortak bağlam ve güncel teslim belgeleriyle okunur. Ara aşama hedefleri bugünkü tamamlanmış özellik sayılmaz.

Ortak kurallar ve teknik girdiler kendi tarih ve sürümleriyle birlikte değerlendirilir.

[Analiz ve tasarım](../../teslim-belgeleri/README.md) · [Gerçek kaynak/test izi](../../teslim-belgeleri/08-izlenebilirlik.md) · [Gerçek DEV girdileri](../kayitlar/README.md)

## Başlangıç ve tüm promptların ortak bağlamı

İlgili adımlar · [EV-00](../Modules/Core/base.md#ev-00), [EV-01](../Modules/Core/base.md#ev-01), [EV-07](../Security/Authorization.md#ev-07)

Ürün: Türkçe EvOrtak; ev arkadaşlarının kişisel alanlarından ayrı ortak görev, alışveriş, masraf, ödeme ve ev yönetimi uygulaması. iOS gerçek çalışma hedefi; Android iskeleti bulunur, Android Firebase/PDF/alarmlar test edilmeden destek iddiası yok. Web demo veya ekran maketi teslim değildir.

Güncel teknik hedef Flutter3.47.6/Dart3.13.5 (SDK kısıtı ^3.13.0), paket adı evortak_mobile, iOS bundle com.evortak.evortakMobile. Doğrudan bağımlılıklar: app_links7.2.2, characters1.4.1, cloud_firestore7.3.0, cupertino_icons2.0.0, file_selector1.1.0, firebase_auth7.2.0, firebase_core5.3.0, firebase_storage14.2.0, image_picker1.2.4, path_provider2.1.6, share_plus13.3.1, uuid4.7.0; Flutter/localizations/test SDK sürümünden; flutter_lints6.0.0. Gerçekte çözülen lock kaydedilir; bir sürüm kullanılamıyorsa eksik/uyumsuzluğu bildir, sessiz yükseltip aynı koşum deme.

Mimari MVVM+Repository: lib/app bileşim/kapsam; lib/core/{data, application, presentation}; lib/features/<özellik>/{domain, data, application, presentation}. Domain saf Dart; repository portu domain/core; Firebase/dosya/native yalnız data; VM portlarla koordinasyon; View kural veya SDK işlemi yapmaz. ChangeNotifier/Stream; bağımlılıklar main/bootstrap'ta kurulur. Her model immutable veya derin değiştirilemez snapshot.

Ders kapıları: DR-01 Flutter ve gerçek mobil çalıştırma; DR-02 en az 15 anlamlı online veri yapısı; DR-03 en az 15 çalışan kullanıcı ekranı; DR-04 gerçek backend CRUD/kalıcılık; DR-05 auth/çoklu rol/ev-sahiplik yetkisi; DR-06 loading/error/empty/retry,320 px ve2x yazı; DR-07 koddan önce küçük prompt/AC; DR-08 gereksinim→prompt→çıktı→test→gerçek sonuç izi. Testlerin beklentilerini sonucu çalıştırılmış gibi yazma.

Ürün gereksinim grupları: UR-01 hesap/kişisel izolasyon; UR-02 ev/davet; UR-03 rol-sahiplik; UR-04 görev/atama/üstlenme; UR-05 tekrar/sıra/gerçek geçmiş/ayrılan üye onarımı; UR-06 alışveriş; UR-07 gider/fatura/pay; UR-08 ödeme/karşılıklı düzeltme; UR-09 masraf belgesi/kota; UR-10 alıcı bildirimleri/hesap tercihleri/yerel alarmlar; UR-11 ayrılma/devir/arşiv; UR-12 offline/eşitleme. K-01-05 profil adı ve K-05-05 toplu onarım da kapsamdır. Ürün koşulları [02](../../teslim-belgeleri/02-gereksinimler.md) belgesinde ayrıntılandırılır.

Güncel gezinme sırası sabittir: Bugün, Alışveriş, Masraflar, Evim, Hesabım. Kişisel veriler cihazda guest/UID JSON; ortak işlevler gerçek Firebase Auth/Firestore/Storage; kişisel bulut eşitleme yok. Yöneticilik profil adından/e-postadan türetilmez. Ali yönetici, Saner ve Mert üye yalnız yeni sentetik test hesabı bağlamıdır.

**Çalışma ortamı:** uygulama çalışma ortamı ile backend test ortamını ayır. `lib/core/data/firebase_runtime.dart`, yerel `lib/firebase_options.dart` seçenekleriyle `evortak-flutter` proje kimliğini doğrular; başka proje kimliği başlangıç hatasıdır. Uygulamanın hazır bir demo/üretim ortam anahtarı veya emülatöre geçiş seçicisi yoktur. Emülatör `demo-evortak` ve `firebase.rules.json` yalnız ayrı test araçlarının ortamıdır; uygulama arayüzü otomatik olarak oraya bağlanmaz. Mevcut online kabul Frankfurt Firestore ve Iowa Storage ortamına aittir. Yetkili geliştirici yerel Firebase/iOS seçeneklerini hazırlar; bu dosyalar olmadan runtime kişisel devam seçeneği derleme hatasını çözmez. Test amaçlı SDK emülatör aracı ayrı bir giriş noktasıdır. Auth Email/Password ve Türkçe doğrulama/sıfırlama kullanılır. Yeni proje/servis/faturalandırma veya deployment bu sözleşmenin otomatik adımı değildir. Sırlar, Apple team ve yerel bağlantı dosyaları Git dışındadır.

**Veri envanteri:** D01 ev, D02 güncel üyelik, D03 ev profil adı, D04 davet, D05 görev, D06 ürün, D07 gider, D08 gerçekleşme, D09 hesap bildirim tercihi, D10 alıcı bildirimi, D11 devir talebi, D12 arşiv hakkı, D13 canonical ödeme, D14 düzeltme talebi, D15 fatura şablonu, D16 masraf eki. Alan/yollar aşağıdaki modül açıklamaları ve 04 veri modelinde tamamlanır. Auth alanı/yerel dosya/enum/_state/financeChecks/guard/migration/kota/bellek kopyaları yeni iş yapısı sayılmaz.

**15 ekran amacı:** E01 Bugün; E02 görev formu; E03 alışveriş; E04 ürün formu; E05 Hesabım (giriş/kayıt/oturum tek); E06 Evim; E07 cihaz hatırlatma ayarları; E08 bağımsız pay hesaplayıcı; E09 Masraflar; E10 gider formu; E11 gider ayrıntısı; E12 görev ayrıntısı ve gerçek geçmiş; E13 bildirim merkezi/hesap tercihleri; E14 yönetici devri; E15 ev arşivleri. Ekle-düzenle/rol varyantı, picker, onay, belge zoom ve arşiv kategori durumları yeni ekran diye sayılmaz. Davet/ev ayarları alt rotaları gerçek çalışır ama bu minimuma ayrıca eklenmez.

Dış kapsam: görev fotoğrafı, OCR/LLM ile masraf çıkarma, banka/kart transferi, Apple giriş, hesap silme, uzaktan push/FCM/APNs/Functions, çoklu ek/Word/Excel/dışa aktarma, arşiv yeniden açma/paylaşma. UI fotoğraf eklemekten otomatik borç üretemez. Eksik ürün bilgisinde varsayımı ayrı bildir; altyapı sırlarını isteme. Önce her küçük promptu, sonra gerçek çıktısını/testini uygula; bütün paketi tek dev kod üretimi gibi atlama.

**Bağımlılıklar**

1. **Temel** · EV-00 → EV-02 → EV-03 → P-EV-01.1. Sadece mevcut kişisel bağımlılıkları bağla.
2. **Kişisel ekranlar** · EV-04 → EV-05 → EV-06. Görsel dil için BAGLAM ölçüleri yeterli.
3. **Hesap ve ev** · EV-07 → P-EV-01.2 → EV-08 → EV-25 → EV-15 → EV-16. Hesap değişiminde açık formları tekrar denetle.
4. **Ortak listeler** · EV-17 → EV-18 → EV-19 → EV-20 → EV-21 → EV-22 → EV-23 → EV-24 → EV-26 → EV-27 → EV-49.
5. **Görev ve gider** · EV-28 → EV-29 → EV-30 → EV-31 → EV-33 → EV-34 → EV-35. Tamamlama ve geri alma ile geçmişi atomik bağla. EV-31.5 içindeki belgeyi EV-45'e bırak.
6. **Bildirim ve yönetim** · EV-36 → EV-37 → EV-38 → EV-39 → EV-40 → EV-41. Bildirimi kaynak işlemiyle birlikte yaz. V1 geçişini sentetik veriyle sına.
7. **Son görünüm ve belge** · EV-42 → EV-43 → EV-44 → EV-45 → EV-46 → EV-47 → EV-48. Arşivde belge okumasını bağla. EV-49 testlerini tekrar çalıştır.
8. **Kontrol** · EV-10 her aşamada ve finalde uygulanır. Sonuçları kendi koşumuna göre kaydet.

EV-09 ve EV-11 taslak, EV-12…14 geçmiş referansı, EV-32 ara plandır. Bunları kod üretiminde atla. Bu sıra ürünün bağımlılıklarına göre düzenlenmiştir. Gerçek tarih sırası için DEV girdilerini izle.

Henüz oluşturulmamış bir sınıfı içe aktarma. Önce portu tanımla ve hazır olduğunda gerçek adaptörü bağla. Geçici kabuk kabul kanıtı sayılmaz.

**Genel hata sözleşmesi:** Her asenkron işlem loading/busy, başarı, empty, bulunamadı/erişim kaybı, doğrulama, bağlantı, sunucu reddi ve bozuk veri durumlarını ayırır. İstek süresi dolması sunucuya gönderilmiş yazıyı iptal etmez. Aynı eylem beklerken ikinci gönderim kapalı; iptal yalnız başlamamış formu kapatır. Görünen hata yanında uygun yeniden deneme vardır; yetki kaybında eski kayıt gizlenir. Bozuk veriyi boş sayıp üzerine yazma. Günlüklere parola, oturum, davet bağlantısı veya dosya baytları yazma.
**Yerelleştirme:** Bütün kullanıcı metinleri Türkçe, kod tanımları İngilizce; tarih ve para tr_TR. İşlem kimlikleri güvenli tekil UUID, UID gerçek Auth kimliğidir; görünen ad yetki sağlamaz. Sunucu kabul zamanında Firestore serverTimestamp, takvim planında cihazın yerel takvimi, fatura vadesinde sabit Türkiye UTC+03 kullanılır. Yalnız client-ms olduğu belirtilen eski finans olayları sunucu zamanı diye gösterilmez.

### Kontrol edilecek davranışlar

- Boş klasör flutter analyze ile çözümlenebilir; olmayan özelliğe import veya fake tamamlandı durumu yok.
- Aynı paket/kimlik, Türkçe UI, beş sekme hedefi ve katman yönleri korunur; uygulamanın sabit proje kontrolü ile ayrı backend test ortamı karıştırılmaz.
- 16 yapı/15 ekran yalnız gerçek işlev ve kalıcı backend kanıtıyla sayılır; minimum sayıyı metin yazmak karşılamaz.
- Geliştirme girdisi ortak bağlam, ilgili analiz ve sıralı EV adımlarıdır. Haricî örnek kod veya gizli hesap bilgisi aranmaz. Çalıştırılmayan kontrol açık kalır.

## Görsel dil ve navigasyon

İlgili adımlar · [EV-00](../Modules/Core/base.md#ev-00), [EV-06](../Screen/BugunScreen.md#ev-06), [EV-30](../Screen/MasraflarScreen.md#ev-30), [EV-42](../Screen/BugunScreen.md#ev-42)

Tasarım sabitleri: useMaterial3=false; sistem iOS fontu/Cupertino simgeleri; Türkçe locale/delegates, açık-koyu sistem teması. Renkler açık/koyu: accent #315CCE/#ADC3FF; background #F5F7FB/#141B29; card #FFFFFF/#202B3C; soft #E9EFFC/#263958; secondary #58677D/#B2BFD2; onAccent #FFFFFF/#12264F. Başlık gövdeye göre belirgin, ikincil metin silik ama okunur; varsayılan Material mor/indigo tasarımına geçme.
Yerleşim: içerik max760 mantıksal px, ana yatay kenar20–24; kart iç16–20; kart radius20, özet/hero24; bölüm arası16–20, etiket-alan arası8–10. Ana sayfa başlığı34 kalın; ayrıntı merkez başlık17 semibold; kart başlık17–20 semibold, gövde15–17, açıklama13–15. Hafif secondary alpha0.10 kenar, ağır gölge/gradyan/kalabalık chip yok. Ana buton accent dolgulu radius22, ikincil sade metin/tonlu satır, en az44 px dokunma alanı. Klavye açık form kaydırılır; alt sheet üst köşeleri28, SafeArea ve altta klavye boşluğu vardır.
Alt çubuk CupertinoTabBar/sabit IndexedStack: güneş Bugün, sepet Alışveriş, belge Masraflar, ev Evim, kişi Hesabım; seçili dolu simge/accent, diğer secondary; yükseklik50+SafeArea ve büyük yazıda uyumlu. Sekme geçişi VM/scroll'u sıfırlamaz. UID/ev değişiminde eski form/rota kapanır, seçili sekme güvenli korunur. Evimiz/Bana özel selector: soft zemin, card seçili kapsül,9 px dikey iç boşluk.
Form header: solda Vazgeç, ortada Yeni/Düzenle, sağda Ekle/Kaydet. Doğrulama açıklaması ilgili alan/eylemde. Silme/ayrılma için alttan CupertinoActionSheet, ayrı Vazgeç, destructive kırmızı. Finans Kişi/Durum filtresi eski dropdown değil, tonlu yuvarlatılmış seçim satırı→alttan işaretli liste; seçim kaynağı değiştirmez. Gerçek veri yüklenmeden sahte sıfır tutar/görev sayısı gösterme.

### Kontrol edilecek davranışlar

- Sekme sırası/simgeler/renk paleti sayısal sözleşmeyle eşleşir; ana formda Vazgeç/Ekle veya Kaydet görünür.
- 320 px/2x ve uzun metinde overflow/erişilemeyen buton yok; form klavyede kaydırılır.
- UID değişimi eski rota/forma yazı taşımaz; sekme rebuild'i yeni veri aboneliği açmaz.
- Filtre/onaylar yuvarlatılmış sade alt seçimdir; iptal veri veya filtre sorgusu yazmaz.

## Kişisel kalıcılık ve hesap kapsamı

İlgili adımlar · [EV-03](../Modules/Core/base.md#ev-03)

RecordRepository<T>: async load/save; ayrı live/recoverable yetenekleri ortak backend fazında gelir. JSON dosyası {version:1, records:[Map…]}; root application support/guest ve accounts/<base64url UID>, her alanda tasks-v1.json/shopping-v1.json. UID kodlama şifreleme değildir. DeviceEmailHistory aynı sürümde recent-emails-v1.json; en çok5 trim/case-insensitive tekil adres, son kullanılan önce. Parola/token saklanmaz.
Kişisel HomeTask JSON: id, title, personal:true, dueDate ISO8601 veya null, repetition daily/weekly/null, done, completedAt ISO/null, nextTaskId, assignedTo, claimedBy, completedBy, completedByName, rotationMemberIds, rotationIndex nullable. completionId/previousTaskId ortak wire alanıdır; eski yerel şema buna zorlanmaz. Kişisel ShoppingItem yalnız id, name, quantity, purchased. Her kayıt kimliği tekil, bozuk/tür/sürüm uyuşmazlığı boş liste sayılmaz.

### Kontrol edilecek davranışlar

- A kaydı B/guest listesine görünmez; çıkışta guest eski kayıtları geri gelir, otomatik aktarım yok.
- Bozuk ana baytları değişmeden korunur ve loaded=false; kaydet kapalı, açık hata/yenile vardır.
- Yazma reddi eski görünür done/purchased ve dosyayı korur; yeni repository aynı başarılı kaydı okur.
- Geçmişten adres silmek hesabı silmez; geç A sonucu B ekranını değiştirmez.

## Hesap, doğrulama ve profil adı

İlgili adımlar · [EV-06](../Screen/BugunScreen.md#ev-06), [EV-08](../Security/Authentication.md#ev-08), [EV-25](../Modules/Account/base.md#ev-25), [EV-42](../Screen/BugunScreen.md#ev-42), [EV-43](../Screen/EvimScreen.md#ev-43)

Account:id, email, verified, nullable displayName. AuthRepository available/current/watch/signIn/register/sendVerification/refresh/resetPassword/signOut/updateName. Gerçek adaptör Firebase userChanges; unavailable adaptör hazır değilken guest/null. E-posta trim ve basit biçim; giriş parolası boş değil, kayıt en az6 Unicode grapheme ve tekrar eşit; parolaya trim/case dönüşümü yok. Profil ad-soyad trim1…80 grapheme, kontrol/satır karakteri yok; iki sözcük zorunlu değil. Evde görünen1…40 UTF16 adı bundan ayrıdır.
E05: misafirde Giriş yap/Kayıt ol segmenti, e-posta/son adresler, parola göster-gizle, kayıtta tekrar, Şifremi unuttum. Mod/sekme geçişinde parola temizlenir. Oturumlu Hesabım sırası profil→tercihler→ev/geçmiş→cihaz bilgisi→çıkış. Profilde ad ve hemen yanında küçük kalem/Düzenle; büyük ayrı ad düzenleme kartı ve yinelenen Hesabın başlığı yok. E-posta ve doğrulama durumu; doğrulanmadıysa Tekrar gönder/Doğruladım kontrol et. Çıkış en altta, açık onaylı; iptalde oturum aynı.

### Kontrol edilecek davranışlar

- Kayıtta5 grapheme ret,6 kabul; eşleşmeyen tekrar ret; boşluk/büyük harf içeren parola aynen gider.
- Doğrulama hatası hesap kaybı yapmaz; doğrulanmamış hesap ortak backend yazısı yapamaz.
- Ad kaydet kalıcıdır; Ali/Saner/Mert adları rol veya doğrulanmış kimlik sağlamaz.
- Çıkış iptali yazmaz, eski hesap formu yeni UID'ye kayıt taşımaz; beklerken ikinci çağrı yok.

## Ev, üyelik ve ev yönetimi

**Güncel kullanım / okuma eki** · Envanter 15 farklı kullanıcı amacını sayar. E02 Görev ve E04 Ürün, [showModalBottomSheet](../../../lib/app/swift_style.dart#L101) üzerinden açılan bağımsız veri giriş formlarıdır. Her biri doğrulama, kaydetme ve vazgeçme sorumluluğu taşır. Yeni/düzenle varyantları, onay panelleri, zoom ve rol farkları ek ekran sayılmaz. [Ev ayarları ve Ev davetleri](../../../lib/features/household/presentation/household_page.dart#L507) ayrı rotalardır ve E06 kapsamında kalır.

- **E14** · Evim → Ev ayarları → Yönetici devri.
- **Yönetici** · Birden fazla üyede Evim → Ev ayarları → Evi sil. Son üye ve arşiv özelliği etkinse Evim → Ev ayarları → Evi arşivle. Açık finans kapanışı engeller.

İlgili adımlar · [EV-15](../Modules/Household/base.md#ev-15), [EV-16](../Modules/Household/base.md#ev-16), [EV-33](../Modules/Expenses/base.md#ev-33), [EV-42](../Screen/BugunScreen.md#ev-42), [EV-43](../Screen/EvimScreen.md#ev-43)

D01 households/{home}: name String trim2…60 UTF16, ownerID String, memberIDs sıralı tekil UID listesi, createdAt server Timestamp; optional deletedAt Timestamp, adminTransferId?: String | null, adminEpoch eksikse boş String. D02 users/{uid}/membership/current: householdID String; katılmada inviteID String üyelik nesli, kurucuda yok/boş. D03 households/{home}/members/{uid}: displayName trim1…40 UTF16; profil belgesi olmayabilir, eksik ad gerçek üye sırasına göre Ev üyesi N olarak gösterilir; e-posta paylaşılmaz.
OwnerID memberIDs içinde olmalı; rol ayrı client yazısı değil owner karşılaştırmasıdır. Bir UID aynı anda tek aktif ev. create ev+kurucu membership atomik, profile otomatik sahte ad eklenmez. Ad düzenleme yalnız kendi üye profili. Root/member/current işlemleri server verification ve aktif home/current eşleşmesiyle yetkilendirilir.
E06 Evim: üstte ev adı/kısa rol-üye özeti, üyeler listesi; ad solda, rol/(Sen) etiketi; owner'ın diğer üyelerde küçük Evden çıkar eylemi sağda. Üyenin kendisi Evden ayrıl yapabilir; owner kendini çıkaramaz. Kendi ev adını kaydetme/davetler/yıkıcı ayarlar ana görünümü doldurmaz; Ev ayarları/Davetler ayrı alt rota. Yönetici devri Ev ayarları içindedir. Evsizde oluştur/link önizleme; doğrulanmamışta doğrulama yolu. Aynı ev yenilenirken isimler kaybolup yanıp sönmez.
EV-31 ve EV-39 ile ayrılma/çıkarma kendi açık borç/alacak/ödeme-düzeltme rezerviyle engellenir; başka kişinin ilgisiz borcu bireyi kilitlemez. Owner başka kişi varken devretmeden ayrılamaz. Son üye arşiv (EV-16, EV-41); çok üyeli Evi sil/deletedAt kapatma owner-only ve evin tüm açık finansında ret, arşiv hakkı üretmez. Kaynakları hard purge etme.

### Kontrol edilecek davranışlar

- Create ev+membership tek sonuçtur; ikinci aktif ev ve kısmi create backend reddi.
- Üye yalnız kendi adını yazar; owner dışında çıkarma/kapatma ret, owner kendi çıkarma ret.
- Aynı ev yenilemesinde ad sabit; scope kaybında açık alt rota/isim/eylem gizlenir.
- Borç kapıları tamamlandığında reddedilen ayrılma/çıkarma/kapatma görünür açıklama verir; kişisel JSON/Auth korunur.

## Davet ve katılma akışı

İlgili adımlar · [EV-15](../Modules/Household/base.md#ev-15), [EV-16](../Modules/Household/base.md#ev-16), [EV-38](../Modules/Household/authz.md#ev-38)

D04 invitations/{token}: householdID, householdName, createdBy String, createdAt/expiresAt Timestamp, status active/accepted/revoked; optional ownerEpoch String varsayılan boş, usedBy String ve usedAt Timestamp yalnız kabulde. Token kriptografik rastgele32 baytın64 küçük hex gösterimi, en fazla7 günlük; normal client7gün−1dk oluşturabilir. Link yalnız evortak://invite/<64 küçük hex>; input trim, yüzde kodlama/userInfo/port/query/fragment/ek path reddi. Link loglanmaz.
Preview daveti tüketmez; geçerli ev adı/durumunu gösterir. Kabul aktif verified evsiz kullanıcıda davet+ev memberIDs+users/current birlikte transaction; current inviteID=token yeni üyelik nesli. Aynı actor zaten aynı kabulü yaptıysa idempotent sonucu oku; farklı ikinci actor kazanamaz. Aktif ev, owner/epoch, server expiry, usedBy/time her seferinde doğrulanır. Eski yönetici dönemindeki aktif davet UI'da Önceki yönetimden—geçersiz; başka owner'a gidip geri dönünce canlanmaz.
Evim→Davetler: owner oluştur/kopyala/native paylaş/iptal; aktif olmayan geçmiş kaldırma yalnız yetkili creator/güncel owner ve bitmiş davet. Aktif token silmek yerine önce iptal gerekir. Evim evsiz alanında yapıştır→önizleme→Kabul et/Vazgeç. Cold/warm app_links initial+stream; pending token yalnız bellek, giriş/doğrulama sonrası önizleme; otomatik katılma yok.

### Kontrol edilecek davranışlar

- Preview ardından token hâlâ aktif; açık kabulde en fazla bir yeni üye oluşur.
- Parametre/fragment/yüzde kodu/yanlış token URI'leri backend çağırmadan reddedilir.
- Kullanılmış veya geçmiş yönetim daveti yeniden canlanmaz; role göre düğme gizleme backend izni yerine geçmez.
- Login sonrası yalnız önizleme açılır; Vazgeç üyelik yazmaz, offline kabul başarı göstermez.

## Görev kuralları, tekrar ve sıralı sorumluluk

İlgili adımlar · [EV-02](../Modules/Tasks/base.md#ev-02), [EV-04](../Screen/BugunScreen.md#ev-04), [EV-18](../Modules/Tasks/base.md#ev-18), [EV-19](../Modules/Tasks/authz.md#ev-19), [EV-21](../Modules/Tasks/base.md#ev-21), [EV-23](../Modules/Tasks/base.md#ev-23), [EV-24](../Modules/Tasks/base.md#ev-24), [EV-42](../Screen/BugunScreen.md#ev-42)

HomeTask final alanları:id, title, personal, timing?, done, completedAt?, nextTaskId?, previousTaskId?, assignedTo?, claimedBy?, completedBy?, completedByName?, completionId?, rotationMemberIds?, rotationIndex?. TaskTiming dueDate DateTime ve repetition daily/weekly/null. Başlık trim1…500 UTF16; güvenli tekil id; kişisel ortak actor/rotation alanları kullanmaz. Backend tarihleri Timestamp, yerel JSON tarihleri ISO; eski optional alan yokluğu null, sahte yapan/history üretilmez.
Günlük/haftalık sonraki tarih planlanan saatten takvimde+1/+7 gün adımla tamamlamadan kesin ileri ilk tarih; completion anından yeni saat kurma. Gecikmiş bir iş için aradaki günlerin görevlerini doldurma yok; tek child. Ortak child.previousTaskId parent, parent.nextTaskId child. Tamamlanan kayıt düzenlenemez. Erteleme aynı id/sorumlu/sırayı korur. Tamamlama herhangi güncel üye olabilir; assignedTo planlanan, claimedBy geçici, completedBy gerçek actor. Completion claim temizler, child'a eski claim/yapan taşınmaz. Claim null→self; bırakma yalnız self→null; başkasını devralma yok.
Sıra yalnız tarihli günlük/haftalık ortak işte2…50 tekil aktif UID; index geçerli ve assignedTo=order[index]. Tamamlayan kim olursa olsun sonraki index=(eski+1)%uzunluk. Claim/erteleme ilerletmez. Eski inaktif UID geçmişte okunur, açık tamamlamadan önce kullanıcı düzeltir; sessiz atlama yok.
Undo: açık child tek atomik sonuçta kaldırılır, parent açılır ve eski planlanan sıra döner. Child tamamlandıysa ret; hata eylem yerinde. Child'da kullanıcı değiştirdiği başlık/tarih/tekrar veya açıkça kaldırdığı tarih korunur; değişmeyen otomatik tarih parent eski planına döner. Tekrar kapandıysa rotation temizlenir. Seçili görev silinince yalnız o görev silinir, komşu next/previous bağ ve gerekirse tekrar/sıra temizlenir, history kalır.
E01 Bugün: Merhaba+gerçek ad/kısa açıklama, ev veya kişisel alan etiketi, zil/rozet; Evimiz/Bana özel segmenti; gerçek bekleyen/tamamlanan sayıları, belirgin Yeni görev; bekleyen tarih artan/tarihsiz sonda, tamamlanan completedAt azalan. Bugün başlığı listeyi gizlice yalnız bugüne filtrelemez. Kartta daire tamamlama, başlık, sorumlu/üstlenen/yapan, tarih/tekrar/sıra, Ayrıntılar ve menü. E02 form başlık, tarih/saat aç-kapa, tekrar Tek sefer/Her gün/Her hafta; ortak nullable Sorumlu ve Dönüşümlü sıra picker. Picker aktif adlar, üye ekle/çıkar/yukarı-aşağı, Tamam/Vazgeç; kayıt Ekle/Kaydet ile. Mevcut görev kaynak değiştirilerek başka alana taşınmaz.

### Kontrol edilecek davranışlar

- Gecikmiş günlük/haftalık completion yalnız bir sonraki gelecekteki kaydı üretir; planlanan saat korunur.
- Ali→Saner sırasında Saner Ali işini yaparsa gerçek yapanSaner, sonraki sorumluSaner; wrap doğru.
- Açık child undo ile kaldırılır; değiştirilmiş child tercihleri parent'a korunur; done child undo reddi görünür.
- Claim/release kendine ait ve completion ayrı; tarihi ertelemek yeni occurrence veya sıra ilerlemesi yapmaz.
- Boş/aşırı başlık, inaktif/tek/tekrarlı sıra veya tutarsız index kaydedilmez; completed edit ret.

## Ortak veri, offline kuyruk ve çakışma toparlanması

İlgili adımlar · [EV-17](../Modules/Shopping/base.md#ev-17), [EV-18](../Modules/Tasks/base.md#ev-18), [EV-19](../Modules/Tasks/authz.md#ev-19), [EV-20](../Modules/Core/base.md#ev-20), [EV-21](../Modules/Tasks/base.md#ev-21), [EV-22](../Modules/Core/base.md#ev-22), [EV-49](../Modules/Core/base.md#ev-49)

D05 households/{home}/tasks/{id}: id, title: String. done: bool. _revision: int. dueAt, completedAt: Timestamp | null. completedBy, completedByName: String | null. completionId?, assignedTo?, claimedBy?, repetition?, nextTaskId?, previousTaskId?: String | null. rotationMemberIds?: List<String> | null. rotationIndex?: int | null. personal field wire'a yazılmaz; client shared modeli personal=false. Bekleyen SDK snapshot'ında server completedAt null gelebilir; yalnız metadata.pending=true iken geçici kabul edilir, onaylı tamamlanmış kayıtta null reddedilir. completedByName gerçek actor'ın ev profil adı snapshot'ı veya null; keyfi başka isim değil. _state saklı teknik belge:schemaVersion1, revision pozitif int, optional historyTaskId String. D06 shopping de aynı koleksiyon mekanizmasını kullanır, kendi bağımsız _state yalnız schemaVersion/revision.
Her save ekranda görülen _revision tabanını herhangi await öncesi sabitler. Batch state+1, yalnız değişen belgelerde aynı yeni _revision, silinenler aynı state geçişi. Backend eski/eksik/yarım/alan sahte/çapraz ev yazı paketinin tamamını reddeder. Yeni snapshot'a sessiz rebase veya otomatik ikinci save yok. Completion tek parent+child+history bağlantısı getAfter ile; historyTaskId aynı görev, bir batch en çok bir complete/undo, toplu onarım sadece açık görevleri edit eder.
Live feed records/fromCache/pending/error taşır. Cache onay değildir; offline supported write SDK'nın kalıcı kuyruğudur. Pending süresince ikinci yazı kapalı.15 sn sonra sonsuz foreground çizgi yerine “Değişiklik cihazda bekliyor. Sunucu onayı henüz gelmedi.” mesajı; load/pull/retry mevcut in-flight kuyruğa bağlanır. Timeout iptal değildir; Kapat kuyruk yazısını geri almaz.
Ağ iOS NWPathMonitor salt sinyal; resumed ve online ipucu hızlandırır; aktif/pending modelde5→10→15 sn sınırlı tekrar reconnect. Aynı DB disable/enable single-flight, finally enable, mevcut yazı sonucunu bekle/server oku. Sinyal kaçsa takip sürer; background/dispose/ACK/ret/UID-home kaybında durur. Bağlantı var işareti backend onayı değildir.
Eşzamanlı local overlay geçici tutarsız parent/child snapshot yapabilir. Codec sıkı kalır; böyle FormatException'da geçersiz liste UI'dan gizlenir fakat canlı abonelik kalıcı kapatılmaz. Sonraki geçerli rollback/server feed loaded/pending'i toparlar; yalnız eski okuma hatası temizlenir, ayrı yazı reddi korunur. Gerçek SDK dinleme hatasında yeni abonelik/retry mümkün. Bu sözleşmede kısa geçici hata ekranı başarı değildir, kalıcı kilitlenme kabul edilmez.

### Kontrol edilecek davranışlar

- Aynı revizyonda iki completion tek kazanan/tek history/tek child; kaybeden ret güncel sonucu ezmez.
- Offline kayıt onaylandı denmez;15 sn sonra sonsuz çizgi yok; internet geldiğinde elle retry zorunlu değil.
- Geçici parse/ret sonrası geçerli sunucu feed'i listeyi geri getirir; kalıcı loaded=false/pending ekranı kalmaz.
- UID/home kaybı eski listeyi/yazı sonucunu yeni scope'a taşımaz; kişisel JSON ve auth değişmez.
- Bozuk state/şema veya gerçek yetki kaybı boş başarı sayılmaz; retry yeni bir save üretmez.

## Görev ayrıntısı ve gerçek gerçekleşme geçmişi

İlgili adımlar · [EV-34](../Modules/Tasks/base.md#ev-34), [EV-35](../Modules/Tasks/base.md#ev-35), [EV-44](../Screen/MasraflarScreen.md#ev-44)

D08 households/{home}/taskCompletions/{eventID}, id=taskId_createdRevision. Tam 16 zorunlu anahtar. id, taskId, title, completedBy: String. completedAt: Timestamp. createdRevision, revision: int. assignedTo, claimedBy, completedByName, repetition, undoneBy: String | null. dueAt, undoneAt: Timestamp | null. rotationMemberIds: List<String> | null. rotationIndex: int | null. due/completed/undo Firestore Timestamp, revision int. Create başlık ve planlanan actor alanları önceki görevden, yapan gerçek auth UID ve optional gerçek profil snapshot'ından; completedAt server request.time. Snapshot alanları immutable. Undo yalnız undoneAt/undoneBy/revision değiştirir, tekrar completion yeni eventID yaratır; history fiziksel silinmez. Eski kayıtta completionId yoksa bulunmayan olay/isim/tarih uydurma yok.
E12 görev kartındaki Ayrıntılar→ayrı sayfa: üst durum ve güçlü başlık; Sorumluluk kartı (Sorumlu/Üstlenen/Gerçek yapan), Plan kartı (tarih/tekrar/sıra), İşlemler kartı, gerçek geçmiş. History başlık ve yapan adını kayıttaki haliyle, diğer üye adlarını güncel eşlemeyle gösterdiğini açıkla. Ortak Görev geçmişi girişinde evde son100 olay, taskId seçilince o görevin saklanan tüm olayları. Silinmiş görevde history gösterilir ama düzenleme/completion eylemi yok; “Görev artık mevcut değil” açıklaması. Kişisel ayrıntıda yalnız yerel mevcut metadata; gerçek backend history varmış gibi görünmez.

### Kontrol edilecek davranışlar

- Yeni completion görev+state+history aynı atomik geçiş; eksik history veya sahte actor backend reddi.
- Undo aynı olayı işaretler, recomplete yeni olay; görev adı değişimi/silme eski olayı değiştirmez.
- Eski tamamlanmış görevde history yoksa eksik geçmiş açıklaması vardır; uydurma kayıt yok.
- Ayrı route erişilir; taskId geçmişi tüm saklanan olayları, genel liste son100 sınırını dürüst gösterir.

## Kişisel ve ortak alışveriş

İlgili adımlar · [EV-05](../Modules/Shopping/base.md#ev-05), [EV-17](../Modules/Shopping/base.md#ev-17), [EV-26](../Modules/Shopping/authz.md#ev-26), [EV-42](../Screen/BugunScreen.md#ev-42)

ShoppingItem:id, name trim1…500 UTF16, quantity trim1…200 UTF16, purchased bool; ortak wire ayrıca optional claimedBy UID/null ve _revision. Kişisel JSON yalnız4 eski alan; eski ortak claimedBy yokken null. Yeni ürün UUID, purchased=false, claim=null; miktar varsayılan1 adet. Edit id/purchased/claim korur; eksik/stale kayıt ret. Alındı veya Yine lazım aynı id/miktar, kopya yok. Her güncel verified üye ortak ürünü alındı yapabilir; satın alınca claim temiz, yeniden açınca da null. Boş ürünü yalnız self üstlenir; release yalnız kendi claim'i, başkasını devralma veya edit ile claim silme yok. Üstlenme satın alma değildir.
E03 üstte Alışveriş ve gerçek alınacak/alınmış sayıları; Evimiz/Bana özel; Yeni ürün; Alınacaklar ve Daha önce alınanlar bölümleri. Kart ad/miktar ve ayrı Üstlenen/Ben üstleniyorum/Üstlenmeyi bırak; purchase tap ayrı. Menü Düzenle/Sil, açık onay. E04 ad+miktar+alan gösterimi, Vazgeç/Ekle/Kaydet, klavye boşluğu; hata formu kapatmaz. Ortak alan gate kişisel ürün sızdırmaz.

### Kontrol edilecek davranışlar

- Alındı→Yine lazım aynı id ve miktarı korur, tekrar ürün üretmez.
- Ali üstlenirse Saner de Ali adını görür; Saner claim'i devralamaz ama ürünü alındı yapabilir.
- İki claim veya edit yarışında tek revision kabulü, iki cihaz aynı son veri; ret açık.
- Guest/UID JSON ile ortak veriler ayrı; kişisel formuna ortak claim alanı yazılmaz.

## Ayrılan üyeye bağlı görevleri düzeltme

İlgili adımlar · [EV-24](../Modules/Tasks/base.md#ev-24), [EV-27](../Modules/Tasks/base.md#ev-27)

Açık ortak görevde assignedTo veya sıradaki herhangi bir UID aktif kümede değilse uyarı; sıranın inaktif kişiye gelmesini bekleme. Kişisel/tamamlanmış geçmişte uyarı/otomatik onarım yok. Kart “Bu kişi artık evde değil” ve Sorumluyu değiştir/Sırayı düzenle ile mevcut E02'yi açar. Tek üye kaldıysa kullanıcı açıkça sırayı kapatıp ayrılan sorumluyu kaldırabilir. Uyarı tek başına yazmaz.
Toplu düğme yalnız ilgili açık ortak görev varsa; yeni aktif hedef seçimi ve önizleme. Sorumlu ayrılmışsa seçilen aktif kişi; sıra aktif UID'lere filtrelenir, mevcut aktif sorumlu/index korunur. Sorumlu da ayrılmışsa eski sıralamada ondan sonraki ilk aktif kişi seçilir; birden az/tek kişi kalırsa rotation kapanır ve aktif sorumlu korunur, ayrılmış sorumlu seçilmiş aktif hedefe atanır. Eski gerçek completed history, sağlam işler, claim ve kişisel kaynaklar değiştirilmez. En fazla100 etkilenen görev; üstünde sessiz parçalayıp kısmi yazma yok.
Önizleme VM scope token'ı, güncel üyeler, affected kimlik ve eski görev imzalarına bağlı; Uygula öncesi tekrar karşılaştır. Üyelik/görev/target değişirse yeni önizleme istenir. Tek save/state revision atomik tüm düzeltme; başka UID/home modalı uygulayamaz. Başlamış pending işlemde Kapat iptal değildir.

### Kontrol edilecek davranışlar

- İnaktif kişi uyarısı gelecekteki sırada da görünür; aktif/kişisel/done görev gereksiz uyarı almaz.
- Toplu onarım geçmişi ve sağlam görevleri korur,100 sınırında tek revision;101 açık ret.
- Üyelik/ilgili görev değiştiyse eski preview uygulanamaz; iptal ve uyarı kendi başına yazmaz.
- Tek aktif üyede sıra kapatılabilir; elle onay olmadan otomatik atlama/assignment değiştirme yok.

## Görev ve fatura yerel alarmları

İlgili adımlar · [EV-28](../Modules/Tasks/base.md#ev-28), [EV-31](../Modules/Expenses/base.md#ev-31)

E07 ayrı hatırlatma ayar sayfası; Bugün zilinden bildirim merkezi varsa merkezin altındaki “Bu cihazdaki görev / fatura alarmları”, inbox yoksa doğrudan alarm ayarı. Varsayılan bu hesap+bu cihaz için kapalı; guest ayrı. “Bu hesap için bu cihazda hatırlat”, gerçek hazır/izin/hata/planlanan sayı ve iOS ayarlarına git. Sadece kullanıcının açma eylemi OS izni ister. Yerel UserNotifications köprüsü; yeni ücretli SDK yok.
Plan: açık/geçerli/gelecek tarihli kişisel görevler ve UID assignedTo veya claimedBy olan ortak işler. Tarihsiz/geçmiş/done/ilgisiz işler yok. Tekrarın yalnız mevcut next occurrence kaydı; hayali gelecek tekrarlar kurulmaz. Faturada actor=payer, paid/cancelled/draft false ve due gelecekte; Türkiye UTC+03 sabit10.00 vade ve bir gün önce; geçmiş alarmlar yığılmaz. Her iki tür birleşik tarih+benzersiz alan:id anahtarı sırası, en yakın60 istek.
Tamamlama/silme/ertele/claim/kuruma ödeme/iptal/scope veya yeni kayıt planı yeniler; izin reddi task/gider kaydını engellemez. UID/home generation değişince uygulamanın kendi bekleyen+teslim edilmiş alarm içeriği temizlenir; başka kanallar silinmez. Resume izin/plan yenilenir. Hesap görünürlük tercihi remote değişince cihaz anahtarı veya OS izni kendiliğinden açılmaz. Önceden kurulan alarm app arka plandayken gelebilir; kapalıyken başka cihazın değişikliğini anında alma/push garantisi yok.

### Kontrol edilecek davranışlar

- Başkasının sorumluluğunda/claim'inde olmayan ortak görev veya başkasının faturası alarm kurmaz.
- Tamamlanan görev/ödenen fatura alarmı kaldırılır; şablon veya boş taslak alarm değildir.
- Varsayılan kapalı, açık eylemle OS izni; red iş kaydını engellemez; başka cihaz tercihi yerel izni açmaz.
- Aynı anahtar çift bildirim üretmez;60 en yakın, UID/home kaybı eski içerik ve geç planı temizler.

## Tam kuruş ve bağımsız pay hesaplayıcı

İlgili adımlar · [EV-29](../Modules/Expenses/base.md#ev-29)

TRY tutar int kuruş, üst sınır9007199254740991. Dış boşluk trim; virgül veya nokta ile en fazla2 ondalık; binlik ayırıcı, işaret/üs/NaN/sonsuz ve üçüncü ondalık ret, sessiz yuvarlama yok. Total>0; özel kişi payı0 olabilir, negatif olamaz. Gruplanmış liste toplamında BigInt kullan; taşma/bozuk değer başarı sayılmaz. Eşit paylaşım div/mod, kalan kuruşlar ekranda gösterilen seçili katılımcı sırasının başından birer; özel paylar tam total, eksik/fazla/ilgisiz/tekrarlı kişi ret.
E08 ayrı Paylaşımı hesapla sayfası Masraflar/Evim aracından: gerçek aktif ev üyeleri mevcut sırada ilk seçili, toplam, eşit/özel seçimi, katılımcı seçimi ve özel paylar, Hesapla. Sonuç her kişinin adı/pay ve toplam; ekranda bunun kaydedilmiş gider/borç olmadığı açık. Girdi değişimi eski sonucu temizler; üyelik/sıra/ad değişimi sonucu geçersiz kılar. Yeni üye açık seçime sessiz eklenmez; ayrılan kişi seçilemez. UID/home kaybı sonuç/kişileri gizler.

### Kontrol edilecek davranışlar

- 100,00 TL Ali/Saner/Mert→33,34/33,33/33,33; toplam tam100,00.
- 900 TL için500/200/200 kabul;499/200/200 veya negatif/ilgisiz pay ret; sıfır pay mümkün.
- 1,234/1.234/1e3 ve binlik ayırıcı reddi; tutar sessiz yuvarlanmaz.
- E08 Hesapla/geri/scope değişimi gider/borç yazmaz; stale sonuç gösterilmez.

## Gider, borç koruması ve Masraflar ekranları

İlgili adımlar · [EV-30](../Screen/MasraflarScreen.md#ev-30), [EV-31](../Modules/Expenses/base.md#ev-31), [EV-33](../Modules/Expenses/base.md#ev-33), [EV-40](../Screen/MasraflarScreen.md#ev-40), [EV-42](../Screen/BugunScreen.md#ev-42), [EV-44](../Screen/MasraflarScreen.md#ev-44), [EV-46](../Modules/Expenses/base.md#ev-46)

D07 households/{home}/expenses/{id}. Domain30 alan: id, title, category, creator, payer, names, participants, shares, cumulative, total, split, paid, cancelled, draft, year, month, day, monthly, anchor, series, base, payments, history, opIds, revision, lastOp, approved, pending, reversing, locks; wire updatedAt server Timestamp, V2 ek schemaVersion2/paymentIDs (toplam33 wire alan). Alanları sıkı doğrula. id/creator/payer/series/base/lastOp String; names UID→ad snapshot; participants sıralı tekil aktif UID≤12; shares/approved/pending UID→int kuruş map; cumulative katılımcı sırasındaki int kuruş birikimli listesi; reversing UID→bekleyen geri alma talebi sayısı map, locks UID listesi, revision pozitif int, bool durumlar. split equal/custom. Kategoriler Market, Aidat, Elektrik, Su, Doğalgaz, İnternet, Diğer. Vade yoksa year/month/day0; varsa Türkiye2000…2100 geçerli gün, alarm anı UTC07.00; monthly anchor1…31, series kimliği ve base kaynak dönem bağı.
V1 payments gömülü8-alan ödeme map; V2 store'da boş, paymentIDs canonical bağlantıları; hydrate yalnız geçici. history olayları op, actor, kind, requestKey, paymentId, at integer client epoch-ms; sunucu zamanı updatedAt; mevcut olmayan tarih uydurulmaz. opIds tekil ve history'yle uyumlu, lastOp son sabit işlem ID; en çok500 ödeme/1000 history. Sınır ve Firestore belge boyutu aşımı açık hata, sessiz kesme yok.
Her verified güncel üye gider oluşturur; yalnız creator edit/iptal, owner istisnası yok. Payer aktif üye olmalı; katılımcı olmak zorunda değil. Yeni kişi eski paylara otomatik eklenmez. Creator=payer ise oluştururken paid seçebilir; başka payer'da ödenmemiş başlar, yalnız payer BillPaid verir. unpaid/draft/cancelled kişilere borç yüklemez. Paid old-participant ayrılmışsa creator güncel kişilerle düzeltmeden BillPaid yok. Creator da ayrıldıysa yetki başkasına geçmez, eski unpaid borç üretmez. Approved veya pending payment/reversal varken edit/iptal yasak; önce karşılıklı geri alma, sonra yeni doğru düzenleme. İptal tombstone/history; gider fiziksel delete yok.
Teknik households/{home}/finance/state: revision, expenseId, lastOp, counts UID→açık gider sayacı. Kişi remaining>0 veya pending reversal ise kilitli; bu kişiler varsa payer da alacak kilidi alır. Yeni işlem delta(nextLocked−oldLocked) sayaca atomik, negatif ret. Ayrılma/çıkarma yalnız hedef count0; kapanış bütün count0; yeni şema bilmeyen eski client da aşamaz. financeChecks/{expense}_{index}: expenseId, operation, index. Her işlem -2 yaşam döngüsü/yetki; ödeme ayrıca-1; create/edit/cancel/BillPaid max(eski, yeni katılımcı) indeks0…11 pay/counter kanıtları. Aynı transaction op zinciri ve son indeks zorunlu; tek uzun rules ifadesi yerine bağımsız bağlı doğrulamalar. Proof'lar sayaç veya ayrı iş kaydı sayılmaz.
E09 Masraflar: gerçek borç/alacak özeti, Yeni masraf ana eylemi/Paylaşımı hesapla ikincil; kompakt tutar/durum/vade kartları; Şablonlar ve tek Kayıtlar bölümü. Ödeme/Düzeltme görünümü ayrı seçim, Kişi/Durum ayrı etiketli alt seçimler; kaba çift Tümü chip yok. E10 açıklama/kategori/tutar/ödeyen/katılımcı/eşit-özel/vade/aylık/Payları hesapla→Kaydet; önizleme parayı yazmaz. E11 özet tutar/durum→Belge kartı→kişi/vade→pay/kalan-bekleyen→taraf işlemleri→gerçek geçmiş. Başlıklar belirgin, uzun tutar sarar; kuruma ödeme ve üye ödemesi ayrı açıklanır.

**Kesin finans alan tipleri:** title trim1…500; category/split sınırlı String; id/creator/payer/series/base/lastOp String; names Map<String, String>; participants List<String>; shares/approved/pending Map<String, int> kuruş; cumulative List<int> (shares değerlerinin participants sırasındaki birikimli toplamı); reversing Map<String, int> bekleyen geri alma sayısı; locks List<String>; total/revision/year/month/day/anchor int; paid/cancelled/draft/monthly bool; payments Map<String, ödeme>; history List<olay>; opIds List<String>. V2 wire paymentIDs List<String>, schemaVersion int=2. Cumulative sonu total, opIds birebir history uzunluğu ve tekil, lastOp history son op; para projeksiyonları canonical ledger ile aynı olmalı. Draft total0, paid=false, participants/shares boş; draft olmayan total>0 ve dağıtım tamdır. Creator kendi payına borç ödeme bildirimi oluşturmaz; borçlu payer dışında kalan katılımcıdır.
**CRUD yaşam döngüsü:** Oluşturma/güncelleme/kuruma ödeme/iptal işlemleri expectedRevision ve sabit operationId ile yürütülür. Finans işlem geçmişi eklemelidir, silerek mutabakat değiştirilmez. Hard delete yerine cancelled=true ve gerekçeyi açıklayan gerçek olay vardır. Gider değişikliği eski ve yeni kilit kümelerini birlikte doğrular; eksik proof/yanlış lastOp/yanlış sayaç bütün transaction'ı reddeder.

### Kontrol edilecek davranışlar

- Ödenmemiş fatura borç değildir; payer BillPaid sonrası başkalarının payı borç, kendi payı kendine borç değil.
- Creator dışında owner bile edit/iptal yapamaz; bekleyen/onaylı ödeme veya correction kilidi atlanamaz.
- Borç/alacak ilgili kişiyi ayrılmadan korur; ilgisiz kişinin borcu hedefi kilitlemez, açık finans ev kapanışını engeller.
- Expense+proof+state eksik/forged paketinin tamamı ret; stale revision yeni tutarı ezmez.
- E09/10/11 gerçek veri/hata/boş/pending ve320/2x çalışır; ilk yüklemede sahte0 bakiye yok.

## Canonical ödeme ve karşılıklı düzeltme

İlgili adımlar · [EV-31](../Modules/Expenses/base.md#ev-31), [EV-39](../Modules/Expenses/base.md#ev-39), [EV-44](../Screen/MasraflarScreen.md#ev-44)

D13 households/{home}/expenses/{expense}/financePayments/{paymentID}: tam5 envelope alanı homeID, expenseID, payment, correctionID, sourceRevision. payment tam8 alan:id, debtor, creditor, amount int>0, status pending/approved/rejected/withdrawn/reversed, reversal none/pending/rejected/accepted, requester boş String veya tarafUID, revision int≥0. correctionID yoksa boş; sourceRevision gider revision. Yeni bildirim pending/reversal none; miktar/taraf değişmez. Yeni gider V2 boş paymentIDs ile doğar, var olmayan canonical bağ yasak.
Kalan=pay−approved; bildirilebilir=kalan−pending. Sadece debtor bildirir/withdraw; sadece creditor approve/reject. Bekleyen tutar bakiye azaltmaz, rezervi tüketir. Aynı paymentID ve aynı anlamlı istek idempotent; farklı parametre ret. Karar beklenen payment revision ve aynı gider/op ile; final ödeme tekrar onaylanmaz. Aynı30 TL kalan için iki20 TL bildirimi toplam40 rezerv oluşturamaz.
D14 .../paymentCorrections/{requestOperationID} tam13 alan:id, homeID, expenseID, paymentID, requester, counterparty, status pending/accepted/rejected, revision1pending/2terminal, createdAt client-ms, decidedAt nullable client-ms, decisionOp nullableString, sourceRevision int, legacy bool. Ödeme tarafı approved için geri alma ister; yalnız karşı taraf kabul/ret. Tek pending; yeni talep ayrı ID, rejected eskiyi ezmez. Payment correctionID güncel talebi gösterir; eski talep kararı yenisine uygulanmaz. Kabulde payment reversed/reversal accepted ve borç geri gelir; ret approved bakiye korur. İstenen düzeltme tutarı doğrudan değiştirmez; geri alma kabulünden sonra yeni doğru ödeme bildirimi yapılır. Talep/tarihçe fiziksel silinmez.
Canonical payment/correction, gider projeksiyon/guard/proof ve olay bildirimi aynı transaction. Giderin payments map'i V2 depoda boş; UI hydrate tek canonical kaynaktan. Collection-group financePayments/paymentCorrections homeID zorunlu, borçlu/alacaklı veya requester/counterparty ve status gerçek filtreleri; aynı ev üyeleri okur ama yalnız taraflar karar verir. EV-40 ve EV-44 kapsamında Kayıtlar bölümü tek başlık, ayrı kişi/durum selector ve cursor sayfalama; E11 seçili giderde tam saklanan history, global filtre yüzünden eksik görünmez.

**Ödeme geçiş tablosu:** oluştur: debtor→pending; approve: creditor, pending→approved; reject: creditor, pending→rejected; withdraw: debtor, pending→withdrawn. requestReversal: iki taraftan biri, yalnız approved ve yeni correctionID; acceptReversal/rejectReversal: yalnız o talebin counterparty'si. Kabul approved→reversed; ret approved kalır. Sonlanmış ödeme bilgisi değiştirilmez; yeni bildirim ayrı kimliktir. Yeni bildirimlerin toplam rezervi kalan borcu aşamaz. Aynı requestKey ile yinelenen opId tekrar bakiye değiştirmez; aynı opId ile farklı kind/payload hata verir.

**Bileşik sorgu indeksleri:** Aşağıdaki her satır COLLECTION_GROUP, alanlar ASCENDING:

- financePayments: homeID, payment.status.
- financePayments: homeID, payment.debtor.
- financePayments: homeID, payment.creditor.
- financePayments: homeID, payment.debtor, payment.status.
- financePayments: homeID, payment.creditor, payment.status.
- paymentCorrections: homeID, status.
- paymentCorrections: homeID, requester.
- paymentCorrections: homeID, counterparty.
- paymentCorrections: homeID, requester, status.
- paymentCorrections: homeID, counterparty, status.

Ek tek-koleksiyon sorguları: taskCompletions completedAt azalan limit100 ve taskId eşitlik; notifications createdAt azalan limit50/cursor; adminTransfers createdAt azalan limit50; archive authorizedReaderUID eşitlik; expenseReceipts status==ready limit≤500. Kombine filtre eklenirse gerekli indeks de sözleşme/indeks dosyasında tanımlanır; sorgu hata verince filtreyi istemcide gizlice kaldırma.

### Kontrol edilecek davranışlar

- Pending ödeme rezervdir; onay bakiye bir kez azaltır; reject/withdraw rezervi bırakır, bakiye değişmez.
- İlgisiz kişi veya owner taraf değilse karar veremez; requester kendi correction'ını kabul edemez.
- Karşılıklı kabul eski borcu geri getirir; yeni doğru bildirim ayrı ödeme, tüm geçmiş korunur.
- Paralel20+20/30borç tek20 rezerv; aynı karar tekrarında canonical/projeksiyon/counter iki kez değişmez.
- V2 tek canonical kaynak; global home filtresiz sorgu ve eski correction kararının yeni isteğe uygulanması ret.

## Eski finansı koruyan sürümlü geçiş

İlgili adımlar · [EV-39](../Modules/Expenses/base.md#ev-39)

V1: schemaVersion yok,30domain+updatedAt, payments map tek canonical. V2: schemaVersion2, paymentIDs ve payments={} + diğer alanlar aynı. Yeni gider doğrudanV2; eski kayıt yüklenince gizlice göç ettirilmez. Gider başına lazy açık hazırlama/güvenli yeni finans işleminden önce kontrollü geçiş; UI eski/yeni karışık okuyabilir, her gider yalnız bir para kaynağıyla hesaplanır. Eski gider/payment/op/series/dönem kimlikleri değişmez.
Teknik financeLegacy/{expense}/versions/{revision}: orijinalV1 wire tam immutable. financeMigrations/{expense}: version2, phase copying/active/aborted, sourceRevision, paymentIDs sıralı eski map keys, cursor, lastRequests map. Init archive+copying marker atomik, aynı source revision; copying'de eski finans yazısı bloke, borç/guard veV1 okuma aynı. PaymentIDs'nin tam/tekil kümesi sunucuda kanıtlanır.
Adımlar önce her payment birebir stage copy, sonra bütün eski history sırayla: requestReversal ayrı correctionID=event.op, accept/reject en son ilgili request'i kapatır. Her cursor+1 yalnız o ödeme/history adımının bağlı yazılarıyla atomik, lastRequests yalnız o payment key'i değişir. Eksik/bozuk geçmiş uydurulmaz, açık hata kaynak korunur. createdAt eski client olay zamanıdır, yeni server tarih gibi gösterilmez; legacy=true.
Cursor==paymentIDs.length+history.length ve bütün stage kanıtı bitince marker active + gider schemaVersion2/paymentIDs/payments={} atomik. Diğer domain alanları/revision/history/opIds/updatedAt korunur. Stage sourceRevision/nesil eşleşmeden canonical okunmaz. Yarım kaldığında aynı cursor'dan retry/resume; güncel başka üye devam edebilir. copying→aborted V1 kaynak değişmeden açılır; yeniden başlatma güncelV1 revision immutable arşivinden. Active'den eskiV1 snapshot'ı geri yazma yok; stage ve eski arşiv kullanıcıya para kopyası gibi sunulmaz.
Eski istemci copying/active ve billTemplate varlığını atlayamaz. Firebase işlem limitleri için V1 doğrulaması değişmeyen yolunda, V2 ödeme proof ve canonical izinleri ayrı yazı kurallarında aynı işlem bağını denetler; kontrolleri kaldırıp limit çözülmüş sayma.

### Kontrol edilecek davranışlar

- Yarım geçiş aktif para sayılmaz; aynı göç tekrarında double borç/canonical duplicate yok.
- Init ve hercursor kanıtı zorunlu; atlanan/uydurulan ödeme veya erken active backend ret.
- Abort kaynakV1'i ve guard'ı korur; restart yeni source revision'dan, eski immutable arşiv kalır.
- ActiveV2 eski snapshot'a dönemez; eski gider/payment/op/series/dönem ID ve mevcut geçmiş aynı.
- 500 payment/1000 history tek dev batch değil küçük adımlar; gerçek erişim/ifade sınırlarıyla doğrulanır.

## Bağımsız aylık fatura şablonları

İlgili adımlar · [EV-31](../Modules/Expenses/base.md#ev-31), [EV-39](../Modules/Expenses/base.md#ev-39)

D15 households/{home}/billTemplates/{seriesID}, tam12 alan:id, creator, payer, title, category, anchor, active, revision, lastOp, lastYear, lastMonth, sourceID. İlgili String alanlar güvenli ID/trimtitle1…500; anchor1…31, active bool, revision>0, lastYear2000…2100, lastMonth1…12. Şablon tutar/pay/borç içermez. Aynı eski seriesID/sourceID korunur. Yalnız creator title/category/payer/anchor/active düzenler; owner ayrıcalığı yok. Payer güncel aktif üye olmalı; eski payer ayrıldıysa yeni dönem hazırlamadan düzeltme gerekir.
Detaydaki Sonraki ayı hazırla her çağrıda o giderin sonraki ayını hedefler; aynı eski giderden tekrar aynı dönemi açar. Şablon kartındaki Sonraki ayı boş hazırla son hazırlanmış dönemin sonraki ayı; ileri bağlantı tek yönlü. Yeni gider ID series_year_month deterministic; aynı dönem iki cihazda tek kayıt. Yeni ay total0/draft=true/paid=false; kullanıcı tutar/kişi girmeden borç/alarm yok.31 Ocak→28/29Şubat→31 Mart, orijinalanchor31 korunur.
Şablon durdurma/düzenleme eski dönem başlık/tutar/pay/vade/borcunu ve gerçek gider alarmını değiştirmez. Durdurulmuş şablonu eskiV1 monthly alanından dönem hazırlayarak aşma ret. Devam açık kullanıcı eylemi. E09 şablon kartları sakin başlık/kategori/vade/durum, Düzenle-durdur ve Sonraki ay; ayrıntı E11 kaynak giderden açılır, ayrı ekran diye sayılmaz.

### Kontrol edilecek davranışlar

- Aynı series/yıl/ay tek gider; yeni ay eski tutarı kopyalamaz, total0draft/borçsuz.
- 31anchor Şubat clamp sonrası Mart31 geri gelir; dönem kimliği stable.
- Şablon stop/edit geçmiş gider veya onun alarmını değiştirmez; aktif olmayan şablon eski client ile aşılamaz.
- Payer ayrılmışsa yeni dönem ret; creator dışı owner bile şablon edit yapamaz.

## Alıcıya özel bildirim merkezi ve tercihler

İlgili adımlar · [EV-36](../Modules/Notifications/base.md#ev-36), [EV-37](../Screen/HesabimScreen.md#ev-37), [EV-40](../Screen/MasraflarScreen.md#ev-40)

D09 users/{uid}/notificationPreferences/current:uid, schemaVersion1, revision pozitif int, inAppEnabled/taskChanges/payments/invitations bool, updatedAt serverTimestamp. Eksik belge tümü true varsayılan okunur, otomatik yaratılmaz; bozuk belge hata. Yalnız verified sahibi read ve transaction revision+1 update. Tercih olay üretimini silmez, merkezde kategori görünürlüğüdür; tekrar açınca saklanan olay görünür. invitations etiketi Ev yönetimi hareketleri davet+deviri içerir. OS izin/cihaz alarm anahtarı burada yok.
D10 users/{recipient}/notifications/{id}:id, recipientUID, homeID, type, sourceID, sourceRevision, actorUID, createdAt, readAt, hiddenAt. createdAt sunucu request.time; readAt/hiddenAt başlangıçnull, yalnız alıcı metadata değiştirir. Kimlik type:homeID.length:homeID:sourceID:sourceRevision; path alıcısı kimliğin kapsamıdır. İçerik/kaynak/actor/type immutable, fiziksel delete yok, gizle/geri göster. Başlık/kişisel serbest mesaj saklanmaz, güvenli Türkçe metin type'dan türetilir. createdAt desc cursor/50 sayfalama; gizlenenler filtreyle geri bulunur.
Type listesi:taskAssigned/taskClaimed/taskCompleted, payment_report/payment_approve/payment_reject/payment_withdraw/payment_requestReversal/payment_acceptReversal/payment_rejectReversal, invitationAccepted, adminTransfer_pending/adminTransfer_accepted/adminTransfer_rejected/adminTransfer_cancelled. TaskAssigned yeni/changed assignee actor dışındaki aktif kişiye; TaskClaimed boş→actor claim'de eski sorumlu actor dışındaysa ona; TaskCompleted gerçek completion'da eski sorumluya actor farklıysa. Ödeme eylemi yalnız actor dışındaki karşı tarafa, sourceID=giderID/sourceRevision=giderrevision. Davet kabulünde güncel davet sahibi yöneticiye, sourceID=davetID/revision1; token UI/loga yazılmaz. Devir alıcıları (EV-38)'de. Kendisine veya ayrılmış kişiye olay yok, broadcast yok; normal görev en çok2 ilgili olay, finans/join1. Toplu onarımda aynıtype/alıcı tek olay, ilk değişen görev source; metin tüm işlerin tamamlandığını/adet iddiasını söylemez.
Bildirim kaynak task/finance/invite/transfer ile aynı batch/transaction, rules get/getAfter geçişi+alıcı+revision+actor doğrular. Aynı olay duplicatecreate yok; eski kayıtlar backfill edilmez. Alıcı read/metadata dışında sender başkasının inbox'unu okuyamaz. Kaynağı açarken güncel server üyelik/home/UID/verified tekrar kontrol; eski ev bildirimi genel erişim yok etiketiyle kalabilir ama eski özel kayıt açılmaz.
E13 Bugün rozetli zil ve Hesabım tercih grubundaki görünür Bildirimler satırından aynı sayfa. Önce gerçek olay listesi/okundu/gizle/ilgili kaydı aç/sayfalama; sonra görünürlük anahtarları ve en altta yerel cihaz alarm ayarı linki. Bildirime basmak karar/ödeme onayı vermez. Silinmiş task olayı yetkili history'ye; ödeme güncel gider detayına; davet Evim'e; devir aynı source talebe gider. UID/home kaybı açık kaynak sayfasını gizler.

### Kontrol edilecek davranışlar

- Gerçek source geçişi olmayan bildirim create/forged actor/alıcı/type/server tarih ret.
- Mert Saner görevini üstlenince Saner görür, Ali ilgisizse görmez; aynı olay tek kayıt.
- Yalnız alıcı okur/okundu-gizli-geri göster yapar; içeriği değiştiremez/fiziksel silemez.
- Tercih hesapla kalıcı; kategori kapatmak olayı veya OS alarm tercihini silmez/açmaz.
- Eski ev bildirimi kaynak erişimi vermez, link ödeme onayı değildir; liste ayarlardan önce gelir.

## Karşılıklı yönetici devri

İlgili adımlar · [EV-38](../Modules/Household/authz.md#ev-38)

D11 households/{home}/adminTransfers/{uuid} tam10 alan:id, homeID, fromUID, toUID, targetMembershipKey, status, revision, createdAt, decidedAt, decidedBy. id/yeni işlemUUID; membershipKey hedefin current.inviteID'si (kurucuda boş), yeni erişim yetkisi değildir. pending revision1/createdAt server/decidedAt-By null; accepted/rejected/cancelled revision2/decidedAt server/decidedBy gerçek actor. Terminal immutable/delete ret.
Teklif yalnız güncel owner'dan başka aktif üyeye; home.adminTransferId teknikpointer tek pending, talep create+pointer atomik. Kabul yalnız aynı hedef/aynı üyelik nesli: pending→accepted + home.ownerID=target + adminEpoch=requestID + pointer=null aynı transaction. memberIDs/üyelik/profil/finans aynı; eski owner normal üye kalır. Ret yalnız target, iptal yalnız halen owner sender; ikisi pointer temizler, owner/epoch değişmez. Aynı karar istemci idempotent read, yeni mutation değil. Target ayrılıp tekrar katılmışsa üyelik key farklı→eski talep kabul/ret ret; owner iptal edebilir. Ev kapalıysa aktif işlem yok, kayıtlar kalır.
Epoch eksik eskiev/davet boş varsayılan; yeni invite.ownerEpoch=güncel adminEpoch. Devir sonrası önceki dönem daveti kalıcı geçersiz, eski owner geri gelse canlanmaz. Başka hedef için mevcut teklif iptali şart. Hedef ayrıldıysa otomatik sahte terminal geçmiş yaratma, geçersiz pending açıklaması.
E14 Evim → Ev ayarları → Yönetici devri: güncel yönetici, kısa açıklama, aktif hedef seç/teklif, pending kart, role göre Kabul/Reddet/İptal, açık karar onayı, son50 terminalcreatedAt desc. Bildirim sourceID son50 dışında olsa ilgili talep serverget ile ayrıca odaklanır, farklı pending karıştırılmaz. Bildirimtype pending hedefe; accepted/rejected sender'a; cancelled aktif hedefe aynı transaction. Açık rol/epoch değişiminde eski davet listesi temizlenip yeniden yüklenir. Finans borcu devir engeli değildir; devir borcu/üyeliği ortadan kaldırmaz.

### Kontrol edilecek davranışlar

- Teklifte owner değişmez; kabulde request+owner+epoch+pointer tek atomik sonuç.
- İptal-kabul yarışında iki cihaz aynı tek sonuç/tek manager görür; üye listesi/finans byte değerleri aynı.
- Ayrılıp geri gelmiş hedefe eski teklif veya eski karar tekrar uygulanamaz.
- Ali→Saner→Ali devrinde eski dönem davetleri canlanmaz; bildirim yalnız ilgili talebi açar.
- Owner rolü eski kişide kalmaz; borç devirle silinmez, ayrılma guard'ı hâlâ uygulanır.

## Son üyeye salt okunur ev arşivi

İlgili adımlar · [EV-16](../Modules/Household/base.md#ev-16), [EV-41](../Modules/Household/authz.md#ev-41)

D12 householdArchives/{home}: tam8 alan homeID, name, archivedBy, authorizedReaderUID, reason String; schemaVersion1 int, createdAt/archivedAt Timestamp. reason=lastMember; ID=homeID, source name/createdAt snapshot; archivedBy=authorizedReaderUID=o anki auth UID. Immutable, delete/update yok. Önceden kapanmış eve otomatik arşiv hakkı yaratılmaz.
Archive online transaction: varsa aynı actor'un arşivini idempotent oku; yoksa active home/current/finance/state oku. Actor owner ve memberIDs tek başına, current home aynı, bütün finance counts0 şart. Home.deletedAt=request.time + currentmembership silme + arşiv create aynı transaction, rules iki yönlü doğrular. Eksik finance/state eski evde0, bozuk state 0 sayılamaz. Kaynak task/shopping/expense/history/template/payments/corrections/transfers/member profili taşınmaz/silinmez; son üye profili korunur. Normal ayrılmış eski üyeye arşiv erişimi açılmaz.
Read verifiedreader ve gerçek source closed/kapanış zamanı eşleşmesiyle: home, members, tasks, taskCompletions, shopping, expenses, financePayments/paymentCorrections, billTemplates, adminTransfers ve tekil gider belgesi. Genelrecursive teknik financeChecks/migrations/legacy/kullanıcı bildirimleri açılmaz. Kaynaklara closed home yazısı herkes için ret; arşiv okuyucu da edit/pay/claim/reopen yapamaz. Arşiv sorgusu authorizedReaderUID=authuid filtresiyle.
E15 Hesabım→Ev arşivleri, aktifev yokken de erişilir. Sayfa arşiv seçimi→aynı amaçta salt okunur kategori/görev/geçmiş/alışveriş/gider+canonical ödeme/düzeltme/şablon/devir listeleri, boş/hata/retry. Başka işlem sayfasına işlem yapacak route yok; mevcut belge viewer salt okunur kullanılabilir. Kaynak yoksa gerçek boş açıklama, silinmiş eski kaydı geri getirme yok. Arşiv kapanış onayı açıkça salt okunur, geri dönüşsüz ve son üyeye hak açıklaması taşır; Vazgeç yazmaz.

### Kontrol edilecek davranışlar

- Borç/alacak/pending/correction varken veya birdençok üyede son üye arşivi ret; iptal yazmaz.
- Homeclose+membership delete+archive create atomik; eksikparça/uydurulmuş reader ret; tekrar tek grant.
- Yalnız son kapatan erişir; eski ayrılan/başka UID ve önceden kapanmış grantsiz ev read ret.
- Kaynak kimlik/geçmiş aynı, bütün kapalı ev write ret; E15 yalnız okur, yeniden aç/paylaş/dışaaktar yok.

## Fiş, fatura, belge ve dokunmatik inceleme

İlgili adımlar · [EV-45](../Modules/Expenses/authz.md#ev-45), [EV-46](../Modules/Expenses/base.md#ev-46), [EV-47](../Modules/Expenses/base.md#ev-47), [EV-48](../Screen/MasraflarScreen.md#ev-48)

D16 households/{home}/expenseReceipts/{expense}: tam11 alan schemaVersion1, homeID, expenseID, creatorUID, uploadID, path, contentType, status, size, createdAt, updatedAt; String kimlikler, UUID uploadID, int size1…1048576, sunucu Timestamp. Path=receipts/{home}/{expense}/{uploadID}/image sabit nesne adı; PDF için de aynı, image adını yeni yola taşıma. contentType image/jpeg, image/png, application/pdf. Tek ek, pending→ready veya pending/ready→deleting→metadata silinmiş; diğer alan immutable. Eksik metadata belge eklenmemiş, eski görsel aynı; legacy/malformed hata boş sayılmaz.
Yalnız gider creator aktif, doğrulanmış üye iken ekle/kaldır, owner ayrıcalığı yok; aktif, doğrulanmış üyeler ve gerçek arşiv grant sahibi tekil okur. Arşivde yazı yok. Kaynak gider/para/history hiçbir ek işleminde değişmez. UID/home scope her async seçim/upload/download/viewer aşamasında sabit. Eski uploadID yeni belgeye dokunamaz, overwrite yok.
Teknik receiptQuota/global:uploads int≤500, bytes int≤524288000, lastHome, lastExpense, lastUpload, updatedAt. Rezervasyon metadata+quota artışı atomik; asla azalmaz. Toplam proje ömür boyu yükleme bütçesi, Google aylık kotası/depolanan alan veya sert fatura limiti değil; yarım rezervasyon da harcar, silme iade etmez. Konum Iowa/us-central1 Standard ve Firestore Frankfurt ayrı; aktif faturalandırma/CloudStorage kullanıcı kurulumudur,0 ücret garantisi yok.
İki servis atomik değil: metadata rezervasyonu→SDK upload ACK+metadata eşleşmesi→ready. Delete onay→deleting marker→dosya delete ACK/404→metadata delete. Yarım iş Yenile/Tamamla veya açık kaldır ile toparlanır; timeout/late sonucu başarı sayılmaz. Dosya fiziksel kaldıysa backend bunun silindiğini kanıtlayamaz, olası yetim özel nesneler/kota sınırı açıklanır; keyfi data-loss cleanup yok.
Picker yalnız kullanıcıyla Fotoğraflardan veya Dosyalardan. Fotoğraf JPEG/PNG en çok 1600×3000/kalite75, son baytlar katı boyut/header+gerçek görsel codec; dosyadan JPEG/PNG/PDF baytları değiştirilmez. PDF header+yerel PDFKit parse, şifresiz 1…20 sayfa; bozuk/şifreli/>20 sayfa/>1 MiB/yanıltıcı uzantı reddi. Dosya adı/yerel yol/ayrıştırılmış EXIF backend'e kaydedilmez; tüm EXIF silindi garantisi yok. PublicURL/getDownloadURL/harici web görüntüleyici/paylaşma yok; authenticated getData ve sınırlı oturum belleği. Eski yetkiliyken alınmış dosya/token uzaktan geri çağrılır denmez. MIME backend beyanı gerçek PDF semantiğini kanıtlamaz; yerel parser+viewer hatası gerekir.
Görünür UI: E11 tutar/durum özetinin hemen altında tek Belge kartı (soft zemin veya ince accent kenar, belge simgesi/Belge başlığı/kısa açıklama); boşta Belge ekle, ready Belgeyi görüntüle, pending gerçek durum+yenile. Creator için üç nokta→tek sade kart zeminli popup,16 px köşe/18 px ince çöp simgesi/15 px normal metin/48 px dokunma satırı/hafif gölge; renkli iç kutu/kalın kırmızı blok yok. Kaldır→alttan CupertinoActionSheet korunan masraf/geçmiş ve harcanmış bütçe açıklaması, kırmızı Belgeyi kaldır, ayrı Vazgeç. E10 yalnız yeni giderde “Kaydettikten sonra belge ekle” varsayılan kapalı geçici form tercihi; başarılı server ACK→ayrıntı→kaynak picker bir kez. Seçim iptali gideri geri almaz/kopyalamaz.
E09 küçük belge işareti yalnız gerçek ready ID. Tek expenseReceipts where status==ready limit500 metadata aboneliği; her build veya her gider için ayrı sorgu yok, otomatik görsel indirme yok. Firestore list yalnız aktif, doğrulanmış üye + ready + limit1…500; arşiv koleksiyon listesi kapalı, tekil get açık grant uyarınca. Bilinmeyen/error simge yok demek kesin belge yok değil.
Viewer mevcut ekin durumudur, yeni öğretmen ekranı diye sayılmaz. Resim tam ekran pinch1…6x/pan, çift dokunma 3x/normal, Görseli sığdır; decode belleği 1600×3000 fit ile sınırla. PDF iOS PDFKit UIView bytes bellekten, çok sayfa kaydır/pinch; başarısızlık açıklanır. Scope kaybında viewer temizlenir/native view dispose/ImageCache evict; uygulama diske indirme/webURL yok.

**Platform sözleşmesi:** Flutter data adaptörü platform kanalıyla yalnız belge baytlarını, MIME türünü ve doğrulama/görüntüleme isteğini iletir. iOS PDFKit şifre/sayfa/parse denetimini ve yerel görünümü sağlar; domain veya widget Firebase erişmez. Kullanıcıya Fotoğraf Arşivi izin açıklaması Türkçe gösterilir. Desteklenmeyen platformda açık kullanılabilirlik hatası, başarısız parse'da yeniden seçme sunulur. Uygulama özel belgeyi genel indirme bağlantısına dönüştürmez.

### Kontrol edilecek davranışlar

- Her masrafa tek1 MiB JPEG/PNG/PDF, PDF en çok20 şifresiz sayfa; iptal/dosya okuma hatası uzakta ek oluşturmaz.
- Creator ekler/kaldırır, diğer üyeler okur, arşivreadonly; başkaev/anonim/unverified/oldnonce/overwrite ret.
- Rezervasyonlar 500/500MiB sınırında atomik; silme kotayıazaltmaz; ana expense/borç/history aynıdır.
- Ready yalnızuploadACK sonrası; pending/delete yarım hatası gerçek retry ile toparlanır; geç scope yeni UID'ye yazmaz.
- Belge kartı özetin altında, ready simge tek metadata query; görseller yalnız basınca indirilir, form ACK öncesi picker açılmaz.
- Resim pinch/pan/3x/normal/sığdır ve PDF çok sayfa kaydır/zoom gerçek telefonda çalışır; kaldır iptali hiçbir şey silmez.

## Bütünlük, PDD izi ve teslim kabulü

İlgili adımlar · [EV-10](../Modules/Core/base.md#ev-10)

Her P-EV ve özgün AC için kaynak dosyası, test, komut, ortam, sonuç ve eksik alanlarını taşıyan izlenebilirlik kaydı tut. D01…16 ve E01…15 envanterindeki işlevleri gerçek backend ve mobil arayüzle doğrula. Teknik state/proof/cache veya aynı ekranın varyantları bağımsız veri yapısı/ekran sayılmaz.
[Üretim sırasını](../README.md) takip et. Her adımda kullanılan prompt kimliğini, sürümü, tarihi, modeli, değişikliği ve gözlenen sonucu kaydet. SDK, imza veya Firebase erişimi engelini ürün kararından ayır.
Bilinen ürün sınırları korunur:kişisel veri cihazdadır; history eksikleri uydurulmaz; uzaktan push yok; PDF/native alarmlar iOS; OCR yok. Gerçek telefonda görev alarmı/fatura 10.00 ve PDF pinch, gerçek iki oturum yarışı widget taklidiyle tamamlandı sayılmaz. Ana ev/gerçek finans verisi yerine ayrı sentetik ortam kullanılır. Son teslimde prompt→kaynak→test izi, kurulum,16 anlamlı yol/15 amaç raporu ve eksikler yer alır.

### Kontrol edilecek davranışlar

- flutter analyze/test sonucu bu üretim koşusundan; eksik backend/OS veya başarısız test geçmiş gibi işaretlenmez.
- 16 iş varlığı/15 kullanıcı amacı gerçek çalışır; Auth alanı/proof/cache/dialog sayımı ile sayı şişirilmez.
- Geliştirme analiz belgeleri, sıralı promptlar ve kaynak/test izi üzerinden takip edilebilir; ek ürün kararları ve değişiklikler açık kaydedilir.
- Yetkisiz çapraz ev/UID, çift para, tekrar çoğalması veya arşiv yazısı kabul edilmez; başarısız veya bekleyen kontrol normal teslimde geçmiş gösterilmez.
- Gerçek cihaz/iki oturum/PDF/OS kabulleri gerçek sonuçla ayrı, release ana ekrandan açılır; öğretmenin final onayı iddia edilmez.


## Önizleme İncelemesi Sonrası Eklenen Hata Önleme Kısıtları

Bu beş madde sonradan yapılan önizleme denetimiyle eklendi. Geçmiş P-EV yürütme kayıtlarına dahil değildir. Uygulama veya test sonucu bildirmez.

- Kişisel (`personal: true`) olarak oluşturulan görevler yalnızca ekleyen kullanıcının kendi listesinde görünür; diğer ev arkadaşlarının listesine ve sorgularına düşmez.
- Görev tamamlandıktan (`done: true`) sonra "Üstlenmeyi bırak" eylemi gizlenir veya pasif (`disabled`) olur.
- Sil ve Düzenle aksiyonlarına yalnızca detay ekranı içinden değil, liste satırı üzerinden de doğrudan ulaşılır.
- Alışveriş listesinde aynı isimde (büyük/küçük harf ve baştaki/sondaki boşluklardan bağımsız) henüz alınmamış aktif bir ürün ikinci kez eklenemez; kullanıcıya açık uyarı gösterilir.
- "Alındı" olarak işaretlenen alışveriş kaleminde düzenleme kapalıdır (`disabled`); değişiklik için önce "Alındı" işareti kaldırılmalıdır.
