# DEV-007 — FlutterFire paketleri ve araç hazırlığı

Tarih: 18 Aralık 2026. Hazırlayan: asistan. Referans: AGENTS.md, UR-01, DR-04, mimari v0.2, DEV-006.

## Kullanılan teknik görev

Yeni Firebase projesinin Apple kaydı tamamlandıktan sonra Flutter Firebase Core/Auth paketlerini uyumlu sürümlerle çözümle ve kilit dosyasını güncelle. Resmi FlutterFire kurulum yönergesini doğrula. Gereken Firebase/FlutterFire komut satırı araçlarını hazırla; kullanıcının Google oturum onayını kendisinin yapmasını sağla. Token isteme, kişisel giriş bilgisi veya erişim token'ı belgeye koyma. Sadece evortak-flutter hedeflenecek; eski Swift Firebase projesine işlem yapılmayacak. Google oturum açma/CLI yapılandırması gerekirse bu sınırda kullanıcıya tek somut adım ver. SDK kurulumu auth akışlarının tamamlanması sayılmaz. Henüz backend veri modeli veya güvenlik kuralları yayımlama; mevcut misafir verileri ve MVVM kodu korunacak. Çözümlenen paketleri analiz/mevcut testlerle doğrula; native paket indirme ve derleme sonucu ayrı belirtilir.

Kaynak: https://firebase.google.com/docs/flutter/setup (18 Aralık 2026 erişimi).

## Sonuç

Paketler ve araçlar kuruldu; analiz ve 29 test geçti. CLI oturumu yok; kullanıcı Google onayı bekleniyor. SDK başlangıcı, native derleme ve hesap ekranları henüz uygulanmadı. Ayrıntı: ../dogrulama/DEV-007.md.

## Yapılandırma devamı — 18 Aralık 2026

CLI girişi kullanıcı tarafından tamamlandı. Kullanıcının kendi terminalinde doğru proje kökünden `flutterfire configure --project=evortak-flutter --platforms=ios --ios-bundle-id=com.evortak.evortakMobile` çalıştırması yönlendirilecek. Firebase ve FlutterFire executable yolları yalnız komutun oturumuna sağlanacak; shell ayarı değiştirilmez. Üretilen Dart/native dosyalar sonra doğru proje/bundle açısından incelenecek. Bu komutun verilmesi çalıştırıldığı anlamına gelmez.

## Kurulum düzeltmesi — 18 Aralık 2026

Kullanıcının configure denemesi yeni proje ve iOS kaydını bulduktan sonra Ruby require xcodeproj LoadError ile durdu. Mevcut Homebrew Ruby ortamında require testiyle eksik paket doğrulandı. xcodeproj gem'ini aynı Ruby'nin kullanıcı alanına kur; sudo veya sistem Ruby değişikliği kullanma. Yüklenebilirliğini doğrula, ardından aynı hedefli komutun kullanıcı tarafından yeniden çalıştırılmasını sağla. Tamamlanmamış yapılandırmayı başarı sayma.
