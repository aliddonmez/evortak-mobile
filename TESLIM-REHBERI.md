# EvOrtak — Güncel normal teslim rehberi

Normal teslim belgelerinin giriş noktası [Teslim belgeleri rehberi](docs/teslim-belgeleri/README.md), dosya kapsamı [teslim içeriği](docs/teslim-belgeleri/11-teslim-icerigi.md) belgesidir. Kaynak kod, testler, backend/platform dosyaları ve gerçek doğrulama kayıtları bu kapsama göre değerlendirilir. Deneme amaçlı birleşik prompt dosyası veya deneme ZIP'i teslim gereği değildir.

Aşağıdaki önceki aşama notları kayıt bütünlüğü için korunmuştur. Güncel normal teslim okuma sırası ve dosya seçimi yukarıdaki rehberden başlar; eski aşama sayıları güncel envanter yerine kullanılmaz.

---

# EvOrtak — Proje ve teslim düzeni

20 Aralık 2026 · DEV-018 güncel denetimi. Tek çalışma kökü bu Flutter projesidir. Kısa ana README kullanıcı tercihiyle başlık/tek cümle olarak kalır.

## Okuma ve kayıt düzeni

[Belge dizini](docs/README.md) → [başlangıçtan rehber](docs/GERIYE-DONUK-TAMAMLAMA.md) → 01…07 → modüller → [küçük promptlar](docs/prompts/kumeler/README.md) → [kod/test izi](docs/PDD-ESLESTIRME.md) → [güncel şart denetimi](docs/SARTLARA-UYGUNLUK.md).

lib/test/platform/tool uygulamaya; docs güncel teslim sözleşmesine aittir. Gerçek DEV kayıtları docs/prompts ve docs/dogrulama'da korunur. Öğretmen ZIP'i, özel kaynaklar, eski sözleşme snapshot'ları, yerel ortam seçenekleri ve kullanıcı verisi teslim dışında kalır. Yeni işi koddan önce yaz; eski geriye dönük belgeyi gerçek hazırlanma tarihiyle işaretle.

## Mevcut ilerlemenin belge kontrolü

- [x] 12 UR / 51 K / 8 DR; amaç, mimari, veri, UI, erişim ve altı mevcut Flutter modülü.
- [x] 17 küme / 58 küçük prompt / 93 AC; geçmiş gerçek görev ile güncel yeniden geliştirme sözleşmesi ayrı.
- [x] 39 lib ve 84 testin gerçek ad/satır bağlantısı; 114 demo rules sonucu ayrıca.
- [x] Hesap 9 adım kullanıcı kabulü; yeni üyelik/ayrılma/offline tekrar kabulü ayrı açık.
- [x] Temiz checkout generated Firebase hazırlığı; iOS normal imzalama/Keychain; gerçek ve fake kanıt sınırı.
- [x] DEV-018'de kaynak/kişisel veri/Swift mutasyonu veya deploy yapılmadan belge tutarsızlıklarının giderilmesi.

## Nihai teslim için açık işler

- [ ] 15 anlamlı online yapı için tam alan/ilişki/CRUD/yetki/sorgu/index tasarımı ve gerçek karşılık; mevcut dört ev/davet yolu yetmez.
- [ ] 15 farklı çalışan ekran; mevcut dört ana sayfa ve iki modal editör 15 değildir.
- [ ] Kişisel/ortak görev ve alışveriş merkezi backend/eşitleme; bugün görev/ürün UID JSON'da.
- [ ] Planlanan finans/ödeme/ek/bildirim, borçla ayrılma/devir/salt-okunur arşiv kapsamları.
- [ ] Yeni ev/ayrılma/gerçek bağlantı kesme-açma ve native link/paylaşım manuel kabulü.
- [ ] Git nihai teslim: aşağıdaki kullanıcı yetkili ara sürüm paketi final rapor/sunum ve son teslim kabulünün yerine geçmez.
- [ ] Excel proje bildirimi ve kesin nihai teslim tarihi kullanıcı bilgisiyle teyit edilmeli; 10 Aralık tarihi proje bildirimidir.

## Paketleme ve güvenlik

Final paket hazırlanırken .git/build/SDK/cache/IDE/cihaz verisi/.env/servis hesabı ve yerel Firebase seçenekleri/plist dışarıda kalır. Gitignore bir ZIP'i otomatik filtrelemez. SDK seçenekleri eksik temiz checkout, yetkili geliştirici tarafından hazırlanır; runtime fallback eksik importu çözmez.

iOS simülatör build/kurulum mevcut; Android isteğe bağlı ve test edilmedi. Bu denetim final ZIP, commit/push, deploy veya harici başvuru yapmadı. [Gerçek sonuç](docs/dogrulama/DEV-018.md).

## DEV-033 güncel teslim farkı
[Masraflar sözleşmesi](docs/modules/masraflar.md), [PDD kaynak izi](docs/PDD-ESLESTIRME.md), [test/native kanıt](docs/dogrulama/DEV-033.md), [bekleyen manuel paket](docs/dogrulama/MASRAFLAR-MANUEL-TESTLER.md). 7 online yapı/11 muhafazakâr görünüm türü vardır; ilk tarihli 4/6 envanteri artık güncel sayı değildir. 15+15/Git/nihai teslim tamamlanmadı. Fiş/Storage kullanıcı kararıyla ertelendi, kart/ücretli plan açılmadı. Ödeme/proof/guard aynı giderin parçalarıdır, sayıyı doldurmak için bağımsız koleksiyon sayılmaz.

## DEV-034 — Güncel final hedefi
[KALAN-PLAN](docs/KALAN-PLAN.md) esas alınır: 7 mevcut+8 hedef yapı, 11 mevcut+4 hedef ekran; her biri gerçek kaynak/backend/navigasyon/yetki ve kabul kanıtıyla envantere girecek. Fiş/kart/Blaze durumu aynı. Son fazda bütün UR/K/DR, gerçek 15+15, kaynak–PDD–test ve Git/rapor/sunum birlikte denetlenir; yalnız sayıya ulaşmak final kabul değildir. Bu tur [belge denetimi](docs/dogrulama/DEV-034.md) yapıldı, uygulama veya uzak depo değişmedi.

DEV-036: görev ayrıntısı ve D08 backend geçmişi uygulandı; [kanıt](docs/dogrulama/DEV-036.md) ve [bekleyen manuel paket](docs/dogrulama/GOREV-AYRINTISI-GECMIS-MANUEL-TESTLER.md). Gerçek **8 online yapı/12 ekran türü**; 15+15/final teslim açık. Teknik state-marker ve history liste/detay durumları sayıyı artırmaz.

## Kullanıcı yetkili GitHub ara sürümü — DEV-040 sonrası

Kullanıcı mevcut ilerlemenin `aliddonmez/evortak-mobile` deposuna gönderilmesini açıkça istedi. Bu paket Flutter kaynakları, iOS/Android proje iskeleti, kilitli bağımlılıklar, Firebase rules/indeksler, gerçek testler/araçlar ve özgün PDD/karar/kabul belgelerini içerir. Doğrulama belgelerinin bağlantılı sekiz `*-sonuclar.json` özeti de dahildir. SDK/build/önbellek/kişisel kayıtlar/bağlantı seçenekleri/servis anahtarları/özel arşiv ve öğretmenin örnek ZIP'i dahil değildir. Yereldeki bu dosyalar silinmez.

Güncel durum: **11 online yapı/14 ekran**, 39 küme/144 prompt/238 AC. DEV-040 manuel 1–8 kullanıcı kabulü geçti; iki cihaz yarışı bekliyor. Finansın sonraki bağımsız şablon/ödeme/düzeltme şeması henüz başlamadı. Önceki tarihli envanterler o aşamanın kaydıdır; final 15+15 veya öğretmen kabulü iddia edilmez. [Güncel belge dizini](docs/README.md), [kurulum](docs/CALISTIRMA.md), [şart denetimi](docs/SARTLARA-UYGUNLUK.md) esas alınır.

Temiz checkout'ta yerel Firebase seçenekleri yeniden hazırlanmalıdır; özel bağlantı dosyaları Git'te olmadığı için bunlar hazırlanmadan `main.dart` derlenmez. Android dosyaları platform iskeletidir; Android Firebase/cihaz kabulü yapılmış sayılmaz.

## DEV-041 güncel ara aşama
Finans V2 tamamlandı; 14 yapı/14 ekran, 40 küme/151 prompt/256 AC. [Göç/para sözleşmesi](docs/modules/finans-v2.md), [gerçek kanıt](docs/dogrulama/DEV-041.md), [tek manuel](docs/dogrulama/FINANS-V2-MANUEL-TESTLER.md). Manuel ve modül sonu GitHub push onayı bekler; önceki ara commit 645e6be yeni finansı içermez. Fiș/sonraki arşiv/final şartlar açık. Özel yapılandırma/veri/anahtarlar paylaşım dışında kalır.

DEV-043: D12/E15 kod/test/imzalı sürüm ve açık onaylı canlı rules yayını tamam. Sade dokuz adımlı manuel arşiv testi kullanıcı bildirimiyle geçti. Teknik envanter 15 yapı/15 ekran; final rapor/sunum/fiş/koşullu kabul şartları tamamlandı sayılmaz. [Kanıt](docs/dogrulama/DEV-043.md), [güvenli manuel](docs/dogrulama/EV-ARSIVI-MANUEL-TESTLER.md). Onaysız push yok.

DEV-044 güncel: Arşiv kullanıcı kabulü ve9261e42 gönderimi tamam. Genel UI kullanıcının yeni talebiyle uygulandı;43 küme/165 prompt/281 AC ve15/15 aynı. [Gerçek test/native/veri kanıtı](docs/dogrulama/DEV-044.md), [kısa görsel kabul](docs/dogrulama/GENEL-UI-MANUEL-TESTLER.md). Final teslim aşaması ve yeni UI GitHub gönderimi başlatılmadı; eski tarihli envanter/bekleme notları kendi aşamasını anlatır.

DEV-045: Evim/Hesabım ayrılmış ayar düzeltmesi hazır;44/168/287,15/15 aynı. [Son gerçek kanıt](docs/dogrulama/DEV-045.md). DEV-044/045 görsel kabul ve GitHub onayı bekler; final teslim değildir.

DEV-044/045 son UI görünümü kullanıcı tarafından kabul edildi; paylaşılabilir kod/test/PDD belgelerinin GitHub gönderimine açık talimat verildi. Önceki bekleme notları kendi aşamasının tarihçesidir; final teslim/koşullu test kabulü ayrı kalır.

DEV-046: Filtre/ayrıntı UI düzeltmesi hazır;45/172/295,15/15 aynı. [56 hedefli test ve gerçek sürüm kanıtı](docs/dogrulama/DEV-046.md). Yeni görsel kabul/GitHub onayı bekler; final teslim değildir.

DEV-046 son görünüm kullanıcı tarafından kabul edildi; UI kod/test/PDD belgelerinin GitHub gönderimine açık talimat verildi. Önceki bekleme notları kendi aşamasının kaydıdır; final teslim/koşullu kabuller ayrı kalır.
