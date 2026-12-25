# FL-00 — Başlangıç ve tüm promptların ortak bağlamı

Sürüm: 1.2 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Boş Flutter projesinden geliştirilecek EvOrtak için tek güncel hedefi, çalışma sınırını ve PDD yöntemini kur.

## Bağlam
Gereksinim:UR-01…12; DR-01…08. Önkoşul:Boş çalışma klasörü; önceki sohbet, çalışan uygulama, kaynak kodu, haricî uygulama kodu veya ek ürün tarifi yok. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

Ürün: Türkçe EvOrtak; ev arkadaşlarının kişisel alanlarından ayrı ortak görev, alışveriş, masraf, ödeme ve ev yönetimi uygulaması. iOS gerçek çalışma hedefi; Android iskeleti bulunur, Android Firebase/PDF/alarmlar test edilmeden destek iddiası yok. Web demo veya ekran maketi teslim değildir.

Güncel teknik hedef Flutter3.47.6/Dart3.13.5 (SDK kısıtı ^3.13.0), paket adı evortak_mobile, iOS bundle com.evortak.evortakMobile. Doğrudan bağımlılıklar: app_links7.2.2, characters1.4.1, cloud_firestore7.3.0, cupertino_icons2.0.0, file_selector1.1.0, firebase_auth7.2.0, firebase_core5.3.0, firebase_storage14.2.0, image_picker1.2.4, path_provider2.1.6, share_plus13.3.1, uuid4.7.0; Flutter/localizations/test SDK sürümünden; flutter_lints6.0.0. Gerçekte çözülen lock kaydedilir; bir sürüm kullanılamıyorsa eksik/uyumsuzluğu bildir, sessiz yükseltip aynı koşum deme.

Mimari MVVM+Repository: lib/app bileşim/kapsam; lib/core/{data, application, presentation}; lib/features/<özellik>/{domain, data, application, presentation}. Domain saf Dart; repository portu domain/core; Firebase/dosya/native yalnız data; VM portlarla koordinasyon; View kural veya SDK işlemi yapmaz. ChangeNotifier/Stream; bağımlılıklar main/bootstrap'ta kurulur. Her model immutable veya derin değiştirilemez snapshot.

Ders kapıları: DR-01 Flutter ve gerçek mobil çalıştırma; DR-02 en az 15 anlamlı online veri yapısı; DR-03 en az 15 çalışan kullanıcı ekranı; DR-04 gerçek backend CRUD/kalıcılık; DR-05 auth/çoklu rol/ev-sahiplik yetkisi; DR-06 loading/error/empty/retry,320 px ve2x yazı; DR-07 koddan önce küçük prompt/AC; DR-08 gereksinim→prompt→çıktı→test→gerçek sonuç izi. Testlerin beklentilerini sonucu çalıştırılmış gibi yazma.

Ürün gereksinim grupları: UR-01 hesap/kişisel izolasyon; UR-02 ev/davet; UR-03 rol-sahiplik; UR-04 görev/atama/üstlenme; UR-05 tekrar/sıra/gerçek geçmiş/ayrılan üye onarımı; UR-06 alışveriş; UR-07 gider/fatura/pay; UR-08 ödeme/karşılıklı düzeltme; UR-09 masraf belgesi/kota; UR-10 alıcı bildirimleri/hesap tercihleri/yerel alarmlar; UR-11 ayrılma/devir/arşiv; UR-12 offline/eşitleme. K-01-05 profil adı ve K-05-05 toplu onarım da kapsamdır. Bütün FL dosyaları bu teslim klasöründedir; ilgili analiz/tasarım belgeleriyle birlikte okunur.

Güncel gezinme sırası sabittir: Bugün, Alışveriş, Masraflar, Evim, Hesabım. Kişisel veriler cihazda guest/UID JSON; ortak işlevler gerçek Firebase Auth/Firestore/Storage; kişisel bulut eşitleme yok. Yöneticilik profil adından/e-postadan türetilmez. Ali yönetici, Saner ve Mert üye yalnız yeni sentetik test hesabı bağlamıdır.

**Çalışma ortamı:** uygulama çalışma ortamı ile backend test ortamını ayır. `lib/core/data/firebase_runtime.dart`, yerel `lib/firebase_options.dart` seçenekleriyle `evortak-flutter` proje kimliğini doğrular; başka proje kimliği başlangıç hatasıdır. Uygulamanın hazır bir demo/üretim ortam anahtarı veya emülatöre geçiş seçicisi yoktur. Emülatör `demo-evortak` ve `firebase.rules.json` yalnız ayrı test araçlarının ortamıdır; uygulama arayüzü otomatik olarak oraya bağlanmaz. Mevcut online kabul Frankfurt Firestore ve Iowa Storage ortamına aittir. Yetkili geliştirici yerel Firebase/iOS seçeneklerini hazırlar; bu dosyalar olmadan runtime kişisel devam seçeneği derleme hatasını çözmez. Test amaçlı SDK emülatör aracı ayrı bir giriş noktasıdır. Auth Email/Password ve Türkçe doğrulama/sıfırlama kullanılır. Yeni proje/servis/faturalandırma veya deployment bu sözleşmenin otomatik adımı değildir. Sırlar, Apple team ve yerel bağlantı dosyaları Git dışındadır.

**Veri envanteri:** D01 ev, D02 güncel üyelik, D03 ev profil adı, D04 davet, D05 görev, D06 ürün, D07 gider, D08 gerçekleşme, D09 hesap bildirim tercihi, D10 alıcı bildirimi, D11 devir talebi, D12 arşiv hakkı, D13 canonical ödeme, D14 düzeltme talebi, D15 fatura şablonu, D16 masraf eki. Alan/yollar ilgili FL kümelerinde tamamlanır. Auth alanı/yerel dosya/enum/_state/financeChecks/guard/migration/kota/bellek kopyaları yeni iş yapısı sayılmaz.

**15 ekran amacı:** E01 Bugün; E02 görev formu; E03 alışveriş; E04 ürün formu; E05 Hesabım (giriş/kayıt/oturum tek); E06 Evim; E07 cihaz hatırlatma ayarları; E08 bağımsız pay hesaplayıcı; E09 Masraflar; E10 gider formu; E11 gider ayrıntısı; E12 görev ayrıntısı ve gerçek geçmiş; E13 bildirim merkezi/hesap tercihleri; E14 yönetici devri; E15 ev arşivleri. Ekle-düzenle/rol varyantı, picker, onay, belge zoom ve arşiv kategori durumları yeni ekran diye sayılmaz. Davet/ev ayarları alt rotaları gerçek çalışır ama bu minimuma ayrıca eklenmez.

Dış kapsam: görev fotoğrafı, OCR/LLM ile masraf çıkarma, banka/kart transferi, Apple giriş, hesap silme, uzaktan push/FCM/APNs/Functions, çoklu ek/Word/Excel/dışa aktarma, arşiv yeniden açma/paylaşma. UI fotoğraf eklemekten otomatik borç üretemez. Eksik ürün bilgisinde varsayımı ayrı bildir; altyapı sırlarını isteme. Önce her küçük promptu, sonra gerçek çıktısını/testini uygula; bütün paketi tek dev kod üretimi gibi atlama.

**Geliştirme sırası ve bağlam:** FL-00…21 sırası bağlayıcıdır. FL-00 kabuk, FL-02 yerel kalıcılık, FL-03 Auth, FL-04/05 üyelik, FL-06 domain/UI, FL-07 ortak veri adaptörü üretir. Henüz üretilmemiş özelliğe import ekleme; portları tanımlayıp sonraki aşamada somut adaptörle bağla. FL-08 geçmişini eklerken FL-07 complete/undo işleminin history atomikliğini birlikte tamamla. FL-13/14 finansı, FL-15 sürüm uyumluluğunu, FL-16 şablonları kurar. FL-17 bildirim modülünde önceki kaynak işlemlerine atomik bildirim hook'ları eklenir; bildirim üretimi sonradan bağımsız istemci yazısı olamaz. FL-19 arşiv okumasına FL-20 belge izni eklenir. Bu bütünleştirmeler ilgili sonraki kümenin çıktı kapsamındadır. Geçici port/kabuk, nihai özellik kabulü değildir.
**Genel hata sözleşmesi:** Her asenkron işlem loading/busy, başarı, empty, bulunamadı/erişim kaybı, doğrulama, bağlantı, sunucu reddi ve bozuk veri durumlarını ayırır. İstek süresi dolması sunucuya gönderilmiş yazıyı iptal etmez. Aynı eylem beklerken ikinci gönderim kapalı; iptal yalnız başlamamış formu kapatır. Görünen hata yanında uygun yeniden deneme vardır; yetki kaybında eski kayıt gizlenir. Bozuk veriyi boş sayıp üzerine yazma. Günlüklere parola, oturum, davet bağlantısı veya dosya baytları yazma.
**Yerelleştirme:** Bütün kullanıcı metinleri Türkçe, kod tanımları İngilizce; tarih ve para tr_TR. İşlem kimlikleri güvenli tekil UUID, UID gerçek Auth kimliğidir; görünen ad yetki sağlamaz. Sunucu kabul zamanında Firestore serverTimestamp, takvim planında cihazın yerel takvimi, fatura vadesinde sabit Türkiye UTC+03 kullanılır. Yalnız client-ms olduğu belirtilen eski finans olayları sunucu zamanı diye gösterilmez.

## Sıralı küçük promptlar

### P-FL-00.1 — Boş proje ve bağımlılık bileşimi

```text
Yukarıdaki kimlikle Flutter iskeleti ve katman dizinlerini oluştur. main yalnız bootstrap ve bileşim kursun; henüz üretilmeyen özellik importlarını ekleme. iOS/Android iskeletini ayır; doğrudan paket sürümlerini lock ile sabitle. FL-01 için tema kabuğu üretilebilir fakat işlevsiz modülleri tamamlandı diye gösterme.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-00 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-00.2 — Ortam ve doğrulama portları

```text
Firebase initialize ve beklenen proje kimliği kontrolünü data adaptöründe, başlangıç loading/error/retry/kişisel-devam sunumunu ayrı bileşende kur. Uygulama yalnız yerelde hazırlanmış yetkili `evortak-flutter` seçeneklerini kullanır; yanlış proje veya SDK hatası açıkça gösterilir. Testlerin `demo-evortak` emülatör ortamı `firebase.rules.json` ile ayrıdır; uygulamaya bulunmayan ortam seçicisi veya otomatik fallback varmış gibi davranma. Eksik firebase_options.dart importu runtime hata ekranına ulaşmadan derlemeyi engeller.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-00 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-00.3 — Çalışma günlüğü

```text
Geliştirme için prompt kimliği/sürümü, gerçek değişen dosya, test komutu/ortamı/sonucu ve eksik altyapıyı kaydet. Her küme tamamlanınca ilgili AC'yi gerçek sonuçla eşleştir. Kaynak başlığında P-FL, test adında AC-FL kullan; bir test birden çok AC kapsarsa açık göster.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-00 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-00.1:** Boş klasör flutter analyze ile çözümlenebilir; olmayan özelliğe import veya fake tamamlandı durumu yok.
- **AC-FL-00.2:** Aynı paket/kimlik, Türkçe UI, beş sekme hedefi ve katman yönleri korunur; uygulamanın sabit proje kontrolü ile ayrı backend test ortamı karıştırılmaz.
- **AC-FL-00.3:** 16 yapı/15 ekran yalnız gerçek işlev ve kalıcı backend kanıtıyla sayılır; minimum sayıyı metin yazmak karşılamaz.
- **AC-FL-00.4:** Geliştirme girdisi 01…07 belgeleri ve sıralı FL promptlarıdır; gizli kimlik bilgisi veya haricî örnek uygulama kodu aranmaz. Çalıştırılmayan test açıkça bekliyor kalır.

## Çıktılar
- `lib/main.dart`
- `lib/app/firebase_startup.dart`
- `lib/core/data/firebase_runtime.dart`
- `pubspec.yaml`
- `pubspec.lock`
- `test/firebase_startup_test.dart`

## Kapsam dışı
Üretim verisi, eski repo veya sırların kopyalanması; servis oluşturma/yayın; çalıştırılmadan mobil/online kabul.
