# EvOrtak — Flutter kimlik doğrulama ve yetkilendirme

**Güncel ek — DEV-041:** [Finans V2](../modules/finans-v2.md), [gerçek kanıt](../dogrulama/DEV-041.md). Gerçek 14 yapı/14 ekran; 12 UR/56 K/8 DR. Tarihli eski kayıtlar kendi aşamasına aittir.

Sürüm: 0.3 · 18 Aralık 2026 · Mevcut Flutter erişim sınırları ve Auth işlemleri tam belgelenmiştir. Henüz taşınmamış ev/backend izinleri hedef ve Swift eki olarak ayrılır.

## Aktörler ve güvenlik sınırları

Misafir yerel kişisel alan kullanır. Oturum açmış hesap kendi UID yerel kaynağına geçer. Doğrulanmış hesap durumu verified ile temsil edilir; bu ev yöneticisi rolü değildir. Yönetici/üye ürünün ev bazlı rolleridir; Flutter ev/rol rules ve adaptörleri EV-15 ile eklendi; DEV-015 ile canlı ortam yayını tamam; iki hesap kabulü bekliyor. UI'da “Evimiz” seçimi yetki kazanma veya mevcut kişisel kaydı paylaşma değildir.

## Mevcut durum matrisi

| İşlem | Misafir | Oturum açmış hesap | Kanıt / sınır |
|---|---|---|---|
| Kişisel yerel görev/alışveriş CRUD | guest kaynağı | Yalnız seçilen UID'nin yerel kaynağı | Gerçek dosya izolasyon testleri; sunucu erişim kuralı değil |
| Kayıt/giriş/sıfırlama | Firebase hazırsa kullanılabilir | Hesap ekranı durumuna bağlı | AccountRepository adaptörü; fake testler canlı kabul yerine geçmez |
| Doğrulama gönder/yenile | Hesap gerektirir | Geçerli kendi Auth hesabı | H-01…06 dokuz adım kullanıcı kabulü 20 Aralık geçti |
| Çıkış | Uygulanmaz | Kendi oturumundan; iptal korur | Çıkış hatasında hesap gizlice kapanmaz |
| Başkasının kişisel kaynağına UI ile erişme | Sunulmaz | Sunulmaz | UID kapsamı ve açık form sıfırlama; cihaz dosyasına fiziksel erişim güvenliği iddiası değil |
| Ev oluştur/davet/ortak online CRUD | Uygulanmadı | Uygulanmadı | Backend kuralları ve rol sistemi kurulmadı |

E-posta doğrulanmış olmak yönetici rolü değildir. Ev üyesi/yöneticisi ev bazlı roldür. Misafir ve doğrulama durumu ayrı ev rolleri sayılmaz. Firebase Auth oturumunun varlığı tek başına uygulamanın veri yetkilerini sağlamaz.


## Flutter Auth işlem/API matrisi

| İşlem | Uygulama önkoşulu | SDK/port davranışı | Başarı ve hata sınırı |
|---|---|---|---|
| Kayıt | ready, available, !busy; geçerli e-posta, ≥6 grapheme, eşleşen tekrar | register → createUserWithEmailAndPassword | Hesap oluşunca doğrulama gönderilir; mail hatası hesabı yok saymaz |
| Giriş | ready/available/!busy; e-posta ve boş olmayan parola | signIn → signInWithEmailAndPassword | Hata Türkçe; parola değiştirilmez; gerçek SDK kabulü manuel ayrı |
| Oturum dinle | Auth adaptörü veya unavailable guest | watch → userChanges | generation eski abonelik sonucunu eler; stream hata eski kaynağı gizler |
| Doğrulama gönder | Oturum gerekir | Türkçe sendEmailVerification | Başarı/yeniden gönderme; başka uid'ye eski mesaj taşınmaz |
| Yenile | Oturum var; sessiz/verified ise atlanır | reload; aynı uid için force token refresh | Ağ hatası verified üretmez; manuel hata görünür |
| Sıfırla | Geçerli e-posta | sendPasswordResetEmail; user-not-found genel sonuç | VM yanıtı adres varlığını açık etmez; gerçek bağlantı kabulü H-05 |
| Çıkış | İşlem kilidi ve UI onayı | signOut | İptal çağrı yapmaz; başarısızlıkta hesap sessizce kapatılmaz |
| Adres geçmişini kaldır | Cihaz geçmişindeki adres | EmailHistory save | Auth hesabını veya UID verisini silmez |

Bu tablo Firebase Auth SDK kullanımıdır; yeni bir HTTP sunucu endpoint'i kurulmuş değildir. [Hesap modülü](../modules/hesap.md) ve [Auth adaptörü](../../lib/features/account/data/firebase_auth_repository.dart) somut sözleşmedir. Parola/token JSON'a veya teslim kaydına alınmaz. Local UID ayrımı cihaz dosyasına fiziksel erişimi engelleyen bir güvenlik katmanı diye sunulmaz.

## Online hedef ve karar bekleyen işlemler

| Veri / işlem | Kesin gereksinim | Açık karar / kabul kapısı |
|---|---|---|
| Kişisel görev/alışveriş | Yalnız sahibi okuyup değiştirebilir; ev üyeliği bu yetkiyi genişletmez | Fiziksel şema, sahiplik değişmezliği, doğrudan SDK/REST izin testleri |
| Ev oluşturma | Doğrulanmamış hesap reddedilir; ev+kurucu yönetici üyeliği birlikte oluşur | AK-03 üyelik sınırı; idempotent işlem tasarımı |
| Üyelik/rol | Başka eve erişim ve kendine yönetici yazma reddedilir | AK-04 tam CRUD matrisi; yönetici/üye işlem listesi |
| Davet oluştur/iptal | Davet süreli/iptal edilebilir/tek kullanımlı | Kim oluşturur/iptal eder ve süre AK-03; kesin izin yok |
| Daveti görüntüle/kabul et | Görüntüleme tüketmez; kabulde en fazla bir başarı | Alıcı politikası ve atomik kabul; offline reddi |
| Ortak görev/alışveriş | Ev üyeliği gerekir; sorumlu/üstlenen/yapan korunur | Oluşturan/üye/yönetici için düzenle-sil ve geri alma AK-04/05/07 |
| Gider/pay | Sahiplik ve bekleyen ödeme kısıtı backend'de uygulanır | AK-08 düzeltme/silme/para kuralları |
| Ödeme/düzeltme | Alacaklı onaylar; isteyen kendi düzeltmesini onaylayamaz; ilgisiz hesap reddedilir | AK-09 tüm geçişler ve çakışmalar |
| Ek yükle/sil | Fotoğraf/fiş sahipliği; kota; ana kayıt korunur | AK-10 boyut/tür/kota ve görüntüleme yetkisi |
| Bildirim/tercih | Yalnız ilgili alıcı; tercih kullanıcı bazlı | AK-11 kanallar/teslim/tekrar |
| Ayrılma/devir/arşiv | Açık borç ayrılmayı engeller; kabul öncesi rol değişmez | AK-12 kapanış/arşiv erişimi; aktif ev erişimi kaybı |

Açık satırlar için üye/yöneticiye varsayılan izin verilmez. Uygulama öncesi her işlem için aktör × create/read/update/delete/geçiş matrisi, kayıt sahipliği ve reddedilen örnek istek tanımlanacak. UI kontrolü ve backend doğrulaması birlikte gerekir; yalnız düğme gizlemek yeterli değildir.

## Backend doğrulama planı — henüz çalıştırılmadı

- İki hesap ve iki ev ile doğrudan başka eve okuma/yazma: K-03-01.
- Aynı evdeki başka kişinin kişisel kaydına erişme: K-03-02.
- Üyelik belgesini değiştirerek kendine rol verme: K-03-03.
- Yasak yönetim işlemi ve rol değişimi sonrası erişim: K-03-04; işlem listesi AK-04 sonrası.
- Aynı daveti iki hesabın eşzamanlı kabulü: K-02-04; tek üyelik/kabul.
- Üyelik kaybından sonra eski ekrandan ve doğrudan istekten işlem: K-11-03.
- Aynı tamamlama/ödeme onayının yinelenmesi: K-05-04/K-08-02; tek etki.
- Offline davet/ödeme: K-12-04; bağlantı gerekir, başarı gösterilmez.

18 Aralık aşamasında Firestore/Storage rule dosyası veya emulator testi yoktu. 20 Aralık EV-15 ev/davet Firestore kuralları ve 52 demo kontrolü eklendi; Storage hâlâ yok. Geniş ortak veri planı aşağıda korunur. [EV-09 tasarım kümesi](../prompts/09-ev-backend.md) ve [veri modeli](04-veri-modeli.md) birlikte kesinleştirilecek.


## Swift referansının tamamlanmış erişim matrisi — v0.2

18 Aralık 2026. Bu tablo kaynak kurallarının incelenmiş davranışıdır; Flutter backend'e dağıtılmış değildir. “Yönetici” evde ownerID ile temsil edilir; üye kendi rol alanını yazarak yönetici olamaz.

| Kaynak / işlem | Girişsiz | Hesap sahibi | Doğrulanmış güncel ev üyesi | Yönetici / ek koşul |
|---|---|---|---|---|
| users/<uid>/tasks ve shopping read/write | Ret | Yalnız aynı uid | Başkasının kişisel verisine ret | Yöneticilik genişletmez |
| membership/current get | Ret | Yalnız aynı uid | Başkasının üyeliğine doğrudan erişim izni yok | — |
| membership/current create | Ret | Doğrulama ve atomik ev/katılma gerekir | İkinci mevcut üyelik oluşturulamaz | Keyfi update/delete izni yok |
| households/<home> get | Ret | memberIDs içinde ise izin | Üyelik gerekir | Owner da üyelik sınırına bağlı |
| Ev create | Ret | Doğrulanmış ve evsiz hesap | Mevcut üyelikte ret | Kurucu owner=self; üyelikle birlikte |
| Ev update | Ret | Genel düzenleme izni yok | Genel update yetkisi yok | Yalnız geçerli kabulde alıcının memberIDs sonuna eklenmesi; rename/devir izni değil |
| members read | Ret | Doğrulama+güncel üyelik gerekir | Aynı evde izin | — |
| members create/update | Ret | Doğrulama+güncel üyelik gerekir | Yalnız kendi uid ve displayName | Yönetici başkasının adını yazamaz |
| members delete | Ret | Ret | Ret | Mevcut kurallarda izin yok |
| Ortak tasks/shopping read | Ret | Doğrulama+güncel üyelik gerekir | İzin | Başka ev kimliğiyle ret |
| Ortak kayıt create/update/delete | Ret | Doğrulama+güncel üyelik gerekir | Şema, revision ve domain geçişi uygunsa | State silinmez; doğrudan tek kaydı revision'sız değiştirmek ret |
| Davet get | Ret | Doğrulanmış; active/süresi geçmemiş veya oluşturan/kullanan | Sınırsız davet keşfi yok | Token bilgisi yetki taşıdığı için loglanmaz |
| Davet list/create | Ret | Liste createdBy=self | Sıradan üyeye create yok | Create için owner=self; süre/alanlar sabit |
| Davet revoke | Ret | Doğrulanmış | Ret | Active; createdBy=self ve halen owner |
| Davet accept | Ret | Doğrulanmış ve evsiz | İkinci ev üyeliği ret | Süre/tek kullanım; davet+ev+membership transaction |

`homeMember` iki bağı birlikte kontrol eder: kullanıcının current membership householdID'si ve ev memberIDs listesinde bulunması; ayrıca email_verified gerekir. UI'daki üye listesi bu sunucu koşulunun yerine geçmez. Varsayılan izin yoktur; eşleşmeyen yol/işlem ret olur.

### Aktör ve revizyon ek kuralları

Başkasının uid'siyle üstlenme, başka üstlenenin bırakılması, sahte yapan veya tamamlanmış yapan bilgisini keyfi değiştirme reddedilir. Görev tamamlama/geri alma ve dönüşüm, aynı revision paketinde successor varlığı/silinmesiyle tutarlı olmalıdır. Kişisel ve ortak kaynak bir işlemle sessiz taşınmaz. Üyelik/generation değişince eski listener sonucu yeni evin verisi olmaz.

Yukarıdaki AK-03/04/07 satırlarında bu referansla çözülen noktalar [KD-03…12](../modules/KARAR-KAYDI.md) olarak kaydedilmiştir. Yeni finans/ayrılma/ek yetkileri halen ayrı tasarım gerektirir; Swift'te bu izinler varmış gibi genişletilmez.

## Mevcut kabul ve değişiklik

Yerel A/B/guest izolasyonu ve fake Auth/VM/widget testleri vardır. Dokuz hesap testi 20 Aralık kullanıcı bildirimiyle geçti. EV-15 için 52 demo Firestore yetki/atomiklik kontrolü var; üretim kurulumu/yayın DEV-015 ile tamam; iki hesap kabulü bekliyor. Her kontrolün türü [AC eşleştirmesinde](PDD-ESLESTIRME.md) açık. DEV-013 belge uzlaştırmasıdır; Auth ayarı, rules veya kullanıcı hesabı değiştirilmedi.

## EV-15 uygulanmış erişim sınırı — 20 Aralık

[Flutter rules](../../firebase/firestore.rules) varsayılan ret ile yalnız ev/current membership/üye adı/davet yollarını açar. Tüm erişim email_verified ister. Home+kurucu membership ve invite+home.memberIDs+üyelik geçişleri getAfter ile aynı transaction/commit'te zorunludur. Owner davet yaratır/iptal eder; yabancı ev/üyelik read, başkasının adı, sahte owner, ikinci ev, alan ekleme, yarım kabul, expired/revoked/used ve yarıştaki ikinci kabul reddedilir. Ad profili e-posta içeremez. Kullanıcı yalnız kendi oluşturduğu davet sorgusunu listeler; sıradan üye owner listesini okuyamaz.

[52 emulator kontrolü](../dogrulama/DEV-014.md) doğrudan isteklerle çalıştırıldı; gerçek Auth SDK token/canlı cloud kabulü değildir. users/tasks, users/shopping ve home/tasks/shopping bu dilimde izin almaz. Yerel kişisel JSON kapsamı korunur. Prod ev/davet rules DEV-015 ile yayımlandı; yayın kaynağı yerel test edilmiş dosyayla aynı ve kimliksiz okuma 403 ile reddediliyor. Gerçek iki hesap kabulü bekliyor.

## EV-16 yayınlanmış yönetim kuralları

Aktif üyelik home.deletedAt bulunmamasını da ister. Owner kapatma timestamp'i + kendi current silme aynı commit'te zorunlu; kalan üyeler kapanma işaretini okuyup yalnız kendi pasif current'ini temizleyebilir. Owner üye çıkarırken tam bir diğer UID'nin listeden çıkarılması, o eve ait current ve adın birlikte silinmesi zorunlu; kendi/owner çıkarma ve yarım geçişler ret. Yalnız creator/güncel owner bitmiş daveti silebilir. Eski ev/davet belgeleri fiziksel purge yapılmaz, aktif yetki sağlamaz. 89 demo kontrolü ve yayın kaynak eşitliği [DEV-016](../dogrulama/DEV-016.md) içindedir. Gerçek kişisel veri/Auth hesabı üzerinde silme koşulmadı.

## DEV-017 — sıradan üyenin kendi ayrılması

Rules leaving(home,uid) verified aktif üyelik, auth.uid==uid ve ownerID!=uid ister. Home listesi tam olarak kendi UID'si eksiltilmiş olmalı; current ve profil aynı commit'te yok olmalıdır. Üye başka kişiyi çıkaramaz; owner bu akışla evi sahipsiz bırakamaz. Gönüllü ayrılma eski owner-çıkarma/kapalı-ev temizleme izinlerine eklenir; diğer yollar varsayılan ret kalır. 114 demo kural kontrolü ve canlı kaynak eşitliği [DEV-017](../dogrulama/DEV-017.md) içindedir. Gerçek kullanıcı üyeliği test için kaldırılmadı.

## DEV-019 — ortak alışveriş backend izni

Doğrulanmış kullanıcı, aktif home.memberIDs ve kendi current.householdID eşleşmesi ile shopping query/get/create/update/delete yapabilir. Yönetici ve sıradan güncel üye aynı alışveriş CRUD yetkisine sahiptir. Yabancı/unverified/ayrılan/kapalı ev ret. UI kapıları backend yetkisi yerine geçmez. `nextRevision` get/getAfter ile state schema ve tam +1; validItem alan/tip/uzunluk/ID/_revision denetimi yapar. State delete yasak, state olmadan veya stale revision item yazma/silme ret. Kişisel users/{uid}/shopping/tasks yolları bu değişiklikle açılmaz. Rules ve 156 demo kontrolünün gerçek sonucu [DEV-019](../dogrulama/DEV-019.md) içindedir.


## DEV-020 ortak görev yetkisi

Güncel verified member task query/CRUD yapar; yabancı/unverified/ayrılan/kapalı ev ret. Görev state tam +1 ve kayıt _revision eşleşmesi zorunlu. Tamamlama actor=request.auth.uid, time=request.time; ad null veya gerçek kendi ev profili adı olabilir. Sahte actor/ad/zaman, tamamlanırken başlık değişimi, tamamlanmış geçmişin değiştirilmesi, ileri alanlar, state silme, stale/yarım paket ret. Undo başlık/tarihi korur ve actor/time/name temizler. Kişisel users/.../tasks yolu bu dilimle açılmaz. [DEV-020](../dogrulama/DEV-020.md).


## DEV-021 actor yetkisi

Yeni atama null veya güncel memberIDs içindeki UID; değişmeyen eski referans üyelik oluşturmaz. Create claim=null. Açık edit claim'i aynen korur. Claim null→request.auth.uid, release yalnız old=request.auth.uid→null; bu geçişler başlık/tarih/assignment değiştiremez. Başkasının claim'ini silme/değiştirme ret. Completion başka güncel üye tarafından yapılabilir; assignment aynı, claim null, actual actor/server time zorunlu. Undo assignment'ı korur; completed history alanlarını yeniden yazma ret. Her paket state+1 ve güncel üyelik ister; eski actor referansına sahip ayrılan üye okuyamaz/yazamaz. [228 demo kontrolünün sonucu](../dogrulama/DEV-021.md).

## DEV-023 — ortak tekrar güncellemesi
Mevcut verified ev üyeliği/gerçek completion actor/server time sınırı değişmez. Yeni günlük/haftalık parent completion+tek reciprocal child aynı revision'da doğrulanır. Child tek başına, eksik/ikinci child, yanlış backlink/stale revision ve tamamlanmış child'ı undo reddedilir. Undo/delete parent-child bağlarını getAfter/existsAfter ile atomik korur. Kurallar yerelde doğrulandı; açık kullanıcı onayıyla yalnız Flutter ortamında yayımlandı. [Gerçek durum](../dogrulama/DEV-023.md).

## DEV-025 — dönüşümlü görev
Yeni backend rotation şekil/aktif üyeler/index/assignedTo ve parent→child index+1 kontrolünü mevcut verified ev/revision/actor kapısına ekler. Claim/erteleme sırayı ilerletmez; completed parent sıra/index değiştiremez. Eksik/çift successor, yanlış sıra ve stale paket ret. Kaynak açık kullanıcı onayıyla yalnız Flutter projesine yayımlandı. [Gerçek sonuç](../dogrulama/DEV-025.md).

## DEV-027 — hesap ad soyad
Profil adı yalnız SDK current user.updateDisplayName ile değişir; eski UID sonucu/hataya bağlı signOut yeni oturuma taşınmaz. Ev rolleri/member görünen adları/Firestore kuralları değişmez; ad kullanıcı beyanı olup kimlik veya yetki kanıtı değildir. [Gerçek sonuç](../dogrulama/DEV-027.md).

## DEV-028 — alışveriş üstlenme
Mevcut verified aynı ev üyesi boş needed ürünü yalnız kendisi üstlenir, yalnız kendi üstlenmesini bırakır. Başkası normal editte üstlenme bilgisini korur; purchase/reset temizler. Revision yarışta tek kazananı korur; role/ev/kişisel veri sınırı genişletilmez. [Gerçek sonuç](../dogrulama/DEV-028.md).


## DEV-031 — Finans ilk hesaplama dilimi
Önizleme mevcut doğrulanmış hesap/ev kapsamına bağlıdır ve hiçbir finans sunucu yazısı açmaz. Yeni backend izin kuralı eklenmedi. Borç/ödeme yetkisi UI ile sağlanmış sayılmaz; kalıcı gider diliminde sahiplik, atomiklik ve finanslı ayrılma kapıları backend ile tasarlanacaktır. [Sınırlar](../modules/masraf-paylastirma.md).

## DEV-033 — Finans işlem matrisi
| İşlem | Yetkili / koşul |
|---|---|
| Ev finansını oku / gider oluştur | Doğrulanmış güncel ev üyesi |
| Düzenle / iptal | Yalnız oluşturucu; pending/approved/reversing bakiye sıfır; iptal tombstone |
| Kuruma ödendi | Yalnız güncel ödeyen; ödeme öncesi bütün seçili kişiler hâlâ üye |
| Ödeme bildir / geri çek | Yalnız borçlu; kalan eksi rezerv sınırı / hâlâ bekleyen |
| Onay / ret | Yalnız alacaklı; ödeme aynı revision ve bekleyen |
| Geri alma iste / karar | Taraflardan biri ister, yalnız diğer taraf kabul/reddeder |
| Ayrıl / çıkar | Hedef UID'nin açık finans sayacı sıfır; eski yönetici/üye yetkileri ayrıca gerekir |
| Evi kapat | Yönetici + evin bütün finans sayaçları sıfır |

Yönetici finans düzeltmesinde tarafların yerine geçmez. UID yetkidir, ad yalnız snapshot'tır. Guard ve bağlı proof satırları eksik/tutarsızsa bütün transaction reddedilir; UI gizlemesi tek koruma değildir. Fiziksel gider/state/proof delete kapalı, ayrılan kişinin finans read/write erişimi kapanır. [Tam alan/geçiş sözleşmesi](../modules/masraflar.md), [doğrudan demo kanıtı](../dogrulama/DEV-033.md).

## DEV-034 — Planlanan yetki sınırları
[Kalan plan](KALAN-PLAN.md) yeni modüllerde gereken matrisi belirler: gerçekleşme geçmişi yalnız bağlı görev geçişiyle; bildirim tercihi ve bildirim okundu/gizle yalnız sahibiyle; bildirim üretimi yalnız doğrulanmış ilgili olay/alıcıyla; yönetici devri yalnız eski yönetici teklifi ve hedef üye kararıyla. Son üyenin arşivi ayrı read-only hakla açılır; normal ayrılan eski üyeye canlı ev erişimi geri verilmez. Ödeme canonical kayıtlarına geçiş mevcut taraf yetkisi/guard/karşılıklı düzeltmeyi korumalıdır. Bu yetkiler henüz rules'a eklenmedi; doğrudan izin/ret/atomiklik testleri ve ilgili faz kabulü olmadan canlıya açılmaz.

## DEV-036 — Gerçekleşme yetkisi
History read yalnız verified güncel ev üyesi. Create yalnız aynı revision'daki yeni gerçek complete ve server actor/time/önceki task snapshot'ıyla; undo update yalnız bağlı task'ın gerçek geri alınmasıyla ve sadece undoneAt/undoneBy/revision alanlarında. History delete ve serbest snapshot değiştirme yasak. Yeni complete task+event+state-marker olmadan yapılamaz; eski binary atlayamaz. Legacy pointer'sız okuma/undo desteklenir; task delete event'i silmez. [44 doğrudan güvenlik + 352 regresyon kanıtı](../dogrulama/DEV-036.md).

DEV-037: görev update koşulları done geçişine göre dallanır; aynı yetki/atomiklik kontrolleri korunur. İlgisiz claim/undo dallarının değerlendirme maliyeti nedeniyle oluşan ret giderildi; [gerçek batch ve 396 ilgili kontrol](../dogrulama/DEV-037.md).

## DEV-038 — özel bildirim/tercih yetkileri
Tercih read/write yalnız verified sahibi, revision+1/server time; bildirim read ve metadata update yalnız alıcı, serbest içerik/update/delete yasak. Create aktörü kaynak geçişi get/getAfter ile doğrulanan kişidir: görev sorumlusu/ödeme karşı tarafı/davet yöneticisi; arbitrary alıcı yok. Bildirim sahibinin eski eve üyeliği yoksa kaynak erişimi yoktur; UID/ev guard ve server üyelik kontrolü linkte ayrıca uygulanır. Alıcı olma ödeme onayı vermez. Eski task/finance/home/history blokları byte-identical korundu. [Sözleşme ve gerçek izin/ret kanıtı](../dogrulama/DEV-038.md).

## DEV-040 — Devir yetkisi ve davet dönemi
Yalnız güncel yönetici başka aktif üyeye teklif/iptal; yalnız aynı üyelik neslindeki hedef kabul/ret. Root pointer ve talep iki yönlü rules kanıtlı; kabul owner+epoch+talep atomik, tek pending ve immutable final. Finans guard/üye listesi aynen korunur; borç devirle kapanmaz, eski yönetici üye kalır. Kapalı/başka ev ve ayrılmış veya yeniden katılmış hedef eski talebe karar veremez. Eski dönem davetleri owner geri dönse de preview/kabul vermez; güncel istemci yeni ownerEpoch ile davet üretir. Bildirim kaynak olay/aktör/alıcı kanıtına bağlı, yetki veya ödeme değildir. [Tam sınırlar](../modules/yonetici-devri.md) · [600 backend/gerçek adapter kanıtı](../dogrulama/DEV-040.md).

## DEV-041 — Göç/para/şablon yetkisi
Marker+immutable archive ve her cursor adımı rules ile bağlı; source copying'de V1 yazı kilitli, abort V1'i açar, active V1 para yazısını reddeder. Tam cursor kanıtı olmadan active yok; guard değişmeden aktivasyon. V2 ödeme/correction sadece aynı gider event'i ve atomik proof/guard/canonical paketiyle değişir; sahte tutar/alıcı/bağımsız yazı/delete/self-accept/stale karar ret. Her request ayrı ID ve karşı taraf kararı; kesin integer revision. Oluşturucu şablonu düzenler/durdurur, yönetici istisnası yok; eski gider yazılmaz. Güncel verified üyelik ve açık ev her root/group sorgusunda gerekli; filtrelenmemiş global group sorgusu ret. V2 karşı taraf geçişi proof'ta, counter denetimi atomik canonical yazıda ayrılarak 1000 ifade bütçesi korundu; kontrol kaldırılmadı. [Sözleşme](../modules/finans-v2.md) · [limit/yetki/yarış testleri](../dogrulama/DEV-041.md).

## DEV-043 — Arşiv hakkı
Yalnız mevcut tek owner/üye ve financeAllClear; son üyeli kapanışta üçlü paket iki yönlü zorunlu. Immutable arşiv reader==archivedBy==son UID, kapanış saati source ile eşit. Liste UID filtresi gerektirir. Önceki üyeler/başka UID/geriye dönük closed grant ret. Yalnız seçili kaynak read izinleri genişler, teknik finance guard/proof/migration veya özel bildirimler açılmaz; bütün closed kaynak yazıları reddedilir. Çok kişili eski kapatma arşiv grant'i yaratmaz. [75 doğrudan arşiv kontrolü ve etkilenen kanıt](../dogrulama/DEV-043.md); canlı rules dağıtımı açık kullanıcı onayıyla tamamlandı; manuel sonuç bekler.


## DEV-047 — Gider fişi
Receipt metadata Firestore creator/aktif üye ve immutable archive grant denetimi; Storage yalnız2 Firestore belge yolu (yazıda home+receipt, arşiv okumada home+grant). List/overwrite/PATCH ret, nonce/boyut/MIME kontrolü. Rules dosyanın gerçek resim içeriğini/Firestore ready ile varlığını kanıtlayamaz. SDK ACK+decode/preview sınırı ve Firebase servis tokenı/önceden alınan kopya sınırı [EV-45](../prompts/45-gider-fisi.md). [80 demo +327 etkilenen kontrol](../dogrulama/DEV-047.md); canlı yayın/konum/anonim ret doğrulandı.


## DEV-048 — Fiş görünürlüğü
Fiş tekil okuma/yazı/Storage kuralları aynı. Yeni ready-only list, yalnız aktif verified üyeye limit1…500; arşiv listesi/outsider/unverified/limitsiz/filtresiz ret. Dosya indirme yok; tek metadata aboneliği ve ilk sonuç kadar Firestore okuması. [28 sorgu+80 fiş kontrolü ve exact canlı fark](../dogrulama/DEV-048.md). Yeni indeks yok; para/üyelik/yazı yetkisi genişlemedi.


## DEV-049 — Masraf belgesi ve inceleme
Yalnız Firestore/Storage MIME enum application/pdf ilavesi; mevcut size/nonce/status/creator/verified/home/archive/ready-list/quota aynı. Server PDF semantiği/sayfa sayısını atteste etmez; yerel parser +viewer hata yolu var. Bozuk/şifreli/>20sayfa yerel ret. [40 PDF+80 önceki ek kontrolü ve exact canlı MIME farkı](../dogrulama/DEV-049.md).
