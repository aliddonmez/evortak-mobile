# EV-22 — Otomatik bekleyen kuyruk toparlanması

22 Aralık 2026 · v1.0 · Koddan önce sözleşme. UR-12/K-12-01/02 ve DR-06; kullanıcı ortak tekrar 1–7 geçti/8 bekliyor bildirdi, ağı açınca manuel retry ihtiyacının kaldırılmasını istedi. Mevcut EV-20 coordinator yalnız native online olayı geldiği anda tek kez pending modelleri deniyor; sinyal kaçırma/geç pending/ilk deneme sonucu henüz internet hazır olmaması için takip yok. Fiziksel ağın kesin arıza nedeni olduğu iddia edilmez.

### P-EV-22.1 — Yaşam döngüsü ve sınırlı otomatik takip
Coordinator güncel shared workspace kaynaklarını ve modellerin pending/recovering durumlarını dinlesin. Yalnız uygulama aktif ve desteklenen mevcut kuyruk varsa 5→10→15 s sınırlı aralıklarla aynı repository reconnect denensin. Native online sinyali ve uygulamaya dönme hemen denemeyi hızlandırsın; tek sinyal kaçsa da takip çalışsın. Ağ ipucu gerçek erişim kanıtı olmadığından fallback'i kalıcı kapatmasın. ACK/ret/pending bitişi, UID/ev değişimi, background ve dispose timer/listener'ları güvenle durdursun. Aynı anda tek attempt; yazı tekrar üretilmez. AC-EV-22.1/2/3.

### P-EV-22.2 — UI ve bağlama
Main composition workspace kaynaklarını coordinator'a versin, Flutter lifecycle resumed/inactive durumunu aktarsın. VM automatic recovery durumunu ön plan yükleme çizgisinden ayırsın; otomatik retry nonblocking, 15 s deneme sınırı ve belirsiz sonuç/late ACK korunur. Manuel düğme alternatif olarak kalır; internet hazırsa kullanıcı basmak zorunda değildir. Repo/SDK/rules/şema/actor politikası değişmez. AC-EV-22.3/4.

### P-EV-22.3 — Kanıt ve kayıt
Kaçan ağ sinyali/geç pending, başarısız ilk retry sonrası otomatik yeniden deneme, ACK sonrası durma, background/resume, güncel scope/dispose, duplicate save engeli ve otomatik foreground spinner yokluğu anlamlı kontrollü saat/widget testlerinde doğrulansın. Analiz/regresyon/normal iOS build/güncelleme/Keychain ve kişisel JSON korunumu. Yeni radio kapat/aç kabulü ayrıca bekler; eski 1–7 sonucu ve 8 bekleyeni doğru kaydedilir. Kurallar aynıysa yayın yok. AC-EV-22.1…5.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-22.1 | Native online olayı kaçsa veya pending daha sonra oluşsa otomatik reconnect; ikinci save yok |
| AC-EV-22.2 | İlk sonuç belirsizse sınırlı aralıkla takip; ACK/ret/idle sonrası gereksiz istek/timer yok |
| AC-EV-22.3 | Background/scope/dispose güvenli; resumed/güncel online hızlı deneme; tek eşzamanlı toparlama |
| AC-EV-22.4 | Otomatik deneme sonsuz ön plan spinner üretmez; pending açıklaması/manuel alternatif korunur |
| AC-EV-22.5 | Test/native/kişisel koruma kanıtı ayrı, yeni manuel radio kabulü bekler; PDD ve ders şartları güncel |

Çıktılar: app coordinator/main, core RecordVM, hedefli test ve ilgili PDD/sonuç. Yeni SDK/ağ paketi, billing, production rules değişikliği veya yeni ekran/veri yolu yok. Background iş/kapalı uygulamada sürekli Dart çalışma garantisi verilmez; SDK kalıcılığı ve resumed retry kullanılır.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Otomatik bekleyen kuyruk toparlanması.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-22.1, P-EV-22.2, P-EV-22.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-22.1, AC-EV-22.2, AC-EV-22.3, AC-EV-22.4, AC-EV-22.5. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-024](../dogrulama/DEV-024.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-20 üzerine bağlantı dönüşünde bekleyen işlemi izle. Oturum kapandığında zamanlayıcı durur.

**Bağlam** · K-12-02 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-024](kayitlar/DEV-024-otomatik-yeniden-baglanti.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-22.1 | [network_recovery_coordinator.dart](../../lib/app/network_recovery_coordinator.dart), [record_view_model.dart](../../lib/core/application/record_view_model.dart) |
| P-EV-22.2 | [record_page.dart](../../lib/core/presentation/record_page.dart), [evortak_app.dart](../../lib/app/evortak_app.dart) |
| P-EV-22.3 | [automatic_recovery_test.dart](../../test/automatic_recovery_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-024](../dogrulama/DEV-024.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Bekleyen yazıyı yeniden göndererek çoğaltma. Hesap değişince eski kuyruğu yeni hesap adına onaylama.
