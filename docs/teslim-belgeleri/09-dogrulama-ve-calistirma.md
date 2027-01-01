# EvOrtak — Çalıştırma ve doğrulama sözleşmesi

## Güncel Doğrulama ve Kabul Durumu

> **Güncel kullanım / okuma eki** · 27 Aralık 2026 · Commit `745933a` + çalışma dizini. Bu özet o günün koşumlarını esas alır.

| Kontrol | Sonuç | Kanıt türü |
|---|---|---|
| Flutter statik analiz | 0 bulgu | `flutter analyze --no-pub` |
| Tam Flutter test paketi | 390 geçti / 0 başarısız / 5 atlandı | `flutter test --no-pub` çıktısı. Beş wire testi bu koşumda atlandı. |
| Gerçek Dart wire testleri | 5/5 geçti | `--dart-define=TASK_WIRE_BACKEND=true` ile ayrı otomatik koşum. 390 sayısına eklenmedi. |
| Firestore ve Storage kuralları | 1.588/1.588 geçti | Yerel `demo-evortak` emülatörlerinde 17 betik. 40 PDF backend kontrolü toplama dahil, ayrıca eklenmedi. |
| PDFKit | 8/8 geçti | macOS üzerinde yerel PDF ayrıştırıcısı |
| Finans V2 sınır testi | 1.500 işlem geçti, 15,94 sn | 500 ödeme ve 1.000 geçmiş kaydı |
| İmzalı iOS simülatör derlemesi (Debug) | Derleme ve `codesign --verify --deep --strict` geçti | `CODE_SIGNING_ALLOWED=YES`. Bundle ve Keychain grubu `com.evortak.evortakMobile`, Firebase projesi `evortak-flutter`. |
| Gerçek iPhone fatura alarmı, Türkiye saatiyle 10.00 | Geçti | Kullanıcı bildirimi |
| Bağımsız yeniden üretim denemesi | Henüz yapılmadı | Benzerlik ölçülmedi. |

Flutter’ın geçti olarak saydığı 390 testten üçü, isteğe bağlı görsel yakalama için gereken `EVORTAK_UI_CAPTURE`, `EVORTAK_DETAIL_CAPTURE` ve `EVORTAK_HOME_CAPTURE` bayrakları kapalı olduğu için erken döndü. Bu üç görsel kontrol yapılmış sayılmadı.

Storage günlüğündeki üç null uyarısı beklenen ret senaryolarıyla uyumlu ve düşük önemlidir. Her uyarı belirli bir isteğe kesin bağlanamadı.

> Güncel teslim eki · Bu belgedeki yönlendirme ve açıklamalar sonradan düzenlendi. Özgün geliştirme girdileri [DEV dizininde](../prompts/kayitlar/README.md) korunur.

### Güncel kullanım / okuma eki · Geçmiş kanıtları koru

**Kural betiklerini depo kökünde çalıştırma.** Aşağıdaki araçlar geçerli çalışma dizinine göre Git’te izlenen JSON kayıtlarının üzerine yazar.

| Betik | Üzerine yazılan dosya |
|---|---|
| [check_receipt_rules.py](../../tool/check_receipt_rules.py#L129) | `docs/dogrulama/DEV-047-backend-sonuclar.json` |
| [check_receipt_badge_rules.py](../../tool/check_receipt_badge_rules.py#L41) | `docs/dogrulama/DEV-048-sorgu-sonuclar.json` |
| [check_document_rules.py](../../tool/check_document_rules.py#L52) | `docs/dogrulama/DEV-049-pdf-backend-sonuclar.json` |

1. Boş bir geçici dizine tool/, firebase/ ve firebase.rules.json kopyala. Orada boş docs/dogrulama/ oluştur. Gerçek kanıt dizinine sembolik bağlantı kurma.
2. Çalışma dizinini kopyaya geçir. Finans ve PDF örneklerini gerekiyorsa bu ortama hazırla. PDFKit aracı da göreli sonuç dosyası yazar. Sabit geçici örnek yollarını başka koşumlarla paylaşma.
3. Yalnız bu koşuma ayrılmış demo-evortak emülatörlerini aç. Aşağıdaki emülatör komutunu kopyada çalıştır. Bazı betikler demo verisini sıfırlar. Canlı veya paylaşılan ortama bağlanma.
4. Çıkış kodu, başarılı kontrol sayısı ve uyarıları ayrı kaydet. Yeni JSON dosyalarını eski DEV sonuçlarının üzerine kopyalama.

## Teslim edilen kaynağı çalıştırma
1. Teslim edilen Flutter proje kökünü aç. SDK ve paket sürümlerini Rules/general_rules.md ile pubspec.lock üzerinden kontrol et; `flutter pub get` çalıştır. iOS bundle kimliğini doğrula. Mevcut projenin üzerine `flutter create` çalıştırma; boş proje için aşağıdaki ayrı akışı izle.
2. 01…07 sözleşmelerini, 08 kaynak/test eşleştirmesini ve ilgili gerçek test kayıtlarını incele. Teslim kaynağında repository portlarının somut adaptörlere bağlı olduğunu kontrol et. İlgili platform ve backend yapılandırmalarını sonraki adımlarda hazırla.
3. Temiz checkout'ta `lib/firebase_options.dart` ve `ios/Runner/GoogleService-Info.plist` Git dışıdır. Bunları yetkili Firebase/FlutterFire CLI hesabıyla hazırlamadan uygulama derlenmez. Firebase/FlutterFire araçları mevcutsa `firebase login`, ardından `flutterfire configure --project=evortak-flutter --platforms=ios --ios-bundle-id=com.evortak.evortakMobile` kullanılır; hesap ve proje erişimi kullanıcıya aittir. Runtime beklenen proje kimliğini denetler; başka Firebase projesini seçenek dosyasına koymak tek başına çalıştırmaz. Farklı ortam gerekiyorsa ayrıca açık, küçük geliştirme değişikliği gerekir.
4. Uygulama online ortamıyla backend testlerini ayır: `firebase.json` Flutter/iOS proje kaydıdır; emülatör ayarları `firebase.rules.json` içindedir (Firestore8790, Storage9199). Auth uygulamada Email/Password ile çalışır; mevcut demo rules araçları test kimliklerini kendileri oluşturur. Uygulamanın hazır demo ortam seçicisi veya emülatöre otomatik bağlantısı yoktur. Testler yalnız sabit `demo-evortak` ortamında çalışır. Örnek backend komutu: `firebase emulators:exec --project demo-evortak --config firebase.rules.json --only firestore "python3 tool/check_household_rules.py"`. Storage araçlarında gerekli `firestore,storage` servisleri birlikte açılır. Canlı deployment veya yeni faturalandırma bu kurulum denetiminin otomatik parçası değildir.
5. `flutter analyze` ve değişen kümenin anlamlı `flutter test test/<ilgili>_test.dart` kapsamını çalıştır. EV-10 kalite kapısı ve ilgili son kümenin kabulünde `flutter test` tam paketi, doğrudan backend izin/ret/yarış ve gerçek repository→rules akışı. Sadece statik metin taraması güvenlik kanıtı değildir.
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

## Sonradan eklenen yeniden üretim rehberi

1. Ayrı, boş çalışma alanında [ana dizindeki](../prompts/README.md) sırayla [BAGLAM](../prompts/Rules/general_rules.md), 01–07 bağlamı ve ilgili EV adımlarını kullan. Özgün uygulamanın kodlarını, testlerini, arşivi, eski sonuçları ve kimlik bilgilerini girdi olarak verme.
2. Dizindeki sırayı izle. Ortak talimatı, ilgili davranış bölümünü, seçili küçük P metnini, AC koşulunu ve güncel okuma ekini birlikte ver. Sadece önceki adımlarda üretilen çıktıları kullan. Eski dosya bağlantılarını haricî kaynak ihtiyacı olarak yorumlama.
3. Her dilimde çalıştırılabilir çıktı iste. Sonraki dilime bırakılan bağımlılığı kaydet. Örneğin kişisel görevler için önce boş başlığın reddini, ardından geçerli başlığın kaydını ve yeniden açılışını sına.
4. Çıktı tamamlanınca ayrı değerlendirmede 02'deki 56 ürün koşulunu, 04'teki yapıları, 05'teki ekranları ve 06'daki izinleri karşılaştır. Sonuçları eşleşti, farklı, engelli veya çalıştırılmadı olarak ayır. Kayıtlı proje testleri yeni üretimin sonucu sayılmaz. Benzerlik oranı ölçülmüş kabul edilmez.

## Test koşumu ve kayıt

| Sıra | İşlem | Kayda girecek bilgi |
|---|---|---|
| 1 | flutter --version ve flutter devices | SDK, platform, hedef ve incelenen sürüm |
| 2 | flutter analyze | Çıkış kodu ve bulgular |
| 3 | flutter test test/personal_flows_test.dart | Örnek dar kontrol. Değişen kapsama göre 08'den seç |
| 4 | flutter test --reporter expanded | Toplam geçen, başarısız ve atlanan testler |
| 5 | Ayrı demo emülatöründe rules ve gerçek adaptör testleri | Proje kimliği, servis, veri hazırlığı, beş dosyanın ayrı sonuçları |
| 6 | İmzalı iOS ve iki oturum | Cihaz, hesap rolü, işlem, beklenen ve gözlenen davranış |

[Beş adaptör testinin çalıştırıcısı](../../tool/check_archive_wires.py) yerel demo verisini her dosya öncesi temizler ve sabit Flutter yolu kullanır. Yalnız ayrılmış geçici test ortamında, gerekli izinle ve çalışan Firestore emülatöründe kullanılır. Bu belge çalıştırma veya silme onayı vermez. Storage için ayrıca Storage emülatörü gerekir. Başarısız ilk deneme ve tekrar ayrı satırlarda tutulur.

## Tarihsel Koşum ve Belge Kayıtları

> **Güncel kullanım / okuma eki** · Aşağıdaki sonuçlar ve bekleyen maddeler kendi kayıt anını gösterir. Son durum için en üstteki tabloyu kullan.

### 26 Aralık 2026 — Sonradan eklenen doğrulama kaydı

**Tam Flutter koşumu başarısız.** 19.17–19.20 (Türkiye, UTC+3) · Git HEAD `62e7c10` · macOS 27.0.1 arm64 · Flutter 3.47.6 stable · Dart 3.13.5 · Python 3.13.5 · Firebase CLI 16.0.1 · OpenJDK 26.0.1. Bu ek geçmiş DEV sonuçlarını korur.

| Sıra | Koşum | Gözlenen sonuç |
|---|---|---|
| 1 | `flutter analyze --no-pub` | Çıkış 0, `No issues found! (ran in 1.7s)`. İlk girişim SDK önbelleği izninde durdu. |
| 2 | `flutter test` | Çıkış 1, `00:15 +388 ~5 -2: Some tests failed.` 395 testten 390'ı çalıştı, 388 geçti, 2 başarısız, 5 atlandı. |
| 3 | `tool/check_*_rules.py` | 17/17 betik çıkış 0, 1.588 PASS satırı. |
| 4 | Hedefli Flutter tekrarı | Çıkış 1, `+3 -2`. Filtre 5 test seçti. Aynı iki hata tekrarlandı. Bu sayılar tam koşuma eklenmedi. |

#### Başarısız senaryolar

> **Güncel kullanım / okuma eki** · Bu iki bağlantı, eski gezinme kodunun görülebildiği 62e7c10 sürümüne gider. Güncel satırlar için [08](08-izlenebilirlik.md) tablosuna bak.

İki hata da `Bad state: No element` verdi. Aşağıdaki konumlar hatanın gözlendiği adımı gösterir. Kök neden henüz doğrulanmadı.

- **AC-EV-33.2/3** · [household_finance_feedback_test.dart](https://github.com/aliddonmez/evortak-mobile/blob/62e7c10f899e5f2ebe9a2655693033073878493a/test/household_finance_feedback_test.dart#L101) · 124. satırdan çağrılan yardımcı, “Evi sil” için dokunulabilir ilk öğeyi bulamadı. Finans açıklaması ve üyeliğin korunması bu koşumda doğrulanamadı.
- **AC-EV-38.10** · [admin_transfer_test.dart](https://github.com/aliddonmez/evortak-mobile/blob/62e7c10f899e5f2ebe9a2655693033073878493a/test/admin_transfer_test.dart#L222) · “Yönetici devri” öğesine kaydırma sırasında durdu. Ayrı devir ekranının açıldığı doğrulanamadı.

İlk tekrar girişiminde `-n` tanınmadı (çıkış 64, test çalışmadı). Çalışan filtre aşağıdadır.

```sh
flutter test --no-pub test/admin_transfer_test.dart test/household_finance_feedback_test.dart --name 'AC-EV-38\.10 |AC-EV-33\.2/3 delete'
```

#### Yerel kural kontrolleri

Geçici kopyada `firebase.rules.json` ile `demo-evortak` kullanıldı. Firestore 127.0.0.1:8790 ve Storage 127.0.0.1:9199 üzerinde çalıştı. Her betik ayrı Python sürecinde boş demo Firestore verisiyle başladı. Finans örneklerini `tool/generate_finance_fixtures.dart`, iki sayfalık sentetik PDF'yi `tool/check_document_pdf.swift` üretti. macOS PDFKit hazırlığında 8 kontrol geçti ve CoreGraphics bir PDF tanısı yazdı. Bu 8 kontrol aşağıdaki sayıya dahil değildir.

| Betik (tool/) | Geçen kontrol |
|---|---:|
| `check_household_rules.py` | 114 |
| `check_admin_transfer_rules.py` | 84 |
| `check_archive_rules.py` | 75 |
| `check_bulk_task_repair_rules.py` | 18 |
| `check_document_rules.py` | 40 |
| `check_finance_rules.py` | 69 |
| `check_finance_v2_rules.py` | 69 |
| `check_notification_rules.py` | 51 |
| `check_receipt_badge_rules.py` | 28 |
| `check_receipt_rules.py` | 80 |
| `check_shopping_participation_rules.py` | 34 |
| `check_shopping_rules.py` | 156 |
| `check_task_history_rules.py` | 44 |
| `check_task_participation_rules.py` | 228 |
| `check_task_repeat_rules.py` | 259 |
| `check_task_rotation_rules.py` | 41 |
| `check_task_rules.py` | 198 |
| **Toplam** | **1.588** |

Storage günlüğünde `storage.rules` 6:37, 26:13 ve 17:13 konumlarında `Null value error` görüldü. Hangi senaryolardan kaynaklandığı doğrulanmadı. Java ayrıca `sun.misc.Unsafe` kullanımı için uyardı. Betiklerin tümü geçti. Canlı Firebase kullanılmadı.

#### Atlanan ve bekleyen kontroller

- `TASK_WIRE_BACKEND=true` verilmediği için `test/` altında `task_wire_backend_test.dart`, `finance_notification_wire_test.dart`, `finance_v2_wire_test.dart`, `admin_transfer_wire_test.dart` ve `home_archive_wire_test.dart` atlandı. Python betikleri bu beş adaptör testini kapsamaz.
- Gerçek iPhone'da yetkili ödeyene Türkiye saatiyle 10.00'da fatura bildirimi teslimi bekliyor. Bu turda cihaz testi yapılmadı.

### 26 Aralık 2026 — Adım 5/6 · Navigasyon güncellemesi sonrası doğrulama eki

**19.28.44–19.29.02 (Türkiye, UTC+3)** · macOS arm64, Flutter 3.47.6. Yerel çalışma ağacında `flutter test` çıkış kodu 0 ile tamamlandı. 395 testin 390'ı çalıştı, **390 geçti, 0 başarısız, 5 atlandı**. Son satır `00:15 +390 ~5: All tests passed!`

P-EV-43.1 kapsamındaki **Evim → Ev ayarları** yolu iki teste uygulandı. Önceki hata satırları değişiklik öncesi sürüme aittir.

- [AC-EV-33.2/3 · Evi sil](../../test/household_finance_feedback_test.dart) geçti. Finansal ret mesajı, üyeliğin korunması ve silme yapılmadığı kontrol edildi.
- [AC-EV-38.10 · Yönetici devri](../../test/admin_transfer_test.dart) geçti. Ayarlardaki düğme üzerinden ayrı ekranın doğru ev için açıldığı ve geri dönüşten sonra yönetim dönemi değişince davetlerin yenilendiği doğrulandı.

İki dosyada hedefli `flutter analyze --no-pub` bulgu vermedi. Uygulama ve Firebase kuralları değişmedi. Emülatör kontrolleri bu turda tekrarlanmadı.

#### Kullanıcı tarafından ayrıca doğrulananlar

| Kontrol | Sonuç |
|---|---|
| 5 wire testi | Kullanıcı bildirimi olarak geçti |
| Gerçek iPhone’da Türkiye saatiyle 10.00 fatura alarmı | Kullanıcı bildirimi olarak geçti |

Beş wire testi bu standart koşumda atlandı. İki bildirim de kullanıcı beyanına dayanır ve 390 otomatik sonuca eklenmedi.
