# EvOrtak — Kalıcı geliştirme kuralları

Bu kurallar her geliştirmede uygulanır. Kullanıcının mimari ve kalite kurallarını yeniden hatırlatması beklenmez. Ürün Flutter/Dart ile geliştirilir; App Store hedefi korunur. Güncel kapsam için önce `docs/README.md`, `docs/teslim-belgeleri/README.md` ve tek ana `docs/prompts/README.md` dosyasını oku. Eski arşiv teslim dışıdır.

## Ders şartlarına öncelik ve her adımda kontrol

- Güncel teslim giriş noktası `docs/teslim-belgeleri/README.md`. Kullanıcı belge gönderisinden sonra DEV-051 kaynak/testinin de GitHub gönderimini açıkça istedi. Bu gönderim için8 dosyada60 hedefli test ve analiz geçti; eski kayıtlardaki push bekliyor satırları kendi aşamasıdır. Kişisel iOS imza/biçim farkları ve özel deneme paketleri dahil edilmez. Sonraki işler için otomatik push yetkisi yok.

- DEV-051 aktif: Ali telefon/Saner simülatör tekrar yarışında liste kilitlendi. EV-49 koddan önce2P/5AC; VM geçici FormatException sonrası feed kapatmaz, geçerli rollback ile toparlar; terminal SDK yetki/yenileme ve veri/scope koruması sürer.60 farklı hedefli test/temiz analiz; native ve kullanıcı tekrarı docs/dogrulama/DEV-051.md.50/188/333;16/15 aynı. Backend/para değişmedi. Kullanıcı üçüncü tekrar yarışını geçti bildirdi: yaklaşık1sn geçici hata/bekleme ekranı ardından otomatik toparlanıyor. Kullanıcı4–6 görev/alışveriş ve finans/devir iki cihaz paketlerini de geçti bildirdi; diğer OS/PDF/arşiv-davet koşulları ayrıca açık. Push onayı yok.

- DEV-050 v1.2: Önce EV-48; Cupertino kaldırma onayı korunur. Kullanıcı menüyü kaba bulduğundan aynı AC48.5 koddan önce revize edildi: renkli kutu yok, tek yüzey/ince simge/normal metin.2 hedefli test, açık menü görsel incelemesi, temiz analiz, imzalı native güncelleme/7 kişisel hash geçti. Backend/para/yetki değişmedi; geniş test yok.49/186/328;16/15 aynı. Kanıt docs/dogrulama/DEV-050.md; kullanıcı v1.2 görünümünü kabul etti ve DEV-047…050 belge/UI kod-test-belge paketinin pushunu açıkça yetkilendirdi. Sonraki işler otomatik push yetkisi taşımaz.

- DEV-049 aktif: EV-47 koddan önce4P/10AC. Kullanıcı fiş/fatura/belge ve tam ekran dokunmatik zoom istedi. Tek JPEG/PNG/PDF≤1MiB, PDF20sayfa/şifresiz yerel PDFKit, Fotoğraflar/Dosyalar seçimi; eski11 alan/receipt yolları/para/yetki/500 toplam bütçe korunur. Yeni ekran/veri sayılmaz;16/15,48 küme/184P/323AC. 49 farklı Flutter/40 PDF+80 ek demo/8 gerçek PDFKit parser/temiz analiz/normal imzalı iOS ve7 hash doğrulandı; canlı exact MIME-only değişiklik yayında. Tek4 manuel kabul docs/dogrulama/BELGE-MANUEL-TESTLER.md bekler; sonraki faz/onaysız push yok.

- DEV-048: Kullanıcı fiş manuel testlerini geçti bildirdi; şimdi EV-46 ile başlığa yakın fiş kartı, kaydet sonrası opsiyonel seçici ve tek sınırlı ready-metadata sorgusuyla liste işareti yetkili. Görsel otomatik indirme/para/fiş sahipliği değişmez.47 küme/180P/313AC;16 yapı/15 ekran aynı.38 hedefli Flutter/28 sorgu+80 fiş demo kontrolü/temiz analiz/imzalı native7 hash ve canlı dar sorgu kuralı doğrulandı; Storage release değişmedi. Sonuç docs/dogrulama/DEV-048.md, yeni4 kullanıcı kontrolü ve push onayı bekler. Eski geniş regresyonu gerekmeden tekrarlama.

- DEV-047 aktif: Kullanıcı yalnız gider fişini Firebase Storage Iowa/us-central1 ile yetkilendirdi. Önce EV-45; eski fiş ertelemesi/no-Blaze bu iş için güncellendi, diğer ücretli servisler yok. Kart/faturalandırma etkinleştirmesi kullanıcı adımı; canlı depo/rules doğrulanmadan canlı hazır denmez. Galeri JPEG/PNG≤1MiB, tek ek, private erişim, creator ekleme/kaldırma, aktif üye/arşiv sahibi okuma; toplam proje yükleme bütçesi500 rezervasyon/500MiB (silme iade etmez), fatura sert limiti değildir. Yerel kod/test/belge hazır:49 farklı Flutter/80 fiş backend/327 ilgili backend, temiz analiz/imzalı iOS kaldırmadan güncelleme;7 kişisel JSON aynı. Kullanıcı Blaze/Iowa bucket kurdu; iki rules yayını, source checksum, cross-service rol ve anonim403 doğrulandı.16 yapı/15 ekran; fiş manuel paketi kullanıcı bildirimiyle geçti; eski koşullu iki cihaz/OS ayrıca açık. Doc DEV-047 ve canlı JSON kaynak; bütçe uyarısı henüz yok. Onaysız push yok.

- DEV-046: Kullanıcı ödeme geçmişi Kişi/Durum ve görev/masraf ayrıntı UI iyileştirmesi istedi. Önce EV-44; gerçek filtreler aynı alt seçim paneli, okunur bilgi/eylem kartları. Son kanıt docs/dogrulama/DEV-046.md;45 küme/172P/295AC,15/15 aynı. Önceki UI fac20d7 ile gönderildi; DEV-046 son görünümü kullanıcı tarafından kabul edildi ve bu UI kod/test/belge paketinin pushu açıkça yetkilendirildi. Final faz veya sonraki modüllerin pushu otomatik yetkili değildir. Backend/para/OS kararı değişmez.

- DEV-045: Kullanıcı Evim/Hesabım için HTML’deki ayrılmış ayar düzenini özellikle istedi. Evim overview→owner davetleri/ev ayarları alt route; Hesabım profil→tercih→ev-geçmiş→yerel bilgi→çıkış. Aynı VM/Repository/iş kuralları ve15/15 korunur;44 küme/168P/287AC. Son kanıt docs/dogrulama/DEV-045.md; kullanıcı son görünümü kabul edip DEV-044/045 UI kod/test/belgelerinin pushunu açıkça yetkilendirdi. Bu yetki gelecekteki modüllere otomatik push veya final fazını başlatma izni değildir.

- DEV-044: Kullanıcı bütün UI’ın HTML Evim/Bugün referansıyla sade ve kullanıcı odaklı geliştirilmesini açıkça istedi. Bu talep eski “tasarımı değiştirme” sınırının bu işteki yetkisidir; iş kuralları/şema/para değişmez. Koddan önce EV-42; ortak tema ve beş sekme (Bugün/Alışveriş/Masraflar/Evim/Hesabım), Hesabım enum indeksi4. Arşiv9261e42 kullanıcı onayıyla gönderildi. Güncel kanıt docs/dogrulama/DEV-044.md; görsel kabul ve push için yeni onay bekler; sonraki final fazını kendiliğinden başlatma. 43 küme/165 prompt/281 AC, teknik15/15 aynı.

- DEV-034 ile kullanıcı HTML referanslı plan sırasını benimsedi. Güncel durum için `docs/teslim-belgeleri/12-pdd-denetimi.md` dosyasını kullan. Yeni kapsamda güncel faz/gerçek-hedef envanter ve veri koruma kapısını esas al; 8 hedef yapı/4 hedef ekranı uygulanmadan mevcut sayıya ekleme. DEV-038 ile kullanıcının açık yeni modül talebi üzerine bildirim merkezi/hesap tercihleri uygulandı; DEV-038 kullanıcı test kabulü geçti; DEV-039 UI geri bildirimi uygulandı. Kullanıcının açık yeni talebiyle DEV-040 karşılıklı yönetici devri tamamlandı. DEV-040 manuel 1–8 kullanıcı bildirimiyle geçti; iki cihaz yarışı ayrı bekler. Kullanıcı DEV-041 ile Faz 4–5 finansı tek modül olarak yetkilendirdi ve uygulandı. Finans manuel testleri kullanıcı bildirimiyle geçti; iki cihaz/gerçek OS bekler. DEV-042 finans/bildirim UI sadeleştirmesi kullanıcı tarafından istendi; kullanıcı görsel kabulü geçti. Finans/UI ed40ecb ile kullanıcı onayıyla gönderildi. Kullanıcı DEV-043 ev arşivini yetkilendirdi; kod/demo test/native hazır. İlk otomatik inceleme somut yayın onayı istedi; kullanıcı “evet etkinlestir” diyerek onayladı ve yalnız Firestore rules yayını başarıyla tamamlandı. Gerçek envanter 15 yapı/15 ekran; final öğretmen kabulü değildir. Güncel kanıt docs/dogrulama/DEV-043.md; arşivin sade dokuz adımlı manuel paketi kullanıcı bildirimiyle geçti. İki cihaz yarışı ayrıca açık; sonraki aşama ve GitHub push başlatılmaz. V1/V2 canonical geçiş sözleşmesi docs/modules/finans-v2.md; aktif V2 eski snapshot’a döndürülmez. DEV-037 eski kaybolma bulgusu ayrı açık, çözüldü sayılmaz. Masraf kabulü bildirildi, koşullu iki cihaz/gerçek OS kabulü ayrıdır; finans şema geçişi o kabul ve ayrıntılı güvenli migration/test sözleşmesinden önce başlamaz. Kart/Blaze açılmaz, fiş ertelemesi sürer.

- Kullanıcının birincil hedefi, öğretmene sunulacak ve notlandırılacak proje ödevini şartlara uygun tamamlamaktır. Özellik seçimi ve önceliklendirmede öğretmenin özgün proje duyuruları ve Flutter PDD örneği esas alınır; Swift ve HTML yardımcı ürün/tasarım referanslarıdır, ödev şartlarını değiştirmezler. Örneğe özgü teknoloji/renk gibi tercihler zorunlu ders şartıyla karıştırılmaz.
- Her anlamlı geliştirmeden önce ilgili öğretmen şartını `docs/teslim-belgeleri/12-pdd-denetimi.md`, ürün UR/K/DR koşulunu, güncel kararları ve PDD sözleşmesini karşılaştır. Yeni kapsamda küçük prompt/ölçülebilir AC koddan önce gelsin. Gereksiz veya notlandırma şartıyla çelişen özellik için sapmayı açıklamadan ilerleme.
- Adım sonunda ilgili şart → gereksinim → prompt/AC → kod → gerçek kontrol/sonuç zincirini, mimari/veri/yetki sınırlarını ve değişen teslim belgelerini kontrol et. Uygulanan anlamlı veri yapısı/çalışan ekran sayısını ancak gerçek değişiklik varsa güncelle; taslak, demo, enum veya aynı ekranın durumlarını sayıyı doldurmak için kullanma. Git/teslim gerekliliklerini unutma; izinsiz commit/push/bildirim yapma.
- Kullanıcıya her anlamlı geliştirme sonucunda kısa bir “Şart/PDD kontrolü” durumu ver: bu adımın uyumu, gerçek kanıtı ve önemli kalan şart/engel. Kontrolün kapsamını belirt; tek adımın uygunluğu bütün projenin final şartlarını karşıladığı veya öğretmen kabulü/not garantisi olduğu anlamına gelmez. Yapılmayan testi geçti sayma. Kullanıcının tekrar hatırlatmasını bekleme.
- Kontrol işin parçasıdır; arka planda sürekli çalışan ayrı bir otomasyon kurulmuş gibi anlatma. Bu süreç talimatı kendi başına tam yeniden denetim veya yeni ürün geliştirme başlatmaz.

## MVVM ve sorumluluklar

- Sade MVVM + Repository kullan. Görev, alışveriş, gider/ödeme, hesap ve ev üyeliğinin sorumluluklarını ayır.
- View/widget yalnız sunum, etkileşim ve geçici form durumunu yönetsin. Dosya, Firebase, yetkilendirme ve iş kurallarını widget içine koyma.
- ViewModel ekran durumunu ve kullanıcı işlemlerini koordine etsin. UI'a yalnız kayıt ve yükleme/hata/işlem durumunu sunsun.
- Tekrar planlama, dönüşümlü sıra, borç/pay hesaplama ve eşitleme kurallarını ayrı, test edilebilir domain sınıfları/fonksiyonlarında tut. UI ile aynı kuralı ikinci kez uygulama.
- Veri erişimini Dart arayüzleri ve repository uygulamalarıyla ayır. UI dosya/Firebase yolunu bilmesin. Somut bağımlılıkları uygulamanın başlangıcında bağla.
- Mevcut durumda `ChangeNotifier` kullanılıyor. Gerekçeli ihtiyaç olmadan durum yönetimi paketini/mimariyi değiştirip ikinci bir düzen kurma.
- Yeni özellikten önce mevcut sorumlulukları incele; gereken küçük düzenlemeyi özelliğin parçası olarak yap. Dev widget/ViewModel, gereksiz soyutlama, tekrarlanan iş kuralı veya varsayımsal ihtiyaç için katman üretme.

## Veri, güvenlik ve eşitleme

- Mevcut kayıtları koru. Model/şema değişikliğinde eski sürümden okuma, veri göçü, hata ve geri alma davranışlarını doğrula. Repository kullanımı veri göçünü kendiliğinden çözmez.
- Bozuk/okunamayan kaydı boş liste sayıp üzerine yazma. Kaydetme hatasını başarı olarak sunma; önceki geçerli veriyi koru.
- Kişisel, hesap ve ev verilerini ayrı tut. Misafir/eski kişisel kayıtları otomatik ortak eve taşıma. Hesap/ev değişiminde eski kaynağın görünmesini veya yanlış kaynağa yazmayı engelle.
- Ortak özelliklerde kullanıcı/ev sahipliği, işlem yetkisi, üyelik kaybı, offline durum ve eşzamanlı işlem etkilerini birlikte ele al.
- Backend yetkisini yalnız ekran/düğme gizleyerek uygulama. Para, görev sırası ve tek kullanımlık davet gibi geçişlerde atomiklik, yinelenen istek ve çakışma kurallarını backend'de doğrula.
- Sırları, oturum/davet token'larını ve kişisel verileri günlük/teslim belgelerine koyma.

## Tasarım ve aktarım

- Kullanıcının DEV-039 UI tercihi: yeni/değişen ekranlarda gereksiz tekrar başlıklarını ve büyük ikincil eylemleri azalt; ana işlemleri görünür ve tutarlı konumlandır. Küçük görsel düğmenin erişilebilir dokunma alanını koru. Uzun ad/320/2x ve yeni gezinme yolunu hedefli kontrol et; bu talep genel tasarımı izinsiz baştan yazma veya her tur tüm UI testlerini tekrarlama değildir.

- Mevcut Swift görünümü ve davranışı referanstır. Flutter'a geçiş gerekçesiyle tasarımı sadeleştirme veya varsayılan Material görünümüyle değiştirme. Renk, hiyerarşi, kart, düğme, form ve navigasyon düzenini koru.
- Kullanıcı tasarım değişikliği istemedikçe yeni tasarım üretme. Platform farkını ve gerekli sapmayı açıkça kaydet.
- Swift kaynakları salt okunur referanstır. Canlı Swift veritabanını değiştirme; Flutter backend ortamını ayrı tut. Başka dersin kodunu/dosyalarını projeye katma.
- Güncel ekran ve akış tanımları `docs/teslim-belgeleri/05-ekranlar-ve-akislar.md` içindedir. Yeni modül tasarımında veya akış belirsizliğinde gereksinim/karar ve Swift ile birlikte oku; prototipin eski render katmanlarını ya da demo verisini doğrudan iş kuralı sayma.
- HTML prototipi, Swift kaynak incelemesi, Swift tarihsel testleri ve Flutter'ın gerçek durumu ayrı tutulur. Taşınmayan ekran/özelliği varmış gibi gösterme; işlevsiz kontrollerle tamamlanmış izlenimi oluşturma.

## Doğrulama ve tamamlanma

- Her anlamlı değişiklikte iş kuralının doğru katmanda olduğunu ve bağımlılık yönünü kontrol et.
- Kalıcılık, loading/error/empty, validasyon, iptal/geri alma ve responsive davranışı değerlendir. Ortak özelliklerde iki hesap/üyelik/güvenlik ve çakışma senaryolarını ekle.
- Değişikliğin riskine uygun anlamlı testler, statik analiz ve ilgili platform derlemesini çalıştır. Çalıştırılmayan/başarısız kontrolü açıkça belirt; belgedeki senaryo listesini test sonucu sayma.
- Gelecekte değişecek yerler açık ve bulunabilir olsun. Özellik, mimari, kod ve PDD durumu birlikte tutarlı kalmalı.
- Firebase Auth içeren iOS sürümünü simülatörde çalıştırırken normal imzalama ve gerekli Keychain entitlement'larını doğrula. `CODE_SIGNING_ALLOWED=NO` çıktısını yalnız derleme kontrolü say; bu Auth sürümünü kurup oturum testi yapma.
- Keychain/imzalama hatasını yanlış parola gibi sunma; hesap/kayıt sıfırlama önerisiyle gizleme. Device Hub Capture Keyboard ayarını kullanıcı istemeden açma; büyük/küçük harf sorununu şifreyi dönüştürerek telafi etme.
- iCloud Finder metadatası imzalamayı bozarsa yalnız üretilen build alanı için `tool/prepare_ios_build.dart` kullan; kaynakları yeniden kopyalayarak ikinci proje oluşturma.

## PDD ve klasör düzeni

- Kayıt ilkesi `docs/teslim-belgeleri/07-pdd-calisma-kurallari.md` içindedir. Günlük konuşma/soru/başlama mesajları prompt dosyası değildir. Ürün kararlarını teknik gereksinim olarak işle.
- Aktarım döneminde gerçek teknik prompt'ları ve test sonuçlarını iş sırasında kaydet; izin verilen geriye dönük referans belgelerini gerçek tarih ve yeniden oluşturulmuş etiketiyle hazırla. Mevcut Flutter kapsamının başlangıçtan geliştirme paketi tamamlandı. Güncel süreç için `docs/teslim-belgeleri/07-pdd-calisma-kurallari.md` dosyasını kullan; bunu tekrar aktarım sonuna bırakılacak belge işi gibi anlatma. Ana belgeler Flutter odaklıdır; taşınmamış Swift ekleri tamamlanmış Flutter kodu değildir. Yeni modüllerde belge/prompt koddan önce gelir.
- Tek güncel kök bu projedir. Teslim belgeleri `docs/` altında; özel kaynak/arşivler proje dışında kalır. Kısa ana README'yi genişletme. Aynı belgenin final/son/teslim2 kopyalarını üretme.
- Tek aktif prompt bankası `docs/prompts/`; kaynak/testteki özgün P-EV/AC kimlikleri korunur. Güncel ortak ürün ayrıntıları `docs/prompts/BAGLAM.md`, gerçek DEV girdileri `docs/prompts/kayitlar/` içindedir. Sonradan hazırlanmış P-FL metinleri önceki belgeler arşividir; ikinci aktif kaynak değildir. Önce ilgili gereksinim/EV sürümü, sonra kod ve gerçek sonuç kaydı; eski metni geçmişte kullanılmış gibi yeniden yazma.
- Yeni veya davranışı değişen kod/test için uygun yerde P-EV/AC-EV açıklaması ve dış eşleştirme ekle; sırf etiket için tüm kaynakları değiştirme.
- DEV-013 ile mevcut Flutter kapsamının başlangıçtan PDD belgeleri ve bütün dosyaların şart denetimi tamamlandı; sonuç `docs/teslim-belgeleri/12-pdd-denetimi.md` ve `docs/dogrulama/DEV-013.md` içindedir. Uygulamanın bekleyen backend/canlı kabul işleri nedeniyle tamamlanmış mevcut dokümantasyonu eksikmiş gibi tanımlama; somut yeni bir belge açığı varsa dosya ve kapsamıyla belirt.
- Gereksinim/prompt/kod/test bağlantılarını güncelle. En az 15 veri yapısı ve 15 ekran şartını anlamsız bölmelerle karşılanmış gösterme.

## Son manuel kabul notu
Gerçek iPhone görev alarmı/iptal ve görsel/PDF testleri kullanıcı bildirimiyle geçti; fatura alarmı ertesi gün Türkiye10.00 bekler. Kullanıcı eski görev kaybolmasının tekrar etmediğini bildirdi: halen sürüyormuş gibi sunma; tarihsel neden kanıtlanmamış kaydı koru. Bu durum yeni hata geliştirmesi veya final kabul garantisi değildir.

## Kullanıcıyla çalışma

- Her modül tamamlandığında kullanıcıya GitHub push hatırlatması yap. Bu tercih otomatik commit/push yetkisi değildir; açık kullanıcı talebi/onayı olmadan uzak depoya gönderme.

- Kota/süre düzenlemesinde öğretmenin özgün şartları, zorunlu örnek/teslim alanları ve kabul edilmiş proje kararları korunur. Belgeleri tekilleştirmek zorunlu içeriği kaldırmak değildir: gerekli sözleşme ayrıntıları, prompt/AC, kaynak-test izi ve gerçek doğrulama sonucu eksiksiz kalır. Tasarrufla bu kapsam çatışırsa gerekli işi yap; yalnız tekrar, gereksiz çıktı ve etkilenmeyen kontrol azaltılır. Her anlamlı adımda ilgili şart/karar uyumunu kontrol et; bu talebi yeni tam proje denetimi veya öğretmen kabul garantisi sayma.

- Kullanıcıya manuel test anlatırken A/B/C hesap etiketleri kullanma: Ali yönetici, Saner ve Mert normal üyedir. Bu isim/roller kullanıcı tarafından bildirilen test bağlamıdır; gerçek backend rollerini değiştirme yetkisi değildir. Senaryoda hangi kişinin ne yapacağını ismiyle açıkla. Saner ayrıldığında Ali ve Mert kaldığını hesaba kat; tek aktif kişi koşulunu oluşmuş sayma.

- Kota kullanıcı için sınırlıdır. Her adımda şart/PDD kontrolünü koruyarak ilgili modül ve değişen dosyaları hedefli oku; her rutin adımda tüm projeyi/öğretmen arşivini yeniden tarama, uzun araç çıktıları veya gereksiz tekrar testleri üretme. Riskin gerektirdiği güvenlik/veri koruma ve regresyon kontrollerini tasarruf gerekçesiyle atlama.
- Kota bütçesi için işi küçük tut: ilgili dosyaları hedefli oku, uzun tekrar okumaları ve açıklamaları azalt. Belgelerin gerekli kapsamını koru fakat aynı ayrıntıyı birçok dosyaya tekrar ekleme; tam karar/kod/test kanıtını ilgili sözleşme ve tek DEV sonuç kaydında tut, diğer güncel belgelerde gereken kısa değişiklik/bağlantıyı işle. Test sonucu değişmediyse yeniden koşma. Bağımlılıklar değişmediyse iOS build mevcut Package.resolved ve paket önbelleğini kullanmalı; gereksiz paket güncellemesi/ağ beklemesi açılmamalı. Bu tercih gerekli güvenlik/veri/UID/şema testlerini veya öğretmen koşullarını atlama izni değildir.
- Test kapsamını riske göre seç: her yeni özellikte otomatik olarak bütün paketi çalıştırma. Önce etkilenen domain/VM/repository/widget testlerini eksiksiz çalıştır; kapsamı kısarken gerekli veri/yetki/izolasyon kontrollerini bırakma. Tam regresyonu önemli aşamalarda, aralıklı bütünlük kontrolünde veya ortak altyapı/veri şeması/yetki değişikliği geniş etki yaratıyorsa çalıştır. Yakın zamanda geçen, değişiklikten etkilenmeyen kontrolleri gereksiz tekrarlama. Sonuçta hedefli ve tam koşuyu doğru ayır; kota tüketimini ölçmeden yüzde veya tasarruf garantisi verme.
- Teste başlamadan kullanıcıya kısa kapsam bilgisi ver: “Hedefli test: …” veya “Tam kapsamlı regresyon: …”; hangi alanların kontrol edildiğini ve kapsamın neden seçildiğini tek kısa cümleyle belirt. Kapsam çalışma sırasında genişlerse yeni gerekçeyi kısaca bildir. Sonuçta gerçekten çalıştırılan kapsamı doğru adlandır.
- Model, düşünme seviyesi veya hız ayarını kullanıcı istemeden değiştirme. Yeni modülde gerekirse kısa, dosya temelli bir devir özeti kullan; kullanıcıya aynı geçmişi tekrar anlattırma. Kalan kota veya tasarruf yüzdesi görünmüyorsa tahminini ölçülmüş gerçek gibi sunma.
- Türkçe, kısa ve adım adım iletişim kur. Kullanıcı mobil/Flutter geliştirmede yenidir.
- Anlamlı özellikte neyin neden değiştiğini EvOrtak üzerinden kısa örnekle açıkla; istenmedikçe satır satır ders anlatma.
- Sonuçta değişiklik, mimari gerekçe, gerçek test durumu ve önemli eksikleri kısaca bildir. Uygun olduğunda simülatörde denenecek tek küçük adım ver.
- Rutin kalite/mimari uygulamaları için tekrar onay isteme. Kuralları uygulamayı kullanıcıya kontrol listesi hatırlatma görevi olarak bırakma.
