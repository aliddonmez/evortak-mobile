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
