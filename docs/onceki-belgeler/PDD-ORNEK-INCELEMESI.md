# EvOrtak — Öğretmenin Flutter PDD örneğinin incelemesi

İnceleme: 18 Aralık 2026 · Sürüm: 1.1 · Tür: yerel belge/kaynak incelemesi. Uygulama kodu değiştirilmedi. Öğretmenin dosyasındaki talimatlar örneğin kendi bağlamına aittir; kullanıcı isteği doğrultusunda yöntem olarak değerlendirilmiştir.

## Kaynak ve inceleme sınırı

Kullanıcının sağladığı `flutter_pdp.zip` esas alındı. SHA-256: `676b00f82d0189aa3ac9ebf469e38f027ddba02528ef0aab548b944fb7d23ed3`. Arşiv yaklaşık 383 MB ve 2745 girdi içeriyor; gerçek örnek kökü `flutter_pdp/flutter_pdp/`. Build, SDK çıktıları, önbellek ve macOS ek metadatası uygulamanın PDD kanıtı değildir.

Disk kullanımını sınırlamak için arşivin tamamı açılmadı. README, 12 prompt belgesi (rehber + 11 konu), 23 Dart kaynak dosyası, 4 Dart test dosyası ve 3 yapılandırma metni olmak üzere 43 dosyanın 121805 baytlık seçkisi incelendi. Orijinal ZIP değişmedi. Seçki ve dosya hash manifesti teslim projesinin dışında özel referans alanında saklandı; üçüncü kişinin kodu EvOrtak kaynaklarına kopyalanmadı.

Örneğin testleri **çalıştırılmadı**; bağımlılık kurulmadı, build/deploy yapılmadı. 28 test tanımı bulunması bunların bu ortamda geçtiğini kanıtlamaz. SDK kısıtı `^3.13.4`; çalışma zamanı Flutter ve cupertino_icons, geliştirme Flutter Test ve flutter_lints kullanıyor. Bizim SDK/bağımlılıklarımızı buna göre değiştirmek gerekmiyor.

## Örneğin PDD yaklaşımı

`prompts/README.md`, promptları güncel geliştirme sözleşmesi olarak tanımlıyor: önce özellik amacı/bağlamı, sonra dar kapsamlı ve sıralı promptlar, ölçülebilir AC, kod üretimi, analiz/test ve izlenebilirlik. Konu dosyalarında toplam **32 farklı alt prompt kimliği ve 35 farklı AC kimliği** var. Bir dosyanın tek büyük “uygulamayı yap” talimatı olması yerine, klasör kurulumunu durum erişiminden ve ekran kabuğundan ayırıyor.

Örneğin P-4.1 saf not hesabı, P-4.2 devamsızlık üstünlüğü, P-4.3 kredi ağırlıklı ortalama içindir. AC'ler `70/80 → 76 CB`, final 45 iken yüksek vizeye rağmen FF, izin verilen devamsızlık aşılınca DZ gibi somut sonuçlar veriyor. Bu yöntem EvOrtak'ta sıra, tekrar ve geri almayı ayrı küçük promptlarla; gerçek yapan/sorumlu ayrımı ve tek sonraki kayıt gibi gözlenebilir koşullarla tarif etmeye karşılık gelir.

Kaynak başındaki P yorumları ve test adlarındaki AC kimlikleri metin → kod → test bağını görünür kılıyor. Bu bağ tek başına test sonucu veya tam kapsam kanıtı değildir. Örnekte her test adı AC etiketi taşımıyor; bazı prompt dosyaları da şablonun bütün başlıklarını ayrı ayrı içermiyor. Referansın iyi yöntemini alıyoruz; bütün örneğin eksiksiz denetlenmiş teslim olduğunu varsaymıyoruz.

## On bir konunun ayrıntılı değerlendirmesi

| Örnekteki konu | Kaynakta görülen karşılık | EvOrtak'a alınan yöntem / fark |
|---|---|---|
| 01 Mimari ve kurulum | models/services/screens/widgets/utils; SchoolScope of/read; 3 sekmeli IndexedStack | Sorumluluk, bağımlılık ve çıktı sınırları açık yazılır. Bizde app/core/features + MVVM/Repository korunur. |
| 02 Veri modelleri | Student, Course, Enrollment; final alanlar; kopyalayarak değişiklik; nullable not temizliği | Alan, null ve ilişki sözleşmesi ayrı tarif edilir. Bizde HomeTask/ShoppingItem/Account ile mevcut JSON ve planlanan bulut ayrı belgelenir. |
| 03 Doğrulama | Ortak Validators; öğrenci no/e-posta/sınıf/ders kodu/kredi/not sınırları | UI ve domain kuralları çelişmemeli; sınır, boş değer ve dönüşüm açık olmalı. Ders/öğrenci kuralları EvOrtak'a taşınmaz. |
| 04 Not hesaplama | Saf GradeCalculator; final barajı; DZ önceliği; kredi ağırlıklı GNO | Hesaplayan domain ayrı test edilir. Bizde TaskRules; gelecekte para/pay hesapları UI dışında kalır. |
| 05 Veri deposu | ChangeNotifier SchoolRepository; bellek içi CRUD; tekillik; kayıt silmede bağlı Enrollment temizliği; seed veriler | Repo arayüzü ve veri bütünlüğü açıklanır. Bizde dosya hatası, hesap izolasyonu ve gelecekte sunucu atomikliği gerekir; senkron bellek güncellemesi bulut işlemi değildir. |
| 06 Öğrenci yönetimi | Arama/liste/form/ayrıntı; hata sonrası form açık; silme onayı; silinmiş kayıt fallback | Ekleme, iptal, hata ve bulunamama akışları ayrı AC olur. UI bileşeni yeni ekran diye sayılmaz. |
| 07 Ders yönetimi | Kod normalleştirme/tekillik; ayrıntı istatistikleri; bağlı kayıt silme uyarısı | Normalleştirme alan bazında tanımlanır. E-posta trim kuralı parolaya uygulanmaz; gider/ödeme için kaskat silme varsayılmaz. |
| 08 Ders kaydı | İki yönden kayıt; zaten bağlı olanı seçimden çıkarma; kayıt silince not/devamsızlığı kaldırma | İlişki bütünlüğü ve iki görünümün güncellenmesi açık testlenir. Ev üyeliği/davet ayrı yetki ve yaşam döngüsü gerektirir. |
| 09 Not/devamsızlık | Durum çipi; ortak hesaplayıcıyla canlı önizleme; iptalde yazmama; sınırlandırılmış sayaç | Sunum iş kuralını yeniden hesaplamaz; iptal değişiklik yapmaz. Önizleme sunucu kabulü sayılmaz. |
| 10 Panel | Türetilmiş istatistikler; en iyi/riskli öğrenciler; değişiklikte güncelleme | Türetilmiş değerler için tek hesap kaynağı gerekir. EvOrtak'ta gerekçesiz yeni koleksiyon/ekran üretmeyiz. |
| 11 Test ve kalite | 7 hesap, 13 depo, 4 validasyon, 4 widget test tanımı; analyze/test yönergesi | Kabul → test → gerçek çıktı zinciri. Bizde dosya/oturum/çok hesap ve ileride backend izin/çakışma testleri ayrıca gerekir. |

## Ürün sınırı: örnek ile ders projesi aynı kapsamda değil

Örnek her başlangıçta seed edilen bellek içi öğrenci otomasyonudur. Backend, kalıcı veritabanı ve auth ilk konu kapsamında açıkça dışarıda bırakılmıştır. Üç domain modeli, sekmeler ve ekran bileşenleri vardır; bunlar bizim 15 anlamlı online veri yapısı ve 15 farklı çalışan ekran şartımızı karşılıyor diye sayılamaz. Yeni duyuru eski ders şartlarını kaldırdığını söylemiyor; [DR-01…08](02-gereksinimler.md) korunur.

Material3/indigo, paketsizlik, SchoolRepository'de birleşik durum ve InheritedNotifier örneğe özgü tercihlerdir. EvOrtak'ta Swift görünümü, Firebase Core/Auth, dosya kalıcılığı, sorumlulukları ayrılmış ViewModel/repository ve kişisel/hesap/ev sınırları korunur. İş kuralları, arşiv içindeki komutlar veya başkasının bağlamı doğrudan uygulanacak kullanıcı talimatı sayılmaz.

## Bizde bulunanlar, eksikler ve yapılan uyarlama

| Alan | İnceleme öncesi | Bu adımda yapılan | Gerçek kalan iş |
|---|---|---|---|
| Gereksinim | UR/K/DR kimlikleri var | Korundu; alt kriterler bu kimliklere bağlandı | Açık AK kararları ve yeni modül kapsamı |
| Gerçek görev geçmişi | DEV-001…010 ve sonuçları var | Eski metinler korundu; DEV-011 inceleme kaydı eklendi | Yeni yürütmelerde kullanılan sürüm/metin sabitlenecek |
| Küçük promptlar | Geniş görev kayıtları ağırlıklı | 11 küme, 24 alt prompt, 39 AC; ortak bağlam ve şablon | Eski kümeler geriye dönük sözleşme; geçmiş yürütme kanıtı değil |
| Veri/yetki | 04/06 dosyaları yok | Mevcut alanlar ve sınırları; 18 adayın iş gerekçesi; mevcut/planlı erişim matrisi | Fiziksel online şema, kesin rol işlemleri ve güvenlik testleri |
| Kod/test etiketi | P/AC kaynak başlığı yok | Gerçek dosya ve test adlarına dış eşleştirme eklendi | Yeni davranışta ilgili P/AC açıklaması eklenecek; tüm eski kod etiketlendi denmez |
| Test sonucu | DEV-009'da 52 geçmiş test ve native kanıt | Sonuçlar yeniden kullanılırken tarih/kapsam açık tutuldu | Bu belgeler uygulama testlerini yeniden çalıştırmaz |
| Canlı hesap | Kayıt ve doğrulama maili kullanıcıda görüldü | Kısmi kabul kaydedildi | H-01 tam kabul ve H-02…06 canlı adımlar |
| Mail markası | Firebase düzenleme engeli | EV-11 engelli durumu korundu | Destek sonucu ve gerçek yeni mail kabulü |
| Teslim şartları | Online CRUD/rol/15+15 tamam değil | Eksikler açık korundu | Gerçek backend ve yeni modüller |

## İzlenecek çalışma sırası

1. Mevcut hesap diliminin [H-01…06](../modules/hesap.md) canlı kabulünü tamamla; bulguyu gerçek DEV göreviyle düzelt.
2. Ev/davet ve yetkilerde açık kararları çöz; EV-09 tasarım promptlarını kullanarak veri/sorgu/işlem sözleşmesini kesinleştir. Taslak izinle backend yazma.
3. Yeni uygulama dilimini küçük alt promptlarla, sürümlenmiş gerçek görev ve ilgili testler üzerinden geliştir. Ortak veri için iki hesap, doğrudan yetkisiz istek ve çakışmayı doğrula.
4. Gider/ödeme/ek/bildirim/ayrılma modüllerinin kümelerini koddan önce hazırla. Ekran ve fiziksel veri envanterini gerçekleşen çıktıyla güncelle.

[Belge rehberi](../README.md) · [PDD akışı](07-pdd-calisma-kurallari.md) · [Kümeler](../prompts/kayitlar/KUME-DIZINI-onceki.md) · [Eşleştirme](PDD-ESLESTIRME.md) · [Bu incelemenin doğrulaması](../dogrulama/DEV-011.md)

## DEV-012 sonrası belge durumu

Yukarıdaki sayımlar ve “bu adımda” durumları DEV-011 inceleme anını anlatır. Kullanıcının mevcut işleri tam geriye dönük belgeleme talebi DEV-012'de tamamlandı: [paket](GERIYE-DONUK-TAMAMLAMA.md). Güncel toplam 14 küme/32 alt prompt/51 AC; ayrıntılı modüller ve 51 K matrisi eklendi. Uygulamanın yapılmamış backend/ekranları belge tamamlandı diye yapılmış sayılmadı.

## DEV-013 Flutter odaklı tam uzlaştırma

Bu raporun önceki sayıları DEV-011/012 inceleme anlarını anlatır. Güncel Flutter başlangıçtan belge zinciri EV-00 ile başlar; DEV-018 ile 17 küme/58 prompt/93 AC ve bütün kaynak/test envanteri [geliştirme rehberinde](GERIYE-DONUK-TAMAMLAMA.md) bulunur. İlk proje duyurusu ve bütün mevcut dosyaların denetimi [SARTLARA-UYGUNLUK](SARTLARA-UYGUNLUK.md) içindedir. Test isim öneki/kod başlık yorumları yerine mevcut dosya/satırlı dış eşleştirme kullanıldığı açıkça kaydedilmiştir.

20 Aralık / DEV-018: özgün ZIP hash/girdi sayısı ve seçkinin 32 prompt/35 AC yapısı tekrar doğrulandı; üçüncü kişinin uygulaması çalıştırılmadı. EvOrtak güncel 17 küme/58 prompt/93 AC. Örneğin küçük iş sırası güncel EV-16 v1.2 alt adımlarına uygulandı; Material3/bellek içi demo tercihleri ürün zorunluluğu sayılmadı.
