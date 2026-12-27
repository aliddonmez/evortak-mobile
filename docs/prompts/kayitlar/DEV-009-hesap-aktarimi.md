# DEV-009 — Hesabım ve Firebase Auth aktarımı

18 Aralık 2026. Hazırlayan: asistan. Referans: AGENTS.md, hesap modülü v0.1, UR-01, ekran sözleşmesi v0.2, mimari v0.3, DEV-008.

## Kullanılan teknik görev

Swift hesap akışını modules/hesap.md sözleşmesine göre Flutter'a taşı. Sade MVVM + repository: Firebase nesnelerini widget/ViewModel'e yayma. Domain hesap oturum modeli, AuthRepository arayüzü, Firebase adaptörü, Türkçe hata eşleme ve AccountViewModel oluştur. Gerçek kayıt/giriş/doğrulama/şifre sıfırlama/çıkış çağrılarını yalnız yeni Firebase projesinde kullan. Son 5 e-posta geçmişini parola/token saklamadan koru.

Hesap ve guest listeleri için kaynak seçimini ayrı controller/factory ile yönet. Hesap geçişinde eski navigator/editörleri kapat; async okuma/yazılar ve hesap değişimini test et. Misafir dosyalarını değiştirme/göç etme. Başlangıç fallback'inde auth'u kullanılamaz tut; ilk oturum gelmeden hesap verisi gösterme. UI Swift'in büyük Hesabım başlığını, segmentini, gruplarını, göster/gizle ve çıkış onayını kullanır. Üçüncü sekmeyi ekle; bulut/ev özellikleri henüz yoksa doğru bilgi sun.

Yeni meaningful validasyon/oturum/kısmi başarı/izolasyon/widget/dosya testlerini ve eski regresyonları çalıştır. Normal imzalı iOS sürümünü derle; simulator application-identifier kontrolü olmadan Auth sürümünü kurma. Mevcut JSON'ları hash ile koru. Canlı hesap veya e-posta üretme; kullanıcı manuel test edecektir. Sahte testleri gerçek backend sonucu diye yazma. Swift, canlı eski backend, başka dersler ve GitHub değişmeyecek.

## Sonuç

Uygulandı. Modül, gerçek SDK adaptörü, kaynak izolasyonu ve üçüncü sekme eklendi. Analiz temiz, 52 test ve normal imzalı iOS derlemesi başarılı; iPhone 17e kayıtları korunarak güncellendi. Gerçek kullanıcıyla kayıt/e-posta/oturum kabulü bekliyor. Ayrıntılar: ../dogrulama/DEV-009.md.
