# EvOrtak — Teknik mimari

> Güncel teslim eki · Bu belgedeki yönlendirme ve açıklamalar sonradan düzenlendi. Özgün geliştirme girdileri [DEV dizininde](../prompts/kayitlar/README.md) korunur.

## Teknoloji ve katmanlar
Flutter/Dart; iOS; Firebase Auth Email/Password, Firestore, Storage. EV-00 ilk kurulumu anlatır. Güncel sürüm hedefleri [ortak bağlamda](../prompts/Rules/general_rules.md), çözülen paketler [kilit dosyasında](../../pubspec.lock) yer alır. SDK sürümü ve çözülen bağımlılıklar koşum kaydına yazılır; uyumsuzluk sessiz paket yükseltmesiyle gizlenmez.

`lib/main.dart` yalnız bootstrap ve bileşimdir. `lib/app/` oturum, kişisel/ev kapsamı ve özellik workspace'lerini kurar. `lib/core/` ortak veri portları, dosya, deadline, VM ve sunum bileşenleridir. `lib/features/<özellik>/{domain, data, application, presentation}` bağımsız sorumlulukları taşır.

Domain saf Dart, immutable modeller ve deterministik iş kuralları içerir. Repository portları depolama yönteminden bağımsızdır. Data katmanı Firebase/disk/platform kanalı adaptörlerini uygular. ChangeNotifier ViewModel komut, yükleme ve hata durumlarını koordine eder. Widget yalnız sunum, geçici form ve kullanıcı niyetini yönetir. Firebase veya para hesabı widget'a konmaz; ikinci durum yönetimi çerçevesi kurulmaz.

## Veri ve eşitleme
Kişisel JSON guest/UID dizinlerinde atomik tmp→bak→rename ile saklanır. Bozuk ana dosya veya başarısız save başarıya çevrilmez. Ortak görev/alışveriş live feed, koleksiyon revision ve Firestore kalıcı kuyruğuyla; finans/üyelik/davet/devir/arşiv ise online transaction ile çalışır. Pending local snapshot sunucu kabulü değildir. Geçici codec hatasında abonelik korunup geçerli snapshot ile toparlanır; gerçek SDK hatasında kontrollü yeniden abonelik mümkündür.

## Oturum ve kapsam
Her asenkron kaynak UID, homeID ve generation ile bağlıdır. Hesap/ev değişiminde eski form, viewer, stream, zamanlayıcı ve callback geçersizleşir; eski sonucun yeni hesaba görünmesi/yazması engellenir. Personal/guest verileri ortak eve otomatik taşınmaz. Membership yalnız kendi güncel evini belirler; arşiv hakkı ayrı doğrulanır.

## Backend sınırı
Firestore rules belge şemasını, auth doğrulamasını, ev/role/sahiplik ve beklenen revizyonu denetler. Atomik getAfter kanıtlarıyla parent/child/history, finans guard/proof ve kaynak/bildirim geçişleri bağlanır. Storage rules metadata intent, yol, boyut, MIME ve erişimi kontrol eder. İki servisli belge lifecycle tek transaction gibi sunulmaz; rezervasyon/upload ACK/ready ve deleting/delete ACK/metadata silme ayrı aşamalardır.

## Platform ve ortam
Firebase proje kimliği ve Apple signing kullanıcının yerel ortamından sağlanır, sırlar pakete/Git'e eklenmez. Uygulama Firebase Runtime içinde beklenen proje kimliğini denetler. Demo Firestore/Storage testleri `firebase.rules.json` ve ayrı test araçlarıyla yürür; uygulamanın hazır emülatör seçicisi yoktur. Test aracına fiziksel cihazdan erişilecekse loopback yerine uygun ağ adresi gerekir. iOS yerel bildirim, ağ sinyali ve PDFKit köprüleri yalnız adaptördür. PDF ve alarm iş kuralları domain'de test edilir; gerçek OS davranışı cihazda ayrıca doğrulanır. Yayın, yeni servis ve faturalandırma otomatik kurulum adımı değildir.

## Değişiklik disiplini
Önce gereksinim ve küçük prompt/AC sürümü, sonra kod; değişen sorumluluğun hedefli testi ve statik analiz. Ortak altyapı/şema/yetki değişiminde gerekli regresyon genişletilir. Son teslim kapısında tam Flutter regresyonu, backend ret/yarış testleri ve mobil kabul yapılır. Test sonucu çalıştırıldığı ortam/komutla kaydedilir.
