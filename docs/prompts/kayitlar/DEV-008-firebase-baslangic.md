# DEV-008 — Firebase çalışma zamanı başlangıcı

Tarih: 18 Aralık 2026. Hazırlayan: asistan. Referans: AGENTS.md, UR-01, DR-04/06, mimari v0.2, DEV-006/007 ve resmi Firebase Flutter kurulum rehberi.

## Kullanılan teknik görev

Başarıyla üretilen iOS FlutterFire seçeneklerini yerel plist ile proje/bundle açısından karşılaştır. Firebase Core başlatmayı başlangıç bileşiminde ayrı bir veri/altyapı fonksiyonuna bağla; widget içine SDK çağrısı koyma. Yalnız yeni Flutter proje kimliği kabul edilsin. Başlangıçta loading ve Firebase'e özel hata/yeniden deneme sun; yapılandırma hatasını yerel kayıt okuma hatası gibi gösterme. Firebase kullanılamadığında mevcut kişisel listelere devam seçeneği ver. Kayıt şemaları, guest yolları ve ViewModel'ler değişmeyecek; kullanıcı kayıtları otomatik hesaba aktarılmayacak.

Bu adım iOS yapılandırması/SDK başlangıcıdır. Hesap ekranı, yeni hesap üretme, e-posta gönderme, Firestore veya online CRUD yapma. Normal imzalı simülatör derlemesini kullan; Auth eklentisi bulunduğu için kurmadan önce application-identifier/Keychain entitlement'ını kontrol et; gerekirse yalnız simülatöre özel dar uygulama kimliği ekle. Sırları/hesap verisini loglama. SDK başlatma sonucu online oturum veya backend kabulü sayılmasın.

Başlangıç loading, hata, yeniden deneme ve kişisel devam davranışını anlamlı widget testleriyle doğrula; mevcut regresyonları ve statik analizi çalıştır. Native iOS derlemesinde SDK çözümlemesini doğrula. Kurulum ve canlı açılış yapılabiliyorsa mevcut JSON'ları hash ile koruduğunu kontrol et. Yapılmayan/engellenen adımı açık kaydet. Swift ve diğer ders dosyaları değiştirilmez.

## Sonuç

Uygulandı. İlk disk alanı engelinden sonra analiz temiz, 32 test başarılı; native iOS SDK derlemesi ve normal simülatör imzası doğrulandı. Mevcut iPhone 17e sürümü kaldırılmadan güncellendi, iki misafir JSON dosyası aynı kaldı. Sistem günlüğünde doğru projeyle Core SDK başlangıcı görüldü. Hesap/online CRUD kapsamı henüz yok. Gerçek denemeler, engeller ve kanıtlar: ../dogrulama/DEV-008.md.
