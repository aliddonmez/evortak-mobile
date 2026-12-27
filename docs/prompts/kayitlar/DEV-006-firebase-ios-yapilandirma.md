# DEV-006 — Ayrı Firebase iOS yapılandırması

Tarih: 18 Aralık 2026. Hazırlayan: asistan. Kapsam: UR-01 / DR-04 altyapı hazırlığı. Hesap kodlaması veya tamamlanmış online backend değildir.

## Kullanılan teknik görev

Kullanıcının yeni Flutter Firebase projesinden indirdiği Apple yapılandırmasını proje/bundle kimliği üzerinden doğrula. Eski Swift dosyasını kullanma. Doğru dosyayı Flutter ios/Runner klasörüne kopyala; Xcode Runner Resources hedefine ekle. Mevcut dosya varsa farklı içeriği ezme. Yapılandırma Git dışında kalsın; anahtarları veya kişisel yolları belgeye koyma. Swift kaynakları/canlı ortam değişmeyecek. Plist ve Xcode proje sözdizimini, dosyanın ignore edildiğini ve simülatör derlemesinde kaynak olarak paketlendiğini kontrol et. Firebase SDK kurulumuna henüz geçme; kullanıcı konsol sihirbazını adım adım kendi yürütüyor.

## Sonuç

Yapılandırma hazırlığı uygulandı: doğru yeni plist Runner Resources içine eklendi, ignore ve sözdizimi kontrolleri geçti. iOS simülatör derlemesi ve çıktı içindeki proje/bundle kontrolü başarılı. Firebase SDK/auth bağlantısı henüz yok. Ayrıntı: ../dogrulama/DEV-006.md.
