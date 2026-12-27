# EvOrtak — Flutter ekranları, UI/UX ve akışlar

**Güncel ek — DEV-041:** [Finans V2](../modules/finans-v2.md), [gerçek kanıt](../dogrulama/DEV-041.md). Gerçek 14 yapı/14 ekran; 12 UR/56 K/8 DR. Tarihli eski kayıtlar kendi aşamasına aittir.

Sürüm: 0.6 · 20 Aralık 2026 · Mevcut Flutter ekranlarının başlangıçtan itibaren geriye dönük tam sözleşmesi. Swift görsel kaynaktır; aşağıdaki ilk tablo gerçekten Flutter'da bulunan akışları tarif eder.

## Tasarım ilkesi ve kabuk

Türkçe arayüz, sistem açık/koyu tema, SwiftStyle renk/boşluk/kart/form hiyerarşisi, Cupertino simgeleri/alt sekmeleri kullanılır. Yeni tasarım üretme veya varsayılan Material3'e sadeleştirme yoktur. İlk kişisel faz Bugün/Alışveriş; hesap fazı Hesabım üçüncü sekmesini ekler. IndexedStack ViewModel durumunu korur; hesap değişimi UID key'iyle Navigator/form ağacını yeniler.

## Mevcut Flutter ekran ve durumları

| Kimlik | Giriş / veri | Alanlar ve eylemler | Başarı / geri dönüş | Loading/error/empty/iptal |
|---|---|---|---|---|
| E-01 Başlangıç | main, initializeFirebase | Loading; SDK hata/retry/kişisel devam; support root açılışı | Hazır oturum/kaynak sonrası kabuk | SDK ve dosya kökü hatası farklı; fallback eksik Dart importunu çözmez |
| E-02 Bugün | TaskViewModel, seçili kişisel kaynak | Merhaba/alan seçimi, özet, bekleyen/tamamlanan, Yeni görev, menü | Kayda dokununca tamamla/geri al; editör dönüşü liste | loaded=false yazma kapalı/retry; boş bekleyen açıklaması; Evimiz kişisel kaydı gizler |
| E-03 Görev editörü | Yeni veya mevcut açık HomeTask | Başlık, tarih/saat, nullable tekrar, alan; Vazgeç/Ekle/Kaydet | Yalnız save=true sonrası kapanır | Boş başlıkta gönderme kapalı; VM 1–500 UTF-16; hatada değer/form korunur; Vazgeç yazmaz |
| E-04 Görev işlem/onay | Seçili kayıt | Düzenle/Sil; silme onayı; geri alma reddi uyarısı | Doğru id'ye işlem ve listeye dönüş | Tamamlanmış edit VM'de reddedilir; sonraki tamamlandı uyarısı yeni forma taşınmaz |
| E-05 Alışveriş | ShoppingViewModel | Alınacaklar/Daha önce alınanlar; ekle, menü, Alındı/Yine lazım | Aynı ürün id/miktarı korunur | Boş/hata/retry; Evimiz'de ürün ekleme kapalı; kişisel ürün paylaşılmış gibi görünmez |
| E-06 Ürün editörü | Yeni veya mevcut ShoppingItem | Ad/miktar (varsayılan 1 adet); Vazgeç/Ekle/Kaydet | save=true ile kapanır | Ad 1–500/miktar 1–200 trim UTF-16; klavyede sheet genişler; iptal yazmaz |
| E-07 Hesabım giriş/kayıt | AccountVM ready+available | Giriş/Kayıt segmenti, e-posta, parola göster/gizle, tekrar; son adres seç/kaldır | Başarıda oturumlu durum; kayıt mesajı/sekme korunur | busy ikinci çağrı kapalı; geçersiz giriş adaptöre gitmez; mod/sekme değişimi parolayı temizler |
| E-08 Şifre sıfırlama durumu | Aynı AccountPage e-posta alanı | Şifremi unuttum | Genel yanıt | Boş/geçersiz adres reddi; gerçek sıfırlama maili H-05; ayrı sayfa değil |
| E-09 Hesabım oturumlu | Account email/verified | Durum; yeniden gönder/Doğruladım kontrol et/çıkış | Onaylı çıkış guest alanına; iptal mevcut oturuma | Sessiz refresh yanlış verified üretmez; manuel hata görünür; son mail bağlantısı kopyalanmaz |

E-01 altyapı durumu, E-04 menü/dialog, E-07/08/09 aynı AccountPage'in durumlarıdır. Ekle/düzenle varyantları ayrı sayılmaz. DEV-014 öncesinde iki liste, iki editör ve bir hesap sayfa türü vardı; EV-15 ile ayrıca Evim route'u ve iç davet bileşeni eklendi; bu dokümantasyon ID'leri 15 bağımsız çalışan ekran şartını sağlamış sayılmaz.

## Alan ve validasyon sözleşmesi

Görev başlığı TaskRules.validateTitle, ürün ad/miktarı ShoppingViewModel ve hesap alanları AccountRules tarafından denetlenir. Form kontrolü domain/VM kuralını kaldırmaz. Görev/ürün uzunluğu Dart UTF-16, kayıt parolası kullanıcıca görülen grapheme sayımıdır. Parola trim/case edilmez; e-posta trim edilir. Görev düzenleme yalnız açık kayıtta; ürün edit purchased/id korur. Kaydetme hatası formu kapatmaz; iptal yeni kayıt üretmez.

Görev tarihi nullable, tekrar daily/weekly veya yoktur; tarih kapatıldığında timing yok olur. Aktör/sorumlu/dönüşüm alanları mevcut Flutter formunda ortak UI'ya bağlanmadı. Modelde alan bulunması seçici ekranın veya sunucu yetkisinin tamamlandığı anlamına gelmez.

## Navigasyon ve kapsam

Başlangıç → kabuk → liste → modal editör → başarı/iptal → aynı liste. Kayıt hatası editörde kalır. Hesap sekmesinde kayıt/giriş sonucu aynı sayfanın durumunu değiştirir. Çıkış onayı açıkça istenir. Hesap değişince seçili alt sekme korunur; eski form ve eski kaynağın listesi kapanır. Evimiz açıklayıcı boş durumu kişisel veriyle doldurulmaz.

## Görsel değerler

Swift'teki açık/koyu renkler `lib/app/swift_style.dart` içinde tanımlıdır. Bugün ekranı 24 piksel içerik kenarı, 34 piksel başlık, 24 piksel bölüm aralığı, 24 piksel özet kartı ve 22 piksel görev kartı köşelerini kullanır. Alışveriş/formlar iOS gruplu zemin ve beyaz listeleri kullanır. Flutter alt sekme çubuğu henüz sade Cupertino görünümündedir. Canlı Swift iOS 27 referansında yüzen, üç sekmeli cam görünümlü çubuk vardır; bu fark henüz giderilmedi.


## Responsive ve erişilebilirlik kontrolü

İçerik en fazla 760; telefon genişliğinde yatay taşma olmaması hedeflenir. Mevcut widget kanıtı 320 piksel görev/ürün/hesap ve 390 piksel ürün formu/300 alt klavye inset'ini kapsar. T-PF-01 yalnız ürün klavye/iptalidir; görev klavye/iptalinin özel assertion'ı olduğu iddia edilmez. Alan odakları, gör/gizle tooltip'i ve loading semantics kullanılır; bütün ekran okuyucu/büyük yazı/kontrast kabulü tamamlandı sayılmaz.

## Swift kaynak gözlemi ve taşınmayan UI

DEV-004 canlı incelemesinde Bugün, Alışveriş, Hesabım, Evim/üyeler/davet listesi ve görev/ürün formları görüldü; formlar kaydetmeden kapatıldı. Ayrı boş oturumda giriş/kayıt görünümü incelendi. Bütün koşullu doğrulama/davet durumları canlı görülmedi. Gerçek referans ve kaynak üzerinden çıkarım ayrı tutulur.

| Kaynak akış | Flutter durumu | Ayrıntılı kaynak sözleşmesi |
|---|---|---|
| E-10 Evim/ev oluşturma | Henüz yok | Ev/davet referans modülü |
| E-11 Üyeler/kendi adını değiştir | Henüz yok | Ev/davet ve yetki eki |
| E-12 Yönetici davet yönetimi | Henüz yok | Ev/davet referans modülü |
| E-13 Link önizleme/kabul | Henüz yok | Ev/davet referans modülü |
| E-14 Ortak görev/ürün | Yalnız açıklayıcı boş durum; gerçek CRUD yok | Ortak veri referansı |
| E-15 Sorumlu/üstlenen/sıra UI | Saf domain var; ortak UI yok | Görev ve ortak veri modülleri |

Cam/yüzen alt çubuk ve native tarih/tekrar kapsülleri tam eşleşmedi; sade Cupertino çubuk ve Flutter popup/action sheet var. Gerçek hatırlatma ve push Flutter'a taşınmadı. Gider/ödeme/ek/bildirim/arşiv ekranları sonraki ürün kapsamıdır; mevcut ekran gibi sayılmaz.

## Bağlantı ve kabul

[Görev](../modules/gorevler.md), [alışveriş](../modules/alisveris.md), [hesap](../modules/hesap.md), [başlangıç](../modules/uygulama-baslangici.md). Swift ekleri [ev/davet](yardimci-referanslar/ev-davet-referansi.md) ve [ortak veri](yardimci-referanslar/ortak-veri-referansi.md). Her AC için gerçek test/manuel/kaynak sınırı [PDD eşleştirmesinde](PDD-ESLESTIRME.md). Görsel inceleme ve koşullu ekran kaydı geçmiş DEV-002/004/009 içindedir. DEV-013 bu sözleşmeyi Flutter odaklı uzlaştırdı; yeni UI veya cihaz testi yapılmadı.

## Evim ve davet akışları — 20 Aralık / EV-15

Hesabım → doğrulanmış hesap → Evim route'u HouseholdPage açar. Evsiz: ev adı, oluştur, link yapıştır, önizleme; evli: ev adı/rol/üye sayısı, üye görünen adları, kendi adını kaydet. Owner aynı route içinde davet listesi/yeni davet/kopyala/paylaş/iptal alanını görür; bu bileşen yapay ayrı ekran sayılmaz. Katılma ve davet iptali ayrı Cupertino onaylarıdır; Vazgeç yazmaz. Server hatası evsiz başarı görünümü yapmaz; retry bulunur.

Native evortak invite linki Hesabım sekmesini açar. Guest/unverified hesap önce giriş/doğrulama yapar; davet yalnız bellekte bekler. Önizleme açık kullanıcı eylemiyle, kabul ayrıca onayla yapılır. Hesap değişimi açık eski ev route'unu kapatır. 320 genişlik, klavye, iptal, yetkiye göre owner menüsü, native link/hesap değişimi widget testleriyle doğrulandı. iOS share/clipboard adaptör çağrıları fake ile kontrol edildi; gerçek share hedefi teslimi ve soğuk native link cihaz kabulü ayrıca bekler.

[Modül](../modules/ev-davet.md) · [EV-15](../prompts/15-ev-davet-flutter.md) · [Gerçek sonuç](../dogrulama/DEV-014.md). Ortak liste alanı hâlâ açıklayıcı boş durumdur; mevcut kişisel kayıtlar eve paylaşılmaz.

## EV-16 kullanıcı bulguları sonrası

Evim aynı kaynağı yenilerken mevcut üye adı görünür; boş üyeler listesine gereksiz geçilmez. Owner'da her diğer üyenin altında Evden çıkar, Ev yönetimi/Evi sil, kullanılmayan davette Geçmişten kaldır bulunur. Üçü ayrı açık Cupertino onaylıdır; Vazgeç yazmaz. Silme açıklaması tüm ev erişimi/davetlerin kapanmasını ve kişisel kayıtların korunmasını belirtir. Üyede yönetim düğmeleri yoktur. Ağ hatasında sonsuz spinner yerine sınırlı bekleme/hata ve Yenile vardır; sonucu belirsiz mutasyon yeniden gönderilmeden önce yenilenir. [DEV-016](../dogrulama/DEV-016.md) otomatik kanıttır; gerçek offline→online tekrar kabulü bekler.

## DEV-017 — kişi yanında eylemler

Kişi adı ve kırmızı Evden çıkar aynı Row içinde solda/sağda; yalnız owner'ın diğer üyeleri için. Sıradan üye kendi adının yanında Evden ayrıl görür. Ayrılma ayrı açık Cupertino onaylı, iptal yazmaz; owner'da bu düğme yok, Ev yönetimi açıklaması evi sahipsiz bırakmayı engeller. 320 genişlik/uzun ad/2x metin ve aynı satır hizası widget ile doğrulandı; yeni bağımsız ekran sayılmaz. [DEV-017](../dogrulama/DEV-017.md).

## DEV-018 kesin ekran sayım sınırı

Dört ana görünüm: TaskPage/Bugün, ShoppingPage/Alışveriş, AccountPage/Hesabım ve HouseholdPage/Evim. İki modal form: TaskEditor ve ShoppingEditor. Bu **6 çalışan görünüm türü**, menü/confirmation/davet satırı/login-register durumlarını ayrı sayıp 15'e tamamlanmaz. E-01…09 ilk fazın akış ID'leridir, ekran adedi değildir. Yeni ev yönetimi/ayrılma mevcut Evim içindedir; ayrı ekran sayılmaz. [Şart raporu](SARTLARA-UYGUNLUK.md).

## DEV-019 — Evimiz alışverişinin açılması

Mevcut Alışveriş sayfasının Evimiz seçimi artık gerçek ortak listeyi açar; yeni bağımsız ekran sayılmaz. Guest/unverified/evsiz/yükleme/erişim hatası kapıları vardır. Ürün editöründe Alan=Evimiz; ekle/düzenle/alındı/yine lazım/sil onayı kişisel arayüz düzenini kullanır. Bekleyen yazı ve cache kopyası açık metinle ayrılır. Pending durumda ikinci yazı kapalıdır; editörden ayrılmak kuyruktaki paketi iptal etmez. Yetki hatasında kişisel alana dönüş mümkündür. Hesap/ev değişimi eski navigator/editörü kapatır. Ortak görev sekmesi henüz açıklayıcı durumdadır; 15 ekran şartı tamamlanmadı.


## Başlangıç HTML prototipi — ek referans

[PROTOTIP-REFERANSI](PROTOTIP-REFERANSI.md) 24 demo gezinme başlığını ve gelecek akışları eşleştirir. Bunlar 24 çalışan Flutter ekranı sayılmaz; 15 ekran hedefi gerçek uygulama envanteriyle değerlendirilir. Güncel Swift görünümü ve kullanıcı kararları korunur.

## DEV-020 ortak görev modu

Mevcut Bugün sayfası Evimiz seçimiyle ayrı gerçek görev kaynağı gösterir; yeni bağımsız ekran sayılmaz. Guest/unverified/evsiz gate ve retry vardır. TaskEditor ortak Alan=Evimiz, tek seferlik tarihli/tarihsiz form; kişisel formun tekrar seçeneği korunur. Kartta gerçek profil adı varsa Yapan görünür; completed düzenleme yerine undo gerekir. Pending Kapat formdan ayrılır, backend paketini iptal etmez. UID/home değişimi eski route'u kapatır; gecikmiş silme onayı yeni modelde çalışmaz. 15 çalışan ekran şartı halen açık.


## DEV-021 aktör seçimi / eylemleri

Mevcut ortak TaskEditor'a Cupertino Sorumlu seçimi eklendi; Sorumlu yok nullable seçim, Vazgeç mevcut seçimi korur. Kişisel formda seçici yok. TaskPage kartında sorumlu/üstlenen/yapan ve ayrı Ben üstleniyorum / Üstlenmeyi bırak düğmesi vardır; daireye basmak completion'dır. Claim düğmesi completion dairesinden ayrı hit alanındadır. Yabancı claim'de üstlen/release gösterilmez. Pending/busy yazmayı kapatır. 320 genişlik/2x testinde Yeni görev düğmesinin eski sabit satır taşması bulundu; metin Flexible ile sarılır, normal görünüm korunur. Bu seçici veya alan durumları yeni bağımsız ekran sayılmaz.

## DEV-022 — bekleyen görev/ürün akışı
Ortak yazı pending olunca çizgi yerine onay bekleniyor açıklaması ve **Bağlantıyı yeniden dene** görünür. Pull-to-refresh de aynı mevcut kuyruğu toparlar. Retry en çok 15 s görünür; dolunca sonuç belirsiz açıklanır, işlem iptal edilmez. Editör Kapat yalnız formu kapatır. Onay beklerken hesapta kalınır; onay kalkınca diğer hesap sonucu kontrol eder. Yeni ekran eklenmez. [Manuel 9](../dogrulama/GOREV-ATAMA-MANUEL-TESTLER.md).

## DEV-023 — ortak tekrar güncellemesi
Mevcut ortak TaskEditor tarih açıkken Tekrar → Tek sefer/Her gün/Her hafta sunar; Vazgeç seçimi korur. TaskPage mevcut tarih etiketinde aralığı gösterir. Tamamlanan parent ve tek açık successor aynı listede ayrı gerçekleşmelerdir; yeni bağımsız ekran sayılmaz. Rotation seçicisi henüz yok. [Gerçek durum](../dogrulama/DEV-023.md).

## DEV-024 — otomatik bağlantı
İnternet geri gelince veya uygulamaya dönünce pending ortak görev/alışveriş için otomatik toparlama denenir; ilk deneme yetmezse aktif uygulamada takip sürer. Kullanıcının normal akışta Bağlantıyı yeniden dene düğmesine basması beklenmez; düğme alternatif kalır, onay gelmeden başarı denmez. Yeni ekran yoktur. [Gerçek sonuç](../dogrulama/DEV-024.md).

## DEV-025 — dönüşümlü görev
TaskEditor günlük/haftalık tarihli ortak görevde Dönüşümlü sıra modalı açar: aktif üyeleri sıraya ekle, oklarla sırala, çıkar, Tamam veya Vazgeç. En az iki kişi gerekir; kayıt ancak ana form Ekle/Kaydet ile gider. Tarih/tekrar kapanınca sıra temizlenir. Kart planlanan sırayı gösterir; modal yeni bağımsız ekran sayılmaz. [Gerçek sonuç](../dogrulama/DEV-025.md).

## DEV-026 — ayrılan üye uyarısı
Açık ortak görev kartında ayrılan sorumlu/sıra üyesi için uyarı ve Sorumluyu değiştir/Sırayı düzenle düğmesi vardır. Mevcut TaskEditor açılır; yeni bağımsız ekran değildir. Tek aktif üye kaldığında sıra kapatılabilir, Kaydet öncesi değişiklik yalnız formdadır. [Gerçek sonuç](../dogrulama/DEV-026.md).

## DEV-027 — hesap ad soyad
Hesabım signed-in Hesabın bölümünde Ad soyad değeri ve Ad soyadı düzenle eylemi; mevcut sheet/header ile tek alan/Kaydet/Vazgeç. UID değişirse eski input gizlenir, kaydetme kapatılır. Modal yeni bağımsız ekran sayılmaz. [Gerçek sonuç](../dogrulama/DEV-027.md).

## DEV-029 — K-05-05 toplu görev düzeltme
Yeni kullanıcı koşulu için domain planı→VM scope/üyelik/stale kontrolü→mevcut revision/batch ile tek save uygulanır. Önizleme/Uygula açıktır; geçmiş/kişisel/sağlam görevler silinmez/değişmez. Sıra filtrelenir, yetersiz sıra kapanır ve ayrılan sorumlu güncel kişiye atanır. Hedefli kanıt ve yeni manuel kabul ayrıdır; rules/şema/rol ve altı online yol aynı, 15+15/final açık. [Güncel sözleşme ve sonuç](../dogrulama/DEV-029.md).


## DEV-030 — Görev zili
Bugün → zil → hesap+cihaz anahtarı, izin/durum/sayı/hata, Durumu yenile, iOS Ayarlar, Kapat. Görevler izin reddinde kullanılabilir; scope değişimi mevcut SessionApp navigator yenilemesiyle eski modalı kaldırır. Modal 15 ekran şartını doldurmak için sayılmadı. [Manuel kabul](../dogrulama/DEV-030.md).


## DEV-031 — Masraf paylaşımı
Evim içindeki Masraflar → Masraf paylaşımını hesapla ayrı çalışan sayfa açar. Toplam, eşit/özel, gerçek üyeleri seçme, özel pay, Hesapla ve sonuç/toplam vardır. Geri taslağı atar; üyelik kaybında kişileri gizler. Bağımsız hesaplama sayfasıdır; kalıcı gider listesi/detay/ödeme ekranı değildir. [Tam alan/hata/kabul](../modules/masraf-paylastirma.md).


## DEV-032 — Masraflar ana sekmesi
Alt çubuk Bugün/Alışveriş/Masraflar/Hesabım. Masraflar kartı mevcut paylaştırmayı açar; guest/verify/evsiz kullanıcı Hesabım'a gider. Davet bağlantısı index=3 Hesabım'ı açar. Evim kısayolu korunur. [Alan/test/sınır](../dogrulama/DEV-032.md).

## DEV-033 — Güncel finans ekranları
Masraflar ana sekmesi artık gerçek gider ve kişi bakiyelerini listeler; ayrıca Masraf ekle/düzenle formu ve ayrı Masraf detayı (paylar/ödemeler/tarihçe/dönem) çalışır. Ödeme tutarı dialogu, onay popup'ı ve ekle/düzenle varyantları ayrı ekran sayılmaz. Önizleme hesaplayıcısı korunur. Katılımcı/payer güncel üyelikten; ev/hesap kaybında eski route scope'u kapanır. Loading/error/empty, geçerli önizlemeden sonra save, iptal ve başarısız yazıda form koruma, 320/2x finans widget kanıtı [DEV-033](../dogrulama/DEV-033.md).

Muhafazakâr görünüm envanteri: önceki 6 + hatırlatma ayar sayfası + paylaşım hesaplayıcısı + Masraflar listesi + gider editörü + gider detay = **11 tür**. Bu 15 çalışan ekran şartının tamamlandığı beyanı değildir. Akışın alan/eylem/yetki/hata sözleşmesi [tek finans modülünde](../modules/masraflar.md).

## DEV-034 — HTML kaynaklı dört gerçek ekran hedefi
[KALAN-PLAN E01…E15](KALAN-PLAN.md) güncel sayım ve navigasyon sözleşmesidir. Gerçek mevcut sayı 11; planlanan E12 görev ayrıntısı/gerçekleşme geçmişi, E13 alıcıya özel bildirim merkezi, E14 karşılıklı yönetici devri, E15 salt okunur ev arşivleridir. Her biri erişilebilir bağımsız kullanıcı amacı ve gerçek veri işlemleriyle uygulanacak. Yeni onay popup'ı/rol durumu/sekme kopyası sayılmaz. Bildirim tercihi mevcut ayar ekranını genişletir; ayrı ikinci ayar ekranı diye sayılmaz. Mevcut dört alt sekme korunur. İlk eski DEV-030 notundaki modal saymama, son DEV-033 envanterindeki bağımsız Scaffold/işlev incelemesiyle ayrıntılandırılmıştır; finalde 15 görünümün hepsi kaynak+navigasyon+kabul kanıtıyla tekrar doğrulanır.

DEV-035: Evim başarısız ayrılma/çıkarma/silmede gerçek Repository mesajını Tamam ile kapanan uyarıda hemen gösterir; hata satırını aramak gerekmez. Başarı/iptal/eski scope uyarı açmaz; yeni ekran sayılmaz. [Kanıt](../dogrulama/DEV-035.md).

## DEV-036 — E12 çalışan görev ayrıntısı
Bugün kartında Ayrıntılar → TaskDetailPage; ortak listede Görev geçmişi → son 100 olay → aynı detay route'unun seçili taskId'si. Silinen görevin saklanan olayları açılır; kişi/tekrar/sıra/işlemler, legacy/pending/hata/iptal/scope/320-2x kontrolleri [modül ve kanıtta](../dogrulama/DEV-036.md). Aynı sayfanın liste/seçim durumu ikinci ekran sayılmadı; gerçek envanter 12/15. Kişisel görev ayrıca sunucu geçmişi varmış gibi sunulmaz.

## DEV-038 — E13 Bildirimler
Hesabım → Bildirimler; hesap kategorileri, yüklenenlerde okunmamış sayısı, canlı ilk sayfa/eski cursor sayfaları, okundu/gizle/iptal/geri göster ve güncel yetkiyle görev/masraf/Evim linki. Yerel zil kaldırılmadı, cihaz alarmına ayrı giriş var. Tercih bölümü ikinci ekran sayılmaz. **13/15 ekran türü**; [akış/320-2x/kapsam ve kanıt](../dogrulama/DEV-038.md).

DEV-039 UI: Hesabım profilinde isim yanında küçük Düzenle ve gereksiz Hesabın başlığı kaldırıldı. Belirgin bildirim satırı ile Bugün rozetli zili aynı NotificationEntry/guard merkezini açar; inbox olmayan hesapta zil yerel alarmı açar, mevcut alarm merkezden ayrı erişilir. [Hedefli kanıt](../dogrulama/DEV-039.md). Envanter 10/13 değişmedi.

## DEV-040 — E14 yönetici devri
Evim → Yönetici devri ayrı çalışan ekran; yönetici aktif başka kişiyi seçer/teklif eder/iptal eder, yalnız hedef kabul/reddeder. Her yazı açık onay/Vazgeç; server sonucu gelmeden rol değişmez. Üyeler bekleyen/terminal durumu okur. Bildirim aynı ekranda kendi source talebine odaklanır. Loading/error/empty/cache/late erişim kaybı, yenile ve 320/2x akışı testli. Yönetim dönemi değişince Evim eski davet kartlarını yeniler. [Sözleşme](../modules/yonetici-devri.md) · [kanıt/manuel bekleyen](../dogrulama/DEV-040.md). **11/14**, rol varyantları/dialoglar ayrıca sayılmaz.

## DEV-041 — Mevcut finans ekranlarının tamamlanması
Masraflar içinde bağımsız şablon kartları ve ev/taraf/durum filtreli canonical ödeme/düzeltme listeleri; her kayıt doğru masrafa gider. İstek/karşı taraf filtreleri yalnız düzeltmeleri, borçlu/alacaklı filtreleri yalnız ödemeleri sorgular. Masraf ayrıntısı V1'de güvenli hazırlama/ilerleme/ilgili kayıt için durdurma, aylıkta şablon yönetimi, ayrı correction geçmişi sunar. Eski giderden Sonraki ay aynı hedef dönemi tekrar açar; şablon kartı son hazırlanmış ayın sonrasını açık eylemle açar. 320/2x, sheet kaydırma/Vazgeç, server hata/UID/late ve boş durum testli. Yeni bağımsız ekran sayılmadı: **14/14**. [Tek manuel paket](../dogrulama/FINANS-V2-MANUEL-TESTLER.md).

DEV-042: Masraflar kompakt kart/borç-alacak özeti ve ikon yenile; chip yığını yerine Kişi ve Durum alanları. Varsayılanlar Herkes ve Tüm durumlar; filtrelerin backend anlamı korunur. Bildirim listesi/sayfalama önce, hesap tercihleri/cihaz alarmları sonra. [Görsel kontrol/kanıt](../dogrulama/DEV-042.md).

## DEV-043 — E15 salt okunur ev arşivleri
Hesabım→Ev arşivleri aktif ev bulunmadan da açılır. Arşiv seçimi, kategori seçimi ve açılır ayrıntılar tek kullanıcı amacı/ekran sayılır. Son üyede Evim→Evi arşivle açık Arşivle/Vazgeç onayı; kaynaklar silinmez. 320/2x/UID değişimi/boş/hata/yenile testli. Yeniden aç/paylaş/export/finans işlem düğmesi yok. [Tek güvenli manuel](../dogrulama/EV-ARSIVI-MANUEL-TESTLER.md); gerçek ana ev kapatılmaz. Canlı rules yayını açık kullanıcı onayıyla tamam; teknik envanter15/15, manuel kabul bekler.

## DEV-044 — Genel UI ve beş sekme
Bugün/Alışveriş/Masraflar/Evim/Hesabım; Evim mevcut E06 amacını tekrar kullanır, ekran sayısını artırmaz. Kişisel/ortak kapsam, hesap/davet ve UID geçişi korunur. Ortak sakin açık/koyu yüzeyler, gerçek liste özetleri ve öncelikli eylemler; [UI özeti](../modules/arayuz-deneyimi.md), [kontrol/manuel kabul sınırı](../dogrulama/DEV-044.md). Teknik15/15 aynı.

DEV-045: E06 Evim ana görünümünde yalnız özet/üyeler ve kısa yönler; Ev ayarları ile owner-only Ev davetleri ayrı alt route olur. Hesabım profil/tercih/ev-geçmiş/yerel açıklama/çıkış sırası. Yardımcı route sayısı envantere eklenmez. [Son görünüm ve gerçek kontrol](../dogrulama/DEV-045.md).

DEV-046: Ödeme geçmişi Kişi/Durum seçimleri alttan açılan işaretli listeler; görev/masraf ayrıntısı başlık/durum/bilgi/işlem/geçmiş hiyerarşisinde okunur. Aynı kayıt hedefleri/işlemler/15-15 sayımı korunur. [Kanıt ve kapsam](../dogrulama/DEV-046.md).


## DEV-047 — Gider fişi
Masraf ayrıntısına Fiş kartı; ev arşivindeki gider genişletmesinden salt okunur fiş paneli. Ekle/iptal/hata/yarım işlem/yenile/görüntüle/creator açık kaldır onayı [EV-45](../prompts/45-gider-fisi.md). Önizleme yeni ekran sayılmaz;15 ekran korunur. Canlı kurulum tamam; manuel kabul bekler.


## DEV-048 — Fiş görünürlüğü
Başlık/tutar→belirgin fiş kartı→masraf bilgileri. Ana eylem ekle/görüntüle/gizle; creator kaldırması seçenek menüsü+açık onay. Yeni masrafta varsayılan kapalı kayıt-sonrası fiş seçimi yalnız ACK sonrası bir kez açılır; iptalde gider korunur. Listede yalnız gerçek ready fiş için simge. [Sözleşme](../prompts/46-fis-gorunurlugu.md);16/15 aynı.


## DEV-049 — Masraf belgesi ve inceleme
Fiş etiketleri Belge oldu; kaynak seçimi Fotoğraflar/Dosyalar. Belgeye basınca tam ekran görsel pinch/pan/çift dokunma/sığdır veya iOS PDFKit sayfa/zoom. Kapatınca masraf korunur; scope kaybında view temizlenir. Yeni bağımsız öğretmen ekranı sayılmaz. [Akış ve kanıt](../dogrulama/DEV-049.md).
