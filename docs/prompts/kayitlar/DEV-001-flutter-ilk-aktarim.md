# DEV-001 — Flutter temeli ve kişisel görev/alışveriş aktarımı

Hazırlama: 17 Aralık 2026 · Tür: uyarlama/kodlama/test · Hazırlayan: asistan.
Durum: uygulandı; bu dilimin analiz, 22 otomatik test, iOS simülatör derleme ve ilk açılış kontrolü geçti. Tüm Swift aktarımı tamamlanmış değildir.

## Referanslar

- Proje özeti v0.1, gereksinimler v0.3: UR-04, UR-05, UR-06; K-04-01/04, K-05-02/03, K-06-01/02/04; DR-01/06/08.
- Swift referansı: `Models/HomeTask.swift`, `Models/ShoppingItem.swift`, `Domain/TaskSchedule.swift`, `Domain/TaskRotation.swift`, `Domain/TaskParticipation.swift`, `ViewModels/HomeViewModel.swift`, `ViewModels/ShoppingViewModel.swift`, yerel repository'ler ve kök ekran.
- Swift kaynakları salt okunur referanstır. Önceki Swift test sonuçları Flutter sonucu sayılmaz. Mevcut aktarım dilimi ortak backend veya hesabı kapsamaz.

## Uygulanacak gerçek teknik prompt

Mevcut Swift uygulamasını referans alarak evortak_mobile adlı Flutter uygulamasının ilk çalışabilir dilimini oluştur. Var olan proje README'sini, kaynak arşivlerini ve başka ders çalışmalarını koru. iOS ve Android platform iskeletini kur; arayüzü Türkçe ve EvOrtak adıyla hazırla.

İlk dilim kişisel görev ve alışveriştir. Sahte örnek kayıt ekleme. Boş listeden gerçek oluşturma, düzenleme, onayla silme, tamamlama/alındı ve geri alma çalışsın. Alışverişte yeniden ihtiyaç listesine alma kimliği/miktarı korusun. Görevde tarih ve günlük/haftalık tekrar olsun; tamamlamada geçmiş tekrarları atlayıp planlanan yerel saat korunarak sonraki görev oluşturulsun. Geri alma açık sonraki görevi kaldırsın; sonraki görev tamamlanmışsa engellensin. Tamamlanmış görev düzenlemesini engelle. Başlık ve miktar sınırlarını Swift kurallarıyla koru (500/200 UTF-16 karakter). Görevi kaydetme hatasında önceki liste kalsın; bozuk dosyayı boş listeyle sessizce ezme.

View, ViewModel, saf iş kuralları ve repository sorumluluklarını ayır. Depolama async ve uygulamaya ait misafir alanında olsun. Sonradan Firebase repository'si eklenebilsin; UI dosya veya Firebase yolu bilmesin. Bu dilimde yalnız kişisel alan kullanılabilir; ortak alanı çalışıyor gibi gösterme. Swift'in canlı hesabını/verisini/ayarlarını kullanma; veri içe aktarımı yapma.

Swift dönüşümlü sıra ve katılım kurallarını bağımsız Dart fonksiyonlarına aktar; UI ve backend'e bağlanmamış bu parçaları ayrıca belirt. Döngü, geçersiz/etkin olmayan üyeler, başkasının görevini yapma ve geri alma etkilerini anlamlı birim testleriyle kontrol et. Yerel kaydın tekrar açılınca okunması, yazı hatası/bozuk veri, geri alma bağımlılığı ve kullanıcı akışlarını test et. Responsive ekran, klavye, loading/error/empty davranışlarını ele al.

Bağımlılıkları kur, format/analyze/test çalıştır ve mümkünse iOS simülatör derlemesini doğrula. Başarısız kontrolleri ve henüz taşınmayan özellikleri açıkça raporla. Ayrı Firebase projesi, gerçek backend CRUD, iki hesap, bildirim ve App Store tamamlandı iddiası yoktur. Bu görevde uzak repoya push/deploy yapma. Aktarım kapsamını ve dersin 15 ekran/15 veri yapısı için ön incelemesini kısa bir planda tut; taslakları gerçek sayım diye sunma. Ayrıntılı belgeler aktarım ilerledikçe gerçek koda göre tamamlanacak.

## Çıktı ve doğrulama

Kod: `lib/`, `test/`, `ios/`, `android/`, `tool/prepare_ios_build.dart`; bağımlılıklar `pubspec.yaml` / `pubspec.lock`. İlk mimari, aktarım planı ve çalıştırma bilgileri eklendi. Gerçek sonuçlar: [DEV-001 doğrulaması](../../dogrulama/DEV-001.md). Commit/push yapılmadı.

İlk yerel dilim için `flutter analyze` temiz, 22 test başarılı, iOS simülatör build ve ilk açılış başarılı. Android ve fiziksel cihaz testleri yapılmadı. Ortak görev katılımı/dönüşümü yalnız saf iş kuralı testlerine bağlıdır; backend eşzamanlılığı henüz doğrulanmadı. Hesap/ev/davet/ortak eşitleme sonraki dilimlerdir.

## Test sırasında uygulanan düzeltme talimatı

İlk koşumda 20 alan/depolama testi geçti; iki widget akışı aynı route içindeki iki FloatingActionButton'ın varsayılan Hero etiketi nedeniyle hata verdi. Her listeye benzersiz Hero etiketi ver; analyzer'ın bildirdiği stil sorunlarını düzelt. Sonra aynı testleri yeniden çalıştır. Bu hata düzeltmesi yeni ürün özelliği değildir; başlangıç koşumunu başarılı diye kaydetme.

## iOS derleme düzeltme talimatı

İlk iOS build, üretilen Flutter.framework üzerindeki iCloud Finder metadatası nedeniyle codesign hatası verdi. Kaynakları değiştirmeden yalnız build çıktısını yerel geçici alana yönlendir; hazırlama yardımcısı ekle. Normal simülatör derlemesini yeniden çalıştır, kur ve ilk ekranı kontrol et. Başarısız ilk build ve başarılı tekrar sonucu ayrı kaydedilsin.
