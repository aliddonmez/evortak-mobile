# EvOrtak — Flutter teknik mimarisi

Sürüm: 1.1 · 20 Aralık 2026 · Mevcut Flutter uygulamasının başlangıçtan itibaren geriye dönük teknik sözleşmesi. Gerçek geliştirme geçmişi DEV-001…009 kayıtlarında korunur.

## Amaç ve mimari karar

Sade MVVM + Repository ve ChangeNotifier kullanılır. Görev, alışveriş ve hesap sorumlulukları ayrıdır. View geçici form ve sunum; ViewModel işlem/durum koordinasyonu; domain saf kural/model; repository veri erişimidir. Bağımlılıkları başlangıç bağlar. Swift görünümü/davranışı kaynak referansıdır; teslim edilen uygulama Flutter/Dart'tır. Öğretmen örneğinin birleşik SchoolRepository, Material3/indigo ve bellek içi depolama tercihleri proje mimarisine aktarılmaz.

## Başlangıçtan geliştirme fazları

| Faz | Mimari çıktı | Bağımlılık / gerçek geçmiş |
|---|---|---|
| F-01 Proje temeli | Paket/platform kimliği, katmanlar ve iki kişisel sekme | EV-00; DEV-001 |
| F-02 Model/domain | HomeTask/TaskTiming/ShoppingItem; tekrar, aktör ve dönüşüm saf kuralları | EV-02; DEV-001/003 |
| F-03 Kişisel veri | RecordRepository, JSON v1, RecordViewModel ve görev/ürün VM | EV-03.1 + EV-04/05; DEV-001 |
| F-04 Arayüz | Kişisel liste/editörler; Swift stil, menü, hata/iptal | EV-04/05/06; DEV-001…005 |
| F-05 SDK hazırlığı | Ayrı Flutter Firebase iOS yapılandırması, Core başlangıcı, fallback | EV-07 + EV-01.2; DEV-006…008 |
| F-06 Hesap | Auth adaptörü/VM/form, e-posta geçmişi, UID workspace ve route yenileme | EV-08 + EV-03.2; DEV-009 |
| F-07 Kabul | Birim/widget/dosya + ayrı native/canlı sınırları | EV-10; gerçek DEV sonuçları |

Bu fazlar bugünkü geriye dönük anlatımdır. İlk görev/alışveriş sürümü Firebase'e bağlı değildi; güncel main SDK başlangıcını içerir. Hesap sonradan eklendi diye ilk aşamada varmış gibi yazılmaz.

## Klasör ve bağımlılık yönü

| Konum | Sorumluluk | Yasak bağımlılık / sınır |
|---|---|---|
| lib/features/*/presentation | UI, form, modal, görünürlük tetikleri | Dosya/SDK yolu ve iş kuralının ikinci kopyası yok |
| lib/features/*/application | ChangeNotifier VM, işlem kilidi ve hata | Widget'a veya somut storage yoluna bağımlı değil |
| lib/features/*/domain | Model, validasyon, TaskRules | Firebase, dosya, widget bağımlılığı yok |
| lib/core/data | RecordRepository ve JSON uygulaması; Firebase runtime adaptörü | Veri erişimini sunumdan ayırır |
| lib/core/application | Ortak RecordViewModel load/change durumu | Repository sözleşmesi kullanır |
| lib/core/presentation | RecordPage ortak liste/hata davranışı | Modül iş kurallarını hesaplamaz |
| lib/app + main | IoC, workspace, Navigator/tema/başlangıç | Somut kaynak seçiminin tek bağlama noktası |

```mermaid
flowchart LR
  View[Flutter ekranı] --> VM[ViewModel]
  VM --> Domain[Model ve saf kurallar]
  VM --> Port[Repository sözleşmesi]
  JSON[JSON adaptörü] -. uygular .-> Port
  Auth[Firebase Auth adaptörü] -. uygular .-> Port
  Main[main ve workspace] --> VM
  Main --> JSON
  Main --> Auth
```

## Güncel başlangıç ve hata akışı

1. main Flutter binding'i hazırlar ve FirebaseStartup'a initializeFirebase callback'i verir. Widget Firebase SDK çağrısını kendisi yapmaz.
2. initializeFirebase yerel seçenekleri ve Core sonucunun beklenen Flutter proje kimliğini denetler. Bu çağrı online uygulama veri CRUD başarısı değildir.
3. FirebaseStartup loading gösterir; hata retry veya açık kişisel devam verir. Kişisel devamda available=false ve UnavailableAuthRepository kullanılır.
4. _Bootstrap application support dizinini alır, DeviceEmailHistory, AccountViewModel ve PersonalWorkspace'i kurar. Dizin hatası “Kayıt alanı açılamadı” retry sunar; dosya silmez. Bu main yolu için özel otomatik test yoktur.
5. Auth watch hazır değilken SessionApp önceki hesabın listelerini açmaz. Hazır null guest; hazır Account UID kaynağı; stream hatası sessionError/retry olur.

Kişisel devam çalışma zamanı SDK hatasını ele alır; **eksik firebase_options.dart derleme import hatasını çözmez**. Temiz checkout'ta önce [kurulum](CALISTIRMA.md) tamamlanır.

## Yerel kayıt işlem sözleşmesi

View → VM.change → kopya liste üzerinde domain dönüşümü → repository.save → yalnız başarıda _records ataması/notify. Okuma başarısızsa loaded=false ve yeni yazma kapalıdır. Save hatasında eski görünür liste korunur; form kapanmaz. busy aynı VM'de ikinci işlemi engeller; dispose sonrasında yeni işlem/bildirim yoktur.

JSON v1 geçici dosya/yedek/rename sürecini [veri modeli](04-veri-modeli.md) ve [kalıcılık modülü](../modules/kalicilik.md) tanımlar. Bu tasarım tek uygulama içindir; çok cihaz transaction veya online sync kuyruğu değildir.

## Hesap ve veri kapsamı

AuthRepository current/watch/signIn/register/sendVerification/refresh/resetPassword/signOut sözleşmesidir. FirebaseAuthRepository SDK User'ını Account'a çevirir; Türkçe hataları eşler. AccountViewModel ready/busy/sessionError/message ve adres geçmişini koordine eder. AccountPage parola/form ve aktif-görünür yenileme tetiklerini yönetir.

PersonalWorkspace iki kişisel modeli birlikte değiştirir. LocalPersonalModels guest veya accounts/<base64url UID> kaynağını oluşturur. SessionApp UID key'iyle Navigator/editör ağacını değiştirir, seçili alt sekmeyi korur. Eski yazı eski repository yolunda kalır, geç A okuması B kaynağına bağlanmaz. UID kodlaması şifreleme değildir. Başlamış bir HTTP/SDK çağrısını fiziksel iptal garantisi olarak anlatılmaz; mevcut stream generation ve mesaj kimlik kontrolleri ayrı belirtilir.

Parola/token uygulama JSON'larına yazılmaz; SDK güvenli oturum mekanizmasını yönetir. Gerçek Keychain/restore kabulü fake test değildir. E-posta geçmişi yalnız cihaz kolaylığıdır; 5 adres ve bozuk dosyada üzerine yazmama kuralı vardır.

## UI ve teknik standartlar

Türkçe locale; sistem açık/koyu tema; useMaterial3=false ve SwiftStyle/Cupertino öğeleri. ViewModel kayıtları IndexedStack sekmeleri arasında yaşar. İçerik en fazla 760; keyboard/dar ekran akışları test kapsamıyla belirtilir. SDK sürümü/paketler pubspec ve lock'a bağlıdır; sürüm yükseltmesi bu belge işi içinde yapılmaz.

## Online veri sınırı ve sonraki adaptörler

Flutter Core/Auth iOS bağlıdır. Firestore görev/alışveriş repository'si, Storage/push ve liste veri sync'i henüz yoktur. Ev/davet repository ve rules implementasyonu DEV-014 ile eklendi; DEV-015 ile Frankfurt ücretsiz kurulum/yayın tamam; gerçek ev/davet kabulü bekliyor. Android platform iskeleti vardır; Firebase Android ve Android build kabulü yoktur. Auth oturumu veri yetkisini kendiliğinden sağlamaz.

Swift'in HouseholdCollectionRepository/FirestoreCollectionStore/aktör-sıra kuralları [referans modülünde](yardimci-referanslar/ortak-veri-referansi.md) açıklanır; bunlar taşınmış Flutter adaptörleri değildir. Yeni backend implementasyonunda aynı görev/alışveriş VM sözleşmeleri ve sahiplik/atomiklik ilkeleri korunacak; fiziksel tasarım kesinleşmeden deploy yapılmayacak.

## Çıktı, inceleme ve gerçek kanıt

[Flutter başlangıç modülü](../modules/uygulama-baslangici.md), [PDD faz rehberi](GERIYE-DONUK-TAMAMLAMA.md), [bütün kod/test eşleştirmesi](PDD-ESLESTIRME.md). İlk sürüm 22, son önceki sürüm 52 testlik gerçek kayıtlara sahiptir. DEV-013 kaynak/bağlantı incelemesidir; native/SDK testleri bugün tekrarlanmadı. 18 Aralık 2026: eski aşamaları güncel durumla çeliştiren paragraflar tek Flutter mimari sözleşmesinde uzlaştırıldı.

## Ev/davet fazı — 20 Aralık / DEV-014

Main erken AppLinks stream'ini InvitationLinkHost/InvitationInbox belleğine bağlar. Firebase hazırsa HouseholdWorkspace güncel UID için HouseholdViewModel ve InvitationViewModel üretir; somut FirestoreHouseholdRepository/FirestoreInvitationRepository ve Clipboard/SharePlus adaptörlerini yalnız başlangıç seçer. Evim ilk açılana kadar Firestore aboneliği başlatılmaz. Account verified kapısı ve UID key Navigator yenilemesi korunur. Gecikmiş eski Future/snapshot sonuçları UID/generation ile elenir; üyelik kaybı ev ve üye görünümünü temizler. PersonalWorkspace görev/ürün kaynakları değişmez.

Model/portlar SDK bağımsız domain'de, server-only okumalar ve online transaction somut data katmanındadır. Linke basmak kabul değildir; giriş/doğrulama → önizleme → açık onay → atomik kabul. [EV-15 sözleşmesi](../prompts/15-ev-davet-flutter.md) ve [DEV-014 sonucu](../dogrulama/DEV-014.md) güncel fazın kanıtıdır. cloud_firestore 7.3.0 / app_links 7.2.2 / share_plus 13.3.1; mevcut Core/Auth sürümleri korunur.

## EV-16 yenileme/yaşam döngüsü

requestWithDeadline data yardımcı fonksiyonu 15 saniye UI bekleme sınırı sağlar, underlying işlemi iptal etmez. FirestoreHouseholdContext her okumada zorla Auth reload/refresh yapmaz. Watch metadata-only ev olaylarını eleyip üyelik kaldırılma/permission event sırasını server load ile uzlaştırır. HouseholdVM aynı ev adlarını yenilemede korur, gerçek kaynak kaybında temizler; geçici hatada son görüntü+hata kalır. InvitationVM home/operation epoch ile kapanan evin geç listesini yeni eve uygulamaz. Owner yönetim portları ayrı, atomik Firestore işlemleri ve backend rules ile denetlenir. [DEV-016](../dogrulama/DEV-016.md).

## DEV-017 — gönüllü ayrılma bağımlılığı

UI _memberRow aynı satırda ad/koşullu eylemi sunar; _leave açık onaydan sonra HouseholdVM.leaveHome çağırır. VM owner/current/busy/verified ve kaynak durumunu denetler; Firestore adaptörü üç belgeyi atomik kaldırır. Başarı/üyelik listener'ı evsiz görünümü açar, kişisel Workspace değişmez. [EV-16 v1.1](../prompts/16-ev-yonetimi-ve-yenileme.md) P-EV-16.5; eski mimari/tasarım korunur.

DEV-018 read-only import denetiminde domain→Firebase/dosya/widget, presentation→SDK/dosya/data adaptörü veya feature VM→somut Firebase/dosya yönü bulunmadı. Bu statik kapsam denetimidir, bütün mimari veya bütün runtime yarışlarının matematiksel ispatı değildir. 84 Flutter/114 demo yeniden geçti; native DEV-017 kanıtı tekrar build edilmedi.

## DEV-019 canlı alışveriş kaynağı

RecordRepository geriye uyumlu kalır; LiveRecordRepository/RecordFeed yalnız canlı kaynak için metadata ve close yaşam döngüsü ekler. RecordViewModel feed'i dinler; local save sonrası eski davranış, live kaynakta stream otoritesi kullanılır. Somut Firestore yalnız shopping/data ve main'dedir. SharedShoppingBatch SDK bağımsız şema/revizyon doğrulamasını yapar; SharedShoppingWorkspace UID/home/verification değişimini izler ve kaynakları kapatır. ShoppingPage kaynak SDK'sını tanımaz. Güncel alışveriş ayrıntısı [modülde](../modules/alisveris.md).


## DEV-020 — ikinci ortak kaynağın sınırlı ortaklaştırılması

FirestoreRecordRepository/FirestoreRecordCodec household/data'da SDK listener/revision/batch yaşam döngüsünü paylaşır; shopping/task adaptörleri kendi şemasını sağlar. Core veya UI feature SDK'sına bağlanmaz. HouseholdRecordWorkspace, app katmanında typed shopping/task wrapper'larının UID/home kaynağını yönetir; composition'da üyelik başlangıcını yalnız shopping coordinator yapar, tasks aynı güncel üyeliği izler. Save ilk await'ten önce revision'ı sabitler; sync feed VM listesini aynı snapshot'ta tutar ve stale edit yeni revision'a sessiz rebase edilmez. Görev actorName için gerçek profil/sunum adı ayrımı vardır. [DEV-020](../dogrulama/DEV-020.md).

## DEV-022 — toparlanma sorumlulukları
UI yalnız RecordVM'nin pending/recovering/problem durumunu ve retry eylemini gösterir. RecoverableRecordRepository portu ile Firestore katmanı mevcut commit'i bekler; bağlantı reset'i DB başına birleştirilir, kuyruk temizlenmez. Native EventChannel yol değişikliğini main'deki coordinator'a verir; callback yalnız o anki UID/ev modellerini seçer. Sahiplik kontrolleri repository'de kalır. [Kod/kanıt](PDD-ESLESTIRME.md).

## DEV-023 — ortak tekrar güncellemesi
Tekrar hesabı TaskRules domain'inde; VM yalnız transform'u koordine eder. Ortak repository tek revision/batch'te parent+child veya undo/delete+unlink yazar. Reciprocal nextTaskId/previousTaskId backend'de getAfter ile bağlanır. UI yeni iş kuralı veya SDK içermez. [Gerçek durum](../dogrulama/DEV-023.md).

## DEV-024 — otomatik bağlantı
App coordinator workspace kapsam değişimini ve güncel RecordVM durumlarını dinler. Main Flutter lifecycle aktarır. Coordinator yalnız recoverable port reconnect çağırır; SDK erişimi repository katmanında kalır. Automatic deneme VM ön plan progress durumundan ayrıdır. Idle/background durumda takip timer yoktur. [Gerçek sonuç](../dogrulama/DEV-024.md).

## DEV-029 — K-05-05 toplu görev düzeltme
Yeni kullanıcı koşulu için domain planı→VM scope/üyelik/stale kontrolü→mevcut revision/batch ile tek save uygulanır. Önizleme/Uygula açıktır; geçmiş/kişisel/sağlam görevler silinmez/değişmez. Sıra filtrelenir, yetersiz sıra kapanır ve ayrılan sorumlu güncel kişiye atanır. Hedefli kanıt ve yeni manuel kabul ayrıdır; rules/şema/rol ve altı online yol aynı, 15+15/final açık. [Güncel sözleşme ve sonuç](../dogrulama/DEV-029.md).


## DEV-030 — Hatırlatma bağımlılıkları
Saf TaskReminder planı + ReminderRepository portu + native iOS adaptörü, TaskReminderViewModel/TaskReminderWorkspace üzerinden main içinde bağlandı. UI yalnız tercih/durum sunar; backend/paket/şema değişmedi. [Tam sözleşme ve sınırlar](../prompts/28-gorev-hatirlatmalari.md).


## DEV-031 — Masraf hesaplama
Saf kesin para/pay domain + ExpensePlannerViewModel + ayrı sayfa. HouseHoldVM yalnız mevcut ev/üye kaynağıdır; hesaplama UI içinde değildir. Bu geçici önizlemede dosya/SDK/repository yazısı yok; kalıcı finans bir sonraki repository/backend dilimidir. [Sözleşme](../modules/masraf-paylastirma.md).

## DEV-033 — Finansın gerçek composition zinciri
FinanceWorkspace hesap/ev scope'una göre FinanceViewModel üretir; model FinanceRepository portuna, FirestoreFinanceRepository güncel üyelik+gider+guard transaction'ına gider. Saf FinanceEngine/PaymentLedger/FinanceRecord ve wire FinanceGuardPlan UI'dan ayrıdır. FinancePanel/ExpenseEditor/ExpenseDetailPage yalnız model sonuçlarını sunar. TaskReminderWorkspace finans ve görev planlarını aynı hesap/cihaz tercihinde birleştirir; AppDelegate başlık+body'yi yerel OS isteğine çevirir. Ayrılma/çıkarma/kapatma repository'si finance/state kontrol eder; backend aynı kuralı bağımsız uygular. [Tam sözleşme](../modules/masraflar.md), [kanıt](../dogrulama/DEV-033.md).

## DEV-034 — Kalan modüllerin mimari kapısı
[Kalan plan](KALAN-PLAN.md) MVVM+Repository/ChangeNotifier düzenini korur. Görev gerçekleşmesi kaynak görev geçişine bağlı atomik olaydır; bildirim kullanıcı-alıcı kaynağı ve tercih repository'siyle ayrılır; devir/arşiv yeni yetki geçişleridir. Finans bağımsız kayıt geçişi iki değiştirilebilir para kaynağı üretmez; giderde yalnız sunucuda doğrulanan aggregate/bağlantı kalması hedeflenir. Her modülün kesin API/şema/indeks/göç/rules ve maliyet sözleşmesi kendi küçük PDD'sinde koddan önce yazılır. Bu tur sınıf, paket, servis veya veri göçü eklenmedi.

## DEV-036 — Görev geçmişi composition
TaskViewModel var olan görev eylemlerini korur; TaskDetailViewModel TaskHistoryRepository capability üzerinden route'a ait history subscription/refresh/metadata'yı yönetir. Somut FirestoreTaskRepository mevcut task factory'sinde bağlanır; yeni paralel state yönetimi yok. Generic repository recordWrite/stateWrite/relatedWrites kancaları task'ın aynı batch yazılarını sağlar, shopping default değişmez. TaskCompletion immutable domain, widget yalnız sunum. [Sözleşme](../modules/gorev-ayrintisi-gecmis.md).

## DEV-038 — bildirim katmanları
Saf NotificationIntent/InboxNotification/NotificationPreferences ve task/payment planları domain; NotificationRepository portu, FirestoreNotificationRepository ve kaynak repository atomik yazıları data; NotificationViewModel hesap kapsamı/tercih/metadata/sayfalama; NotificationWorkspace UID ve home link kapsamı; NotificationPage ve hedef guard sunum. Başlangıçta main composition, Hesabım girişi, mevcut yerel alarm ayrı. [Veri/yetki/olay sözleşmesi](../modules/bildirim-merkezi.md), [kanıt](../dogrulama/DEV-038.md).

## DEV-040 — Admin transfer katmanı
`admin_transfers` saf domain+port, Firestore transaction repository, sayfaya ait ChangeNotifier VM ve ayrı E14 view. `HouseholdModels` ev ID factory'sini composition root'tan sağlar; widget Firebase yolunu veya rol yazısını yönetmez. Live/cache ve server load yarışında geç cevap/UID/ev/verified kaybı kapıları korunur. Aynı olay transaction'ı D10 bildirimi üretir; mevcut invitations tercihi Ev yönetimi hareketleri adıyla sürer. Native bağımlılık, OS/yerel alarm veya finans şeması değişmedi. [Sözleşme/kanıt](../modules/yonetici-devri.md).

## DEV-041 — Finans lifecycle portu ve göç
FinanceRecord/FinanceEngine/PaymentLedger kuruş/pay/taraf kuralları korunur. FinanceLifecycle/FinanceV2Codec geçici domain hydration, FinanceMigrator sabit küçük transaction adımları, FirestoreFinanceRepository tek canonical para ve guard/proof yazısı sağlar. FinanceLifecycleRepository portunu FinanceViewModel koordine eder; küçük FinanceLifecyclePanel ve template formu Firebase yolu/borç kuralı bilmez. Get/query ön okumaları da mevcut deadline kapsamında; göçün her adımı ayrı deadline, tamamı tek 15 saniyelik iş değildir. Abort yeni ikinci işlemi eski döngü bitmeden açmaz; UID/ev/close geç cevabı yeni alana sızdırmaz. [Sözleşme](../modules/finans-v2.md), [kaynak/test izi](PDD-ESLESTIRME.md), [kanıt](../dogrulama/DEV-041.md).

## DEV-043 — Archive domain/port/VM
HomeArchive/ArchiveEntry + HomeArchiveRepository portu; FirestoreHomeArchiveRepository atomik archive ve salt okunur kategori okur. HouseholdModels UID factory composition root'ta bağlanır; AccountPage/HouseholdPage iş kuralı veya Firebase yolu içermez. HomeArchivePage sayfaya ait VM ile aynı ekranda listeden kaynağa geçer; işlem sayfalarına route yok. UID/close/late epoch koruması var. V1/V2 finans FinanceV2Codec ile okunur, göç/para yazısı yapılmaz. [Sözleşme](../modules/ev-arsivi.md).

## DEV-044 — Sunum bileşenleri
PageIntro/NavigationTile/ListSummary yalnız sunum girdilerini işler; DB/para/izin isteği barındırmaz. SwiftPalette/GroupedSection ve uygulama teması ortak tasarım dilidir. Evim sekmesi mevcut HouseholdPage/VM/Repository’yi kullanır; doğrulanmış UID kapısı korunur, ilk ziyaretine kadar sayfa başlatılmaz. Alarm durum yazısı mevcut VM’yi dinler, cihaz iznini değiştirmez. [Kaynak-test izi](PDD-ESLESTIRME.md).


## DEV-049 — Masraf belgesi ve inceleme
Domain ExpenseDocument/ReceiptImage uyumluluk aliası; seçim/gerçek resim/PDF parse data adapter, scoped ReceiptViewModel, tam ekran DocumentViewerPage. Resmî file_selector +iOS PDFKit native platform view/channel ayrı `ExpenseDocumentView.swift`; AppDelegate yalnız kayıt bağlantısıdır. Firebase/para/yetki widget içine taşınmadı. [Tek teknik sözleşme](../prompts/47-masraf-belgesi.md).
