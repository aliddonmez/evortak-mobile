# EvOrtak — Flutter kurulum ve doğrulama

Güncelleme: 21 Aralık 2026 · Kişisel JSON + Core/Auth iOS + UID ayrımı; Frankfurt ücretsiz ev/davet ortamı ve EV-17 ortak alışveriş hazır. Yeni ortak alışveriş manuel kabulü bekliyor; ortak görev aktarımı henüz yok.

## Araçlar ve paketler

Önceki gerçek doğrulama Flutter 3.47.6 / Dart 3.13.5 ile yapılmıştır. SDK kısıtı pubspec'te, paket sürümleri pubspec.lock'tadır. iOS için Xcode/simülatör ve normal imzalama gerekir. Proje kökünde çalış:

```sh
flutter pub get
```

## Temiz checkout için Firebase hazırlığı

`lib/firebase_options.dart` ve `ios/Runner/GoogleService-Info.plist` Git dışında tutulur. Güncel main FirebaseRuntime'ı import ettiği için eksik Dart seçenek dosyası derleme/analizi engeller; çalışma zamanındaki “kişisel devam” bunu çözmez. Yetkili geliştirici kendi CLI hesabıyla yalnız ayrı Flutter ortamını seçer:

```sh
firebase login
flutterfire configure --project=evortak-flutter --platforms=ios --ios-bundle-id=com.evortak.evortakMobile
```

Firebase/FlutterFire CLI kurulu olmalı; eski Swift projesini seçme. İlk kurulumun xcodeproj/Ruby hatası ve çözümü [DEV-007](../dogrulama/DEV-007.md) içindedir; kullanıcı parolası/token veya servis hesabı dosyası dokümana alınmaz. Üretilen proje/bundle kimliği yerelde kontrol edilir. Yeni Auth ortamında Email/Password sağlayıcısının hazır olması gerekir; Swift'teki hesaplar kendiliğinden bu projeye gelmez. Bu yönerge yeni proje açma, deploy veya canlı veri taşıma işlemi başlatmaz.

## Çalıştırma ve kontroller

```sh
flutter analyze
flutter test
flutter build ios --simulator --debug
flutter run
```

SDK sürüm kontrolü bağlantıda beklerse `flutter --no-version-check ...` kullanılabilir; SDK yükseltmez. iOS simülatöründe Auth için normal imza ve `ios/Runner/Runner-Simulator.entitlements` gerekir. `CODE_SIGNING_ALLOWED=NO` çıktısını oturum testine kurma. Keychain hatasını yanlış parola diye değerlendirme. Gerçek SDK/Keychain/posta davranışı fake testten ayrı kabul edilir.

Android platform iskeleti vardır; Android Firebase seçenekleri ve Android koşumu henüz hazırlanmadı. Bu dokümanın varlığı Android desteği kabulü değildir.

## iCloud build alanı

İmzalamada Finder/resource fork hatası görülürse yalnız üretilen build alanı için:

```sh
dart run tool/prepare_ios_build.dart
```

Yardımcı build çıktısını geçici alana bağlar; kaynakları taşımaz ve eski build'i silmez. Geçici alan temizlenirse yeniden çalıştırılır. Var olan kullanıcı verisini temizleme, uygulamayı kaldırma veya simülatörü sıfırlama bu kurulumun bir adımı değildir.

## İlk deneme ve veri sınırı

Bugün → Yeni görev → geçerli başlık → Ekle → tamamla/geri al. Alışveriş → ürün/miktar → Alındı/Yine lazım. Kapatıp açınca aynı kaynak kayıtlarını kontrol et. Hesabım canlı kabul sırası [H-01…06](../modules/hesap.md) içindedir; parola/link/kod paylaşılmaz. Guest ve UID listeleri bu cihazda ayrıdır; bulut yedeği veya evle paylaşım yoktur.

Son uygulama/native kanıtı [DEV-017](../dogrulama/DEV-017.md): 84 Flutter / 114 demo kontrolü ve normal iOS. [DEV-018](../dogrulama/DEV-018.md) bu analiz/testleri ve canlı metadata kontrolünü yeniden doğrular; native build tekrar edilmedi. Dokuz hesap testi kullanıcı bildirimiyle geçti. Bu belge adımının kontrolü [DEV-013](../dogrulama/DEV-013.md) ayrı tutulur. Temiz checkout yönergeleri bu turda yeni bir makinede uçtan uca denenmedi.

## Yerel ev/davet kuralları kontrolü

Firebase CLI 16.0.1 ve güncel Firestore emulator 1.23.0 Java 25+ ister. Makinede uygun JAVA_HOME seçildikten sonra proje kökünde:

```sh
firebase emulators:exec --only firestore --project demo-evortak --config firebase.rules.json 'python3 tool/check_household_rules.py'
```

Harness yalnız `127.0.0.1:8790` ve `demo-evortak` sabit hedefinde çalışır; gerçek Auth veya proje kimlik bilgisi kullanmaz. 52 doğrudan izin/ret/atomiklik/yarış kontrolünün özeti geçici alanda tutulur; teslim kanıtı [DEV-014](../dogrulama/DEV-014.md) içindedir. Emulator kapatıldığında fixture verisi ürün verisi sayılmaz.

20 Aralık / DEV-015: yalnız `evortak-flutter` projesinde API etkinleştirildi; `(default)` Standard Firestore `europe-west3` konumunda oluşturuldu. `freeTier=true`, `billingEnabled=false`, PITR kapalı. `firebase.rules.json` ile ev/davet rules ve mevcut boş indexes config yayımlandı. Swift projesi ve yerel FlutterFire metadata değiştirilmedi. [Gerçek doğrulama](../dogrulama/DEV-015.md). Yeni kurulum komutunu tekrar çalıştırma; mevcut veritabanı hazır.

## Yayın sonrası küçük manuel ev kabulü (henüz çalıştırılmadı)

Doğrulanmış A hesabı → Hesabım/Evim → ev oluştur; uygulamayı kapat/aç evini yenile; görünen adını kaydet. A davet oluştur/kopyala/paylaş. Doğrulanmış B ile linki yapıştır/önizle → önce Vazgeç (üyelik oluşmamalı), yeniden önizle → Katıl. Her iki hesap üye adlarını görmeli, B owner daveti oluşturamamalı; kullanılmış link C için reddedilmeli. Ayrı yeni daveti A iptal etsin; B/C kullanamamalı. Çıkış/kaynak değişiminde kişisel eski listeler korunmalı. Bunlar üretim kabul adımlarıdır; yerel passed sonucu değildir. Soğuk/sıcak native link ve gerçek paylaşım hedefi ayrıca denenir.


Yayın sonrası uygulama üzerinden bütün güncel ev/davet senaryoları: [41 adımlı manuel kabul listesi](../dogrulama/EV-DAVET-MANUEL-TESTLER.md). Koşullu cihaz/hesap/süre testleri ve önceden geçen dokuz hesabın regresyonu ayrı işaretlidir; liste sonuç sayılmaz.

## DEV-016 sonrası hedefli tekrar

Yeni sürüm simülatöre update edildi; kaldırma/sıfırlama yapılmadı. Önce Evim'de adını kaydet, Yenile/geri-gir yap ve satırın kaybolmadığını izle. Sonra interneti kapat/Yenile, bağlantıyı aç/Yenile; bekleme yaklaşık 15 saniyeyi aşmamalı ve bağlantı geri geldiğinde açılmalı. Hatalı mutasyonda önce yenileyerek gerçek sonucu kontrol et. Yönetim denemeleri ve iptal senaryoları [manuel liste ekinde](../dogrulama/EV-DAVET-MANUEL-TESTLER.md). Evi silmeyi en sona bırak; bütün üyelerin o eve erişimini kapatır. [Gerçek sonuç](../dogrulama/DEV-016.md).

## DEV-017 sonrası kişi satırı ve ayrılma denemesi

Owner: Evim → Ev üyeleri; diğer kişinin sağında Evden çıkar. Üye: kendi adının sağında Evden ayrıl; önce Vazgeç üyeliği korumalı. Gerçekten ayrılmayı onaylarsan evsiz duruma geçmeli, kişisel kayıtlar korunmalı; yeniden katılım için yeni davet gerekir. Yönetici bu düğmeyi görmez; mevcut Evi sil bütün ev erişimini kapatır. [Manuel liste 47–49](../dogrulama/EV-DAVET-MANUEL-TESTLER.md). Gerçek üyeliği test için asistan kaldırmadı.

## DEV-019 ortak alışveriş kontrolü

Paketler mevcutsa `flutter pub get --offline`; `dart tool/prepare_ios_build.dart` yalnız üretilen iOS build alanını hazırlar. `flutter analyze --no-pub`, `flutter test --no-pub`; demo backend için Firebase CLI ile `JAVA_HOME=… firebase emulators:exec --only firestore --project demo-evortak --config firebase.rules.json 'python3 tool/check_shopping_rules.py'`. CLI ilk `tool/check_household_rules.py` regresyonunu da koşar. Bu komutlar production verisi kullanmaz; canlı deploy ayrı operasyondur. [DEV-019](../dogrulama/DEV-019.md) gerçek sonuç, [yeni manuel liste](../dogrulama/ORTAK-ALISVERIS-MANUEL-TESTLER.md) cihaz kabulüdür.


## DEV-020 kontrolleri

Görev şeması/yetki regresyonu için mevcut demo komutunda script `python3 tool/check_task_rules.py` kullanılır; önceki shopping ve household kontrollerini de koşar. Yeni emulator veya production seed gerekmez. Normal imzalı iOS güncellemesi/Keychain kanıtı [DEV-020](../dogrulama/DEV-020.md); [açıklamalı ortak görev testleri](../dogrulama/ORTAK-GOREV-MANUEL-TESTLER.md) gerçek cihaz kabulüdür.



## DEV-022 — güncel offline deneme
Normal iOS sürümü güncellendi; [yalnız atama 9 tekrar listesi](../dogrulama/GOREV-ATAMA-MANUEL-TESTLER.md) uygulanır. Bekleyen durumda aynı hesapta kal, Bağlantıyı yeniden dene veya aşağı çekerek yenile; onay uyarısı kalktıktan sonra diğer hesabı kontrol et. [Gerçek otomatik/native kanıt](../dogrulama/DEV-022.md) fiziksel ağ kabulü yerine geçmez. `tool/offline_sdk_check.dart` yalnız ayrı demo bundle/loopback emülatörü içindir; normal giriş dosyası değildir.

## DEV-023 — ortak tekrar güncellemesi
İlk yayın otomatik onay incelemesinde engellendi; kullanıcı açık yayın/güncelleme onayı verdikten sonra yalnız Flutter rules yayımlandı, normal sürüm güncellendi ve kişisel kayıtların korunduğu doğrulandı. Yeni test listesi şimdi uygulanabilir. Lokal demo: Java + firebase emulators:exec --only firestore --project demo-evortak --config firebase.rules.json 'python3 tool/check_task_repeat_rules.py'. Demo production kabulü değildir. [Gerçek durum](../dogrulama/DEV-023.md).

## DEV-024 — otomatik bağlantı
Yeni deneme yalnız internet kapat/aç sırasında düğmeye basmadan otomatik onayı kontrol etmektir: aynı hesapta kal, interneti aç/uygulamaya dön, pending uyarısının kalkmasını bekle; ardından diğer hesapta sonucu gör. Background sürekli Dart çalışma garantisi yoktur; resumed mevcut kuyruğu toparlar. Yeni rules yayını gerekmez. [Gerçek sonuç](../dogrulama/DEV-024.md).

## DEV-025 — dönüşümlü görev
Yeni sıra sürümü normal native build olarak hazırlanır; açık kullanıcı onayıyla yeni rules yayımlandı ve kurulu sürüm silinmeden güncellendi. Hedefli backend komutu: firebase emulators:exec --only firestore --project demo-evortak --config firebase.rules.json "python3 tool/check_task_rotation_rules.py". Yeni manuel liste artık uygulanabilir. [Gerçek sonuç](../dogrulama/DEV-025.md).

## DEV-026 — ayrılan üye uyarısı
Yeni uyarı için uygun deneme evinde ayrılan kişinin açık görevi/sırası incelenir; uyarıdan mevcut editöre git, iptal ve aktif kişiye Kaydet davranışını kontrol et. Yalnız bir kişi kaldıysa sırayı kapatıp sorumlu seç; gerçek evi/kayıtları test için silme. Backend rules aynı olduğundan yeni yayın gerekmez. [Gerçek sonuç](../dogrulama/DEV-026.md).

## Manuel testlerde hesap isimleri

Kullanıcının bildirdiği düzen: **Ali yönetici; Saner ve Mert normal üyeler**. Yeni manuel yönergelerde A/B/C yerine bu isimler kullanılır. Saner ayrılırsa Ali ve Mert evde kalır; sırayı Ali → Mert olarak düzeltme denenebilir. Tek üye kaldığı varsayılmaz. Bu belge hesabın gerçek rolünü değiştirmez; isimler UID/e-posta veya yetki kanıtı değildir.

## DEV-027 — hesap ad soyad
Ali, Saner ve Mert her biri kendi hesabında Hesabım → Ad soyadı düzenle ile adını kaydeder. Adlar Firebase Auth profilinde hesapla saklanır; diğer hesaba taşınmamalı, kapat/açta korunmalı. Ev görünen adları değişmez; Firebase rules yayını gerekmez. [Gerçek sonuç](../dogrulama/DEV-027.md).

## DEV-033 finans kontrollerini yeniden üretme
`dart run tool/generate_finance_fixtures.dart` yalnız sentetik fixture oluşturur. Ardından `firebase emulators:exec --only firestore --project demo-evortak --config firebase.rules.json "python3 tool/check_finance_rules.py"`. Mevcut ev/görev/alışveriş regresyonu için aynı demo komutunun script kısmı `python3 tool/check_finance_regression.py` olur; bu runner sadece localhost demo verisini senaryolar arasında temizler, üretim verisi kullanmaz. `flutter test --no-pub test/finance_module_test.dart test/payment_ledger_test.dart test/expense_planner_test.dart` son hedefli pakettir. Üretim deploy test komutu değildir; bu yönerge yeni deploy onayı oluşturmaz. `tool/generate_finance_rules.py` kaynak finance bloğunu deterministik üretir; üretilmiş canonical kurallar tekrar test edilmeden yayımlanmaz.

## DEV-036 geçmiş kontrolleri
`flutter test --no-pub test/task_history_detail_test.dart test/task_history_repository_test.dart` yeni modülün son 20 kontrolüdür. `firebase emulators:exec --only firestore --project demo-evortak --config firebase.rules.json "python3 tool/check_task_history_regression.py"` yalnız localhost demo verisiyle 44 yeni history + 352 ilgili eski kontrolü çalıştırır; runner senaryolar arasında yalnız demo verisini sıfırlar. Legacy davranış fixture'ları current client wire'a `task_history_fixtures.py` ile yükseltilir, eksik/forged event testleri ham REST kullanır. Üretime fixture yazılmaz. Eski iki alanlı state ve historyTaskId'li yeni state okunur; kişisel JSON değişmez.

## DEV-041 — Finans V2 doğrulamasını yeniden üretme
Yerel Firebase hazırlığı önceki bölümdeki gibi gereklidir. Flutter/Dart, Python3, Java ve Firebase CLI mevcut olmalı. Proje kökünde önce `dart run tool/generate_finance_fixtures.dart`; büyük sınır için ayrıca `dart run tool/generate_finance_v2_boundary.dart` çalıştırılır. Bunlar yalnız geçici demo fixture üretir.

```sh
flutter test --no-pub test/finance_v2_test.dart test/finance_module_test.dart test/expense_planner_test.dart test/expenses_tab_test.dart test/task_reminders_test.dart test/household_finance_feedback_test.dart
firebase emulators:exec --only firestore --project demo-evortak --config firebase.rules.json 'python3 tool/check_finance_v2_regression.py && python3 tool/check_finance_v2_wires.py'
firebase emulators:exec --only firestore --project demo-evortak --config firebase.rules.json 'python3 tool/check_finance_v2_boundary.py'
```

Demo kontrolü sabit loopback `127.0.0.1:8790` ve `demo-evortak`; gerçek ortam için çalıştırılmaz. Sınır komutu kendi temiz emulator oturumunda çalışır. Bazı yerel writer harness komutları mevcut Mac Flutter yolunu kullanır; başka makinede kurulu CLI yolu uyarlanır, beklenen izin paketleri elle doldurulmaz. Tarihsel `generate_finance_rules.py` V2'yi ezmeyi reddeder; güncel kurallar doğrudan `firebase/firestore.rules` içindedir. Yeni schema için güncel sürüm kullanılmalı; eski istemci aktive edilmiş kayda para yazamaz ve kaydı sıfırlayarak tamir edilmez. Canlı kayıt göçü yüklemede topluca yapılmaz; ilgili giderde kullanıcı işlemi sırasında güvenle/resumable ilerler.

DEV-043 arşiv testleri: `flutter test --no-pub test/home_archive_test.dart test/household_page_test.dart test/account_page_test.dart test/household_management_test.dart`; aynı demo emulator config içinde `python3 tool/check_archive_regression.py && python3 tool/check_archive_wires.py`. Önce mevcut finans fixture generator'ı çalışmış olmalı. Last-member görev/alışveriş fixture'ları açık archive grant'iyle kapanır; helper koşulsuz payload eklemez. Gerçek ana ev kapatılmaz; [güvenli paket](../dogrulama/EV-ARSIVI-MANUEL-TESTLER.md) açık onaylı canlı rules yayını tamamlandığından uygulanabilir.

DEV-044 yalnız etkilenen UI paketi: `flutter test --no-pub test/experience_ui_test.dart test/expenses_tab_test.dart test/account_page_test.dart test/account_name_test.dart test/household_page_test.dart test/home_archive_test.dart test/finance_ui_test.dart test/finance_module_test.dart test/notification_entry_test.dart test/task_reminders_test.dart test/bulk_task_repair_test.dart`. İsteğe bağlı macOS fixture görüntüleri için `EVORTAK_UI_CAPTURE=1 flutter test --no-pub test/experience_ui_test.dart`; SFNS sistem fontu salt okunur kullanılır, çıktı /private/tmp altındadır. Gerçek kullanıcı verisi kullanılmaz. [Gerçek koşu ayrımı](../dogrulama/DEV-044.md).

## DEV-047 — Fiş deposu kurulumu
Yerel sözleşme: [EV-45](../prompts/45-gider-fisi.md); [gerçek hazır/bekleyen durum](../dogrulama/DEV-047.md).

1. Firebase Console'da **yalnız evortak-flutter**: Storage → Başlayın. Billing hâlâ kapalıysa kullanıcı kendi ekranında Blaze/faturalandırma hesabı/kart adımını tamamlar. Asistan kart/ödeme bilgisi istemez/kaydetmez; mevcut Swift projesi seçilmez.
2. Yeni varsayılan bucket `evortak-flutter.firebasestorage.app`, **Standard, us-central1 (Iowa)**. Mevcut Firestore `europe-west3` Frankfurt kalır. Konum seçimini son onaydan önce kontrol et. Başlangıç kuralları production/deny; herkese açık test modu kullanma. Bucket zaten varsa bölgesini gerçek API ile doğrulamadan devam etme.
3. Billing bütçesinde küçük bir uyarı bütçesi ve eşik bildirimleri kullan; bunlar **sert harcama sınırı değildir**. Google Always Free uygun bölgeleri için5GB-ay/5000ClassA/50000ClassB/100GB uygun Kuzey Amerika çıkışı ortak aylık sınırlardır; diğer servis/proje kullanımı ve vergi dahil sıfır fatura garantisi yoktur. Projenin500 rezervasyon/500MiB toplam fiş bütçesi bunlardan ayrı güvenlik payıdır. Resmî [fiyat](https://cloud.google.com/storage/pricing#cloud-storage-always-free), [Blaze gereği](https://firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024), [uyarı sınırı](https://docs.cloud.google.com/billing/docs/how-to/budgets).
4. Bucket location/storageClass, softDeletePolicy/versioning, PublicAccessPrevention/IAM ve gerekli Storage→Firestore service-agent okuma izni doğrulanır. Storage rules değerlendirmesinde en çok2 Firestore belge okuması vardır; okuma quota/billing'e sayılır: [resmî kurallar](https://firebase.google.com/docs/storage/security/rules-conditions).
5. Yetkili canlı kurulumdan sonra yalnız bu Firebase projesine: `firebase deploy --project evortak-flutter --config firebase.rules.json --only firestore:rules,storage`. IAM bağlama istemi gerekli iki ürünü bağlar; başka ücretli ürün/Functions deploy edilmez. Yayın sonrası gerçek rules release metadata ve bucket konumu kaydedilir; demo sonucu bunu ikame etmez.
6. İmzalı iOS sürümünü kaldırmadan güncelle; [tek manuel paket](../dogrulama/FIS-MANUEL-TESTLER.md). Gerçek kullanıcının fişini otomatik testle yükleme/silme. Alıcı üyeler/creator yetkileri SDK oturumu ile sınanır; önceden alınmış dosya/servis bearer tokenlarının geri çağrılması garantisi yoktur. Gallery picker yalnız kullanıcı seçtiğinde açılır; kamera/LLM/OCR yok.

Demo kontrol: Java25 + Firebase CLI, `emulators:start --project demo-evortak --config firebase.rules.json --only firestore,storage`; ikinci terminal `python3 tool/check_receipt_rules.py`, sonra `python3 tool/check_receipt_regression.py`. Bunlar yalnız loopback/demo verisini sıfırlar; gerçek proje/hesap kullanmaz. Widget/domain: `flutter test test/receipt_module_test.dart`.

DEV-048 UI kontrolü: `flutter test test/receipt_visibility_test.dart test/receipt_module_test.dart test/finance_module_test.dart test/finance_ui_test.dart`; yeni sorgu demo ortamında `python3 tool/check_receipt_badge_rules.py`. Görsel fixture `flutter test tool/receipt_ui_preview_test.dart` (yalnız sentetik veri; çıktı geçici klasörde). Yeni package/indeks/Storage yayını gerekmez; receipt ready-list değişimi Firestore rules olarak yayımlandı. [Gerçek sonuç](../dogrulama/DEV-048.md).

## DEV-049 — Belge ve PDF kontrolü
`flutter test test/expense_document_test.dart` (yeni11); eski38 hedefli UI/fiş/finans dosyaları DEV-048 komutundadır, etiketler Belge olarak güncellendi. Native parser için Mac'te `xcrun swiftc ios/Runner/ExpenseDocumentView.swift tool/check_document_pdf.swift -o /private/tmp/evortak-dev049-pdf-check`, sonra bu binary çalıştırılır; sentetik PDF/8 parser kanıtı üretilir. Demo emülatörleri açıkken `python3 tool/check_document_rules.py`, ardından `python3 tool/check_receipt_rules.py`; yalnız demo verisini sıfırlar. Üretim belgesiyle otomatik test yapılmaz. Yeni file_selector paketi nedeniyle ilk iOS SPM çözümü gerekliydi; artık kilitli paketler kullanılır. PDFKit sistem framework; Android PDF uygulanmış sayılmaz. [Gerçek sonuç](../dogrulama/DEV-049.md), [manuel](../dogrulama/BELGE-MANUEL-TESTLER.md).

## Gerçek iPhone kurulumu — 25 Aralık 2026
Kişisel Apple takımıyla, mevcut bundle kimliği ve kilitli SPM sürümleri korunarak Debug/iphoneos derlemesi başarılı. İmza, geliştirme entitlement ve Flutter Firebase proje eşleşmesi doğrulandı; bağlı iPhone13/iOS26.6.1'e kaldırmadan kurulum başarılı. İlk açılış cihazın imza/profil güvenlik engeliyle reddedildi; kullanıcı cihazda geliştirici profiline güven adımını tamamlayıp Xcode Run ile açacak. Açılış, oturum, iki cihaz ve OS alarm kabulü henüz geçti sayılmaz.
Alan temizliği sonrası build bağlantısının geçici hedefi ve üç yerel Firebase SPM kopyası eksikti; mevcut pub önbelleğinden aynı sürümler yeniden hazırlandı, üretilen manifestler mevcut sürümlü firebase_core bağlantısıyla eşlendi. Ürün kaynakları, bağımlılık sürümleri ve backend değişmedi; geniş test tekrarlanmadı. Xcode'un kullanıcının Team seçimiyle yaptığı proje/plist değişiklikleri korunur. Yerel build/kurulum logları ve kişisel cihaz/takım bilgileri Git'e eklenmez; bu kurulum yeni push yetkisi değildir.

Telefon kullanıcı mesajıyla Flutter debug sürümünün ana ekrandan başlatılamadığı doğrulandı. Aynı paket/bundle/Firebase kimlikleriyle Release/iphoneos AOT derlemesi ve normal imza doğrulaması geçti; aynı uygulama kaldırılmadan güncellendi. Debugger olmadan cihaz başlatma başarılı, işlem ayakta olduğu ayrıca doğrulandı. Ana ekranından yeniden açılış ve gerçek kullanım kullanıcı kabulüdür; iki cihaz/alarm testleri henüz geçti sayılmaz. Gelecek Xcode Debug Run, telefondaki release sürümünün yerine debug kurabilir; bağımsız telefon testi için release sürümü kullanılmalıdır.
