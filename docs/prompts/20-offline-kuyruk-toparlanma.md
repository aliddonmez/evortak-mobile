# EV-20 — Offline kuyruğun toparlanması

22 Aralık 2026 · v1.0 · Koddan önce hata düzeltme sözleşmesi. UR-12/K-12-01/02 ve DR-06; kullanıcı DEV-021 manuel 9'da offline claim sonrası ağı açıp 10–15 s beklediğinde çizginin dönmeye devam ettiğini, pull-to-refresh'in sonuç vermediğini ve B'de claim görünmediğini bildirdi. Diğer yeni testler geçti varsayılmaz.

## Sıralı küçük promptlar

### P-EV-20.1 — Bekleyen yazı ve yenileme durumu
RecordVM'de aktif kısa işlem/uzun server onayı/bağlantı toparlama ayrımını yap. Pending metadata gelince veya en çok 15 s bekleyince sonsuz ilerleme çizgisi yerine açık bekliyor durumu sun. İkinci yazma kapalı kalsın; timeout başarı/iptal/ret değildir. Pending yazı sırasında load/pull refresh no-op olmasın; recoverable repository'nin aynı mevcut kuyruğunu toparlasın. Retry single-flight ve 15 s UI sınırı; geç başarı/ret, dispose/UID değişimi güvenli. AC-EV-20.1/2/3.

### P-EV-20.2 — SDK bağlantısı ve ağ geri gelişi
Recoverable port ekle; Firestore adaptörü kuyruk paketini tekrar üretmeden mevcut SDK akışını disable/enable ile tekil yeniden bağlasın, mevcut in-flight veya bu kullanıcının SDK pending yazı onayını beklesin ve server okumayla doğrulasın. disable sonrası finally enable; diğer modeller aynı DB reconnect'ini birleştirsin. iOS NWPathMonitor/EventChannel salt bağlantı durumu bildirir, ağın gerçekten backend'e eriştiğini kanıtlamaz. false→true'da yalnız güncel modellerin bekleyen yazılarını dürt; başka UID/ev kaynağına taşıma yok. Yeni paket/billing/production yazı testi yok. AC-EV-20.2/4/5.

### P-EV-20.3 — Görünür toparlama
Ortak RecordPage ve task/shopping editörde pending açıklaması ve Bağlantıyı yeniden dene erişilebilir olsun. Pull refresh aynı toparlama yoluna gider. Sunucu onayı gelene kadar başarı denmez; bu hesapta kalıp sonucu kontrol etmesi açıklanır. Pending/okunamayan durumda kişisel alana dönüş ve hata korunur. Mevcut tasarım ve aktör yetkileri değişmez. AC-EV-20.1/3/5.

### P-EV-20.4 — Gerçek kanıt
Önce no-op load/pending hang regresyonunu fake recoverable ile yeniden üret. Pending refresh/retry/busy/timeout/late ack/ret/dispose ve ağ geri geldi olayı testleri; eski bütün regresyon. Mümkünse ayrı demo bundle+named Firebase app ile native SDK kuyruğunu loopback Firestore emülatöründe disable/enable ederek test et: bu gerçek Wi-Fi kabulü değildir. Normal imzalı üretim app build/update/Keychain ve kişisel JSON hash korunumu. Rules değişmezse tekrar deploy yok. Kullanıcı manuel 9 hata→tekrar bekliyor; sonucu otomatik geçti sayma. AC-EV-20.1…6.

## Kabul

| Kimlik | Ölçülebilir sonuç |
|---|---|
| AC-EV-20.1 | Pending durumunda sonsuz çizgi yok; açık onay bekleniyor, ikinci yazı kapalı |
| AC-EV-20.2 | Bekleyen load/pull/retry mevcut kuyruğu toparlar; ikinci save/claim paketi oluşturmaz |
| AC-EV-20.3 | Retry 15 s içinde sonuç veya belirsiz onay mesajı; timeout kuyruğu iptal etmez, geç ack/ret doğru yansır |
| AC-EV-20.4 | Ağ geri geldiğinde yalnız güncel pending model retry; SDK reset single-flight ve finally enable; UID/dispose eski sonucu göstermez |
| AC-EV-20.5 | Task/shopping sayfa ve editor recovery erişilebilir; kişisel kayıt/Auth/rules korunur |
| AC-EV-20.6 | Anlamlı fake/native ve kişisel koruma kanıtı ayrı; kullanıcı Wi-Fi yeniden kabulü bekliyor |

## Çıktılar
core record port/VM/page; household data FirestoreConnectionRecovery ve record adaptörü; app network coordinator, core native connectivity adaptörü, iOS AppDelegate channel ve main bağlama; task/shopping status/editor bağlantıları; testler, yalnız demo native SDK aracı ve ilgili PDD/sonuç belgeleri. Güvenlik kuralları/ürün actor politikası değişmez. Bağlantı var sinyali server ack değildir; kör retry/yeni paket/queue purge yok.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Offline kuyruğun toparlanması.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-20.1, AC-EV-20.2, AC-EV-20.3, AC-EV-20.4, AC-EV-20.5, AC-EV-20.6. Yazım varyantları kaynak/test izinde eşleştirilir.

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-17 ve EV-18 yazılarında yerel kuyruk, sunucu onayı ve ret ayrıdır. Yenileme aynı yazıyı tekrar göndermez.

**Bağlam** · K-12-01 · K-12-02 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-022](kayitlar/DEV-022-offline-kuyruk-toparlanma.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-20.1 | [record_view_model.dart](../../lib/core/application/record_view_model.dart) |
| P-EV-20.2 | [firestore_connection_recovery.dart](../../lib/features/household/data/firestore_connection_recovery.dart), [native_network_status.dart](../../lib/core/data/native_network_status.dart) |
| P-EV-20.3 | [record_page.dart](../../lib/core/presentation/record_page.dart) |
| P-EV-20.4 | [offline_recovery_test.dart](../../test/offline_recovery_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-022](../dogrulama/DEV-022.md)
