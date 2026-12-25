# EvOrtak — Çalıştırma ve doğrulama sözleşmesi

## Teslim edilen kaynağı çalıştırma
1. Teslim edilen Flutter proje kökünü aç. SDK/paket sürümlerini FL-00 ve pubspec.lock ile kontrol et; `flutter pub get` çalıştır. iOS bundle kimliğini doğrula. Mevcut projenin üzerine `flutter create` çalıştırma; boş projeden geliştirme sırası FL-00…21 promptlarında tanımlıdır.
2. 01…07 sözleşmelerini, 08 kaynak/test eşleştirmesini ve ilgili gerçek test kayıtlarını incele. Teslim kaynağında repository portlarının somut adaptörlere bağlı olduğunu kontrol et. İlgili platform ve backend yapılandırmalarını sonraki adımlarda hazırla.
3. Temiz checkout'ta `lib/firebase_options.dart` ve `ios/Runner/GoogleService-Info.plist` Git dışıdır. Bunları yetkili Firebase/FlutterFire CLI hesabıyla hazırlamadan uygulama derlenmez. Firebase/FlutterFire araçları mevcutsa `firebase login`, ardından `flutterfire configure --project=evortak-flutter --platforms=ios --ios-bundle-id=com.evortak.evortakMobile` kullanılır; hesap ve proje erişimi kullanıcıya aittir. Runtime beklenen proje kimliğini denetler; başka Firebase projesini seçenek dosyasına koymak tek başına çalıştırmaz. Farklı ortam gerekiyorsa ayrıca açık, küçük geliştirme değişikliği gerekir.
4. Uygulama online ortamıyla backend testlerini ayır: `firebase.json` Flutter/iOS proje kaydıdır; emülatör ayarları `firebase.rules.json` içindedir (Firestore8790, Storage9199). Auth uygulamada Email/Password ile çalışır; mevcut demo rules araçları test kimliklerini kendileri oluşturur. Uygulamanın hazır demo ortam seçicisi veya emülatöre otomatik bağlantısı yoktur. Testler yalnız sabit `demo-evortak` ortamında çalışır. Örnek backend komutu: `firebase emulators:exec --project demo-evortak --config firebase.rules.json --only firestore "python3 tool/check_household_rules.py"`. Storage araçlarında gerekli `firestore,storage` servisleri birlikte açılır. Canlı deployment veya yeni faturalandırma bu kurulum denetiminin otomatik parçası değildir.
5. `flutter analyze` ve değişen kümenin anlamlı `flutter test test/<ilgili>_test.dart` kapsamını çalıştır. FL-21 teslim kapısında `flutter test` tam paketi, doğrudan backend izin/ret/yarış ve gerçek repository→rules akışı. Sadece statik metin taraması güvenlik kanıtı değildir.
6. iOS için `flutter devices` ile hedefi doğrula. Apple Personal Team/imza ve Developer Mode/cihaz güvenini yerelde tamamla; test edilmiş imzalı Release'i `flutter run --release -d <cihaz>` ile kur. Aynı bundle/veri alanını kaldırmadan güncelle. Auth içeren simülatör kurulumunda da normal imzalama/Keychain kullan.
7. PDF parse/native görünüm ve yerel alarm kontrolünü gerçek iOS'ta yap. Android test edilmediyse Android desteği durumunu açık tut. Kurulum, komut, cihaz/OS, backend hedefi ve gerçek sonuçları kaydet.

## Otomatik kontrol katmanları
Saf domain: takvim/undo/sıra, para/rezerv/düzeltme, şablon ay sonu, alarm adayları. Repository: gerçek geçici dosya ve atomik geri dönüş, schema/codec, idempotency, transaction. VM: geciken sonuç, scope, pending/timeout, hata/retry. Widget: eylem, form, loading/error/empty, 320px/2x. Backend: gerçek Auth/Firestore/Storage emülatöründe doğrudan yetki/ret ve yarış; maksimum12 katılımcı/500 ödeme/1000 olay fixture'ıyla Firestore 10/20 erişim ve1000 ifade sınırı.

Araçların fixture/veri temizleme önkoşullarını oku; yalnız sabit demo projesinde çalıştır. PDF aracı geçerli yerel örnek dosya ister; örnek JSON/gerçek bytes üretmeden komutu geçti sayma. İlgili araç adları 08 matrisindedir. Yan etkili emulator reset üretim ortamına uygulanmaz.

## Gerçek mobil ve iki oturum kabul senaryoları
Yeni sentetik evde Ali yönetici, Saner ve Mert üye; bu adlar sabit kullanıcı kimliği veya üretim rolü değildir. Ali gerçek telefonda, Saner Mac simülatöründe farklı hesap oturumuyla aynı evde olur. Her işlemden sonra iki tarafta backend kabulü ve kalıcı yeniden okuma beklenir.

| Kontrol | İşlem | Beklenen |
|---|---|---|
| Kişisel izolasyon | Guest→Ali→Saner; eski formu kaydetmeyi dene | Ayrı dosyalar, eski form yeni UID'ye yazmaz |
| Davet | Önizle/vazgeç; iki hesap aynı tokenı kabul etsin | Önizleme tüketmez, yalnız bir kabul |
| Tekrar yarışı | İki oturum aynı günlük görevi tamamlasın | Tek child/tek sıra artışı, kaybeden toparlar |
| Planlanan/gerçek yapan | Ali sorumluyken Saner tamamlasın | Yapan Saner, sonraki planlı sıra korunur |
| Undo | Açık child düzenle→öncekiyi geri al; done child ile tekrar dene | Düzenleme korunur; tamamlanmış child geri almayı engeller |
| Alışveriş | Ali üstlensin; Saner alındı yapsın; yeniden aç | Aynı kayıt/miktar, claim temiz |
| Offline | Görev/ürün yazısını ağsız başlat, tekrar bağlan | Pending≠ACK; tek yazı, gerçek ret/rollback toparlar |
| Toplu onarım | Ayrılan üye görevlerinde önizle/vazgeç/uygula | Yalnız etkilenen açık işler atomik, stale önizleme reddi |
| Para | 100 TL/3; özel900=500+200+200 | 33,34/33,33/33,33 ve tam toplam |
| Rezerv yarışı | Saner'in kalan30 TL borcuna iki20 TL bildirim | En çok tek20 rezerv; onaydan sonra10 kalan |
| Düzeltme | Onaylı100 TL için talep; karşı taraf ret/kabul | Ret bakiyeyi korur; kabul100 TL borcu geri getirir |
| Finans uyumluluğu | V1 kopyalamayı kes/resume/abort; V2 aktive et | Tek canonical kaynak, para/kimlik değişmez, aktif geri dönmez |
| Şablon | 31 Ocak→Şubat→Mart; eski giderden tekrar hazırla | 28/29→31; aynı dönem tek; boş tutar borç üretmez |
| Bildirim | Saner Ali'nin görevini üstlensin; görünürlüğü kapat/aç | Yalnız ilgili alıcı; saklanan olay döner, kendiliğinden OS açılmaz |
| Devir yarışı | Ali iptal ile Saner kabul aynı anda | Tek terminal; kabulde tek owner/epoch, finans aynı |
| Finans ve ayrılma | Borçlu Saner ayrılmayı denesin | Ret; ilgisiz başka borç Saner'i gereksiz kilitlemez |
| Arşiv | Son uygun üye iptal/onay; eski üye erişsin | İptal yazmaz; tek okuyucu; kapalı kaynak yazıları ret |
| Belge | JPEG/PNG/PDF seç/iptal/zoom/kaldır | Tek ek, pinch, para/geçmiş korunur; creator dışı yazı ret |
| Belge sınırı | >1 MiB, şifreli/>20 sayfa/bozuk PDF, yanlış MIME | Açık hata; sahte ready yok; kota/noncelar korunur |
| Görev alarmı | Birkaç dakika ileri görev; OS izin; sonra iptal | Gerçek bildirim ve kaldırılan plan; yanlış alıcı yok |
| Fatura alarmı | Payer için Türkiye10.00 vade/bir gün önce | İlgili kişi/cihaz, gerçek saatte; paid/cancelled/draft hariç |

Gerçek OS saatini bekleyen kontrol, widget testinin geçmesiyle geçmiş olmaz. Çalıştırma kaydı “bekliyor/kaldı/geçti” ayrımını korur; doküman bu senaryoların hepsinin tamamlandığını iddia etmez.

## Özel backend test bayrağı
`task_wire_backend_test.dart`, `finance_notification_wire_test.dart`, `finance_v2_wire_test.dart`, `admin_transfer_wire_test.dart` ve `home_archive_wire_test.dart`, `TASK_WIRE_BACKEND` true değilse atlanır. Yalnız `flutter test` çalıştırılması bu beş entegrasyon dosyasının backend kabulünü kanıtlamaz. Emülatörler ve ilgili araç/fixture önkoşulları hazırken `flutter test --dart-define=TASK_WIRE_BACKEND=true test/<ilgili_wire_test.dart>` uygulanır. Gerçek fixture hazırlama sırası ilgili `tool/check_*_wires.py` aracından okunur; üretime uygulanmaz. Geçen, kalan ve atlanan kontroller ayrı kaydedilir.

## Kayıtlı sonuç ve güncel kabul
Bu belgedeki senaryolar test planıdır. Sonuçlar ve bekleyen gerçek cihaz koşulları [PDD denetiminde](12-pdd-denetimi.md) ve 08'in kaynak/kanıt tablosunda ayrılır. Eski hedefli test sayıları toplanarak güncel tam regresyon sayısı üretilmez.
