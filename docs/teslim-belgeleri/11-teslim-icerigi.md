# EvOrtak — Normal teslim içeriği

Bu belge proje tesliminde sunulacak kaynakları ve belgeleri tanımlar. Başka bir yapay zekâda deneme çalıştırılması normal teslimin zorunlu adımı değildir.

## Teslimde sunulacaklar

| İçerik | Projedeki konumu | Amaç |
|---|---|---|
| Flutter/Dart uygulama kaynağı | `lib/` | Çalışan ürün ve mimari |
| Bağımlılık ve proje ayarları | `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `.metadata` | Tekrarlanabilir kurulum |
| iOS proje dosyaları | `ios/` | Hedef mobil platform; özel yerel ayarlar hariç |
| Android iskeleti | `android/` | Platform proje iskeleti; test edilmemiş desteği tamamlandı sayma |
| Backend kuralları ve indeksler | `firebase/`, `firebase.json` | Veri bütünlüğü, yetki ve sorgular |
| Testler ve doğrulama araçları | `test/`, `tool/` | İş kuralı, UI ve backend doğrulaması |
| Normal PDD belgeleri | `docs/teslim-belgeleri/01…12`, `README.md`, `prompts/`, `referanslar/ders-duyurusu.txt` | Analizden teslim kabulüne kadar sözleşme |
| Gerçek geliştirme girdileri | `docs/prompts/DEV-*.md` ve `docs/prompts/kumeler/` | Tarihsel prompt sürümleri; 08 ile FL sözleşmesine bağlantı |
| Gerçek test ve kabul kanıtları | İlgili `docs/dogrulama/` kayıtları ve bağlı sonuç dosyaları | Gerçek sonuç/ortam ve bekleyen kabuller |

Normal belgelerin giriş noktası bu klasörün README dosyasıdır. Gerçek test kaydı seçilirken çalıştırılan sürüm, komut, ortam ve sonuç belirtilir; eski aşama sayıları güncel sonuç gibi kopyalanmaz. Bekleyen kontrol tamamlandı gösterilmez. Rapor/sunum veya haricî bildirim gibi ayrıca istenmiş teslimler bu belge düzenlemesiyle hazırlanmış sayılmaz.

## Normal teslim kapsamının dışında

Deneme amaçlı birleşik prompt dosyaları/ZIP'ler, `docs/yeniden-uretim-v1/` yardımcı çalışması, kullanılmayan analiz kopyaları ve özel arşivler normal teslim belgeleri değildir. Öğretmenin örnek proje ZIP'i yöntem referansıdır. Bunlar silinmez; normal teslim seçimine dahil edilmez. Teslim seçimi yukarıdaki içerik listesine göre yapılır; tüm çalışma klasörü olduğu gibi gönderilmez.

`.git/`, build/cache/SDK/IDE çıktıları, cihaz/kişisel veriler, parola/token/servis hesabı, `.env`, yerel Firebase bağlantı seçenekleri ve Apple signing bilgileri paylaşılmaz. Yetkili geliştiriciye gerekli yerel ortam 09 belgesindeki kurulumla hazırlanır. Bir klasörü arşivlemek gitignore kurallarını kendiliğinden uygulamaz.

## Son kontrol

Kaynak ve test bağlantıları çalışmalı; P/AC kimlikleri tutarlı olmalı; 16 veri yapısı ve 15 ekran gerçek uygulama karşılığıyla değerlendirilmelidir. Paketleme, GitHub gönderimi ve öğretmenin nihai kabulü ayrı işlemlerdir; bu belge bunları yapılmış saymaz.

Gerçek DEV/EV prompt kayıtları ve test sonuçları yardımcı deneme klasörleriyle karıştırılmaz; PDD süreç kanıtı olarak korunup teslimde izlenebilir olmalıdır. Güncel kapsam ile eski aşama kapsamını ayıran değerlendirme [12-pdd-denetimi.md](12-pdd-denetimi.md) içindedir.
