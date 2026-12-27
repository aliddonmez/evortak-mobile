# EvOrtak — Normal teslim içeriği

> Güncel teslim eki · Bu belgedeki yönlendirme ve açıklamalar sonradan düzenlendi. Özgün geliştirme girdileri [DEV dizininde](../prompts/kayitlar/README.md) korunur.

Bu belge proje tesliminde sunulacak kaynakları ve belgeleri tanımlar. Başka bir yapay zekâda deneme çalıştırılması normal teslimin zorunlu adımı değildir.

## Teslimde sunulacaklar

| İçerik | Projedeki konumu | Amaç |
|---|---|---|
| Flutter/Dart uygulama kaynağı | `lib/` | Çalışan ürün ve mimari |
| Bağımlılık ve proje ayarları | `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `.metadata` | Tekrarlanabilir kurulum |
| iOS proje dosyaları | `ios/` | Hedef mobil platform; özel yerel ayarlar hariç |
| Android iskeleti | `android/` | Platform proje iskeleti; test edilmemiş desteği tamamlandı sayma |
| Backend kuralları ve indeksler | `firebase/`, `firebase.rules.json` | Veri bütünlüğü, yetki ve sorgular |
| Testler ve doğrulama araçları | `test/`, `tool/` | İş kuralı, UI ve backend doğrulaması |
| Normal PDD belgeleri | `docs/teslim-belgeleri/01…12`, `README.md`, `referanslar/ders-duyurusu.txt`; tek prompt yolu `docs/prompts/` | Analizden teslim kabulüne kadar sözleşme |
| EV sözleşmeleri ve gerçek DEV girdileri | `docs/prompts/00…49`, `docs/prompts/BAGLAM.md` ve `docs/prompts/kayitlar/DEV-*.md` | Özgün EV kimlikleri, kullanılan girdiler ve 08 kaynak/test izi |
| Referans verilen modül/karar sözleşmeleri | `docs/modules/` | Gerçek DEV/EV girdilerinin ayrıntılı süreç eki |
| Gerçek test ve kabul kanıtları | İlgili `docs/dogrulama/` kayıtları ve bağlı sonuç dosyaları | Gerçek sonuç/ortam ve bekleyen kabuller |

Normal belgelerin giriş noktası bu klasörün README dosyasıdır. Gerçek test kaydı seçilirken çalıştırılan sürüm, komut, ortam ve sonuç belirtilir; eski aşama sayıları güncel sonuç gibi kopyalanmaz. Bekleyen kontrol tamamlandı gösterilmez. Rapor/sunum veya haricî bildirim gibi ayrıca istenmiş teslimler bu belge düzenlemesiyle hazırlanmış sayılmaz.

## Normal teslim kapsamının dışında

Deneme amaçlı birleşik prompt dosyaları/ZIP'ler, proje dışına alınmış `yeniden-uretim-v1/` yardımcı çalışması ve özel arşivler normal teslim belgeleri değildir. `docs/onceki-belgeler/` içindeki eski analiz/plan/rehberler ana teslim şartnamesi değildir; yalnız geçmiş kayıtta referans verildiğinde tarihsel bağlam olarak kullanılır. Öğretmenin örnek proje ZIP'i yöntem referansıdır. Bunlar silinmez; normal teslim seçimine dahil edilmez. Teslim seçimi yukarıdaki içerik listesine göre yapılır; tüm çalışma klasörü olduğu gibi gönderilmez.

`.git/`, build/cache/SDK/IDE çıktıları, cihaz/kişisel veriler, parola/token/servis hesabı, `.env`, yerel Firebase bağlantı seçenekleri ve Apple signing bilgileri paylaşılmaz. Yetkili geliştiriciye gerekli yerel ortam 09 belgesindeki kurulumla hazırlanır. Bir klasörü arşivlemek gitignore kurallarını kendiliğinden uygulamaz.

## Son kontrol

Kaynak ve test bağlantıları çalışmalı; P/AC kimlikleri tutarlı olmalı; 16 veri yapısı ve 15 ekran gerçek uygulama karşılığıyla değerlendirilmelidir. Paketleme, GitHub gönderimi ve öğretmenin nihai kabulü ayrı işlemlerdir; bu belge bunları yapılmış saymaz.

Gerçek DEV/EV prompt kayıtları ve test sonuçları yardımcı deneme klasörleriyle karıştırılmaz; PDD süreç kanıtı olarak korunup teslimde izlenebilir olmalıdır. Güncel kapsam ile eski aşama kapsamını ayıran değerlendirme [12-pdd-denetimi.md](12-pdd-denetimi.md) içindedir.

## Belge yerleşimi
Güncel ana belgeler `docs/teslim-belgeleri/`; gerçek süreç kayıtları `docs/prompts/`, `docs/dogrulama/` ve referans verilen `docs/modules/` altındadır. `docs/onceki-belgeler/README.md` eski dosyaların listesini ve yeni karşılıklarını gösterir. Bunlar güncel gereksinim yerine okunmaz. EV dosyalarının sonundaki güncel okuma ekleri sonradan hazırlanmıştır. Tarihsel metinlerdeki arşiv bağlantıları eski sürüm bağlamıdır.

Tek aktif prompt bankası `docs/prompts/` altındadır. Teslim belgeleri içinde ikinci prompt dizini yoktur. Önceki P-FL setinin özgün kopyası arşivde; gerekli ürün ayrıntıları ana bankanın BAGLAM belgesinde tutulur.
