# EV-40 — Finans ve bildirim sadeliği
DEV-042 v1.0, koddan önce. Kullanıcı finans manuel testlerini geçti bildirdi; iki cihaz/gerçek OS bekler. Öğretmen PDD/AGENTS, mevcut finans sözleşmesi ve Swift görsel düzeni korunur.
- P-EV-40.1: Masraf özetini okunaklı borç/alacak hiyerarşisi, kompakt gider satırları ve ikincil yenile eylemiyle düzenle. AC-40.1: aynı tutarlar/kayıt linkleri; boş/hata korunur.
- P-EV-40.2: Kalabalık çift chip grubunu başlıklı iki sade seçim alanına dönüştür; tüm filtre değerleri/gerçek query korunur. Şablon/geçmiş kartlarında daha sakin görünüm. AC-40.2: Kayıtlar başlığı, Kişi/Durum ayrı etiket, birbirinden farklı varsayılan metin; seçim doğru parametreyi iletir. AC-40.3: 320/2x ve uzun ad taşmaz, eylemler erişilir.
- P-EV-40.3: Bildirim listesi/sayfalama önce, hesap tercihleri ve cihaz ayarı sonra. AC-40.4: gerçek bildirim ayarlardan üstte, okundu/gizle/kaynağa git ve tercih kaydı korunur.
- P-EV-40.4: İlgili UI/nav testleri, analiz ve imzalı veri koruyan native güncelleme; belge/iz ve kullanıcı görsel kontrolü. AC-40.5: gerçek sonuç; backend/para/OS şeması aynı, 14/14, yeni modül/push yok.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Finans ve bildirim sadeliği.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-40.1, P-EV-40.2, P-EV-40.3, P-EV-40.4. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-40.1, AC-EV-40.2, AC-EV-40.3, AC-EV-40.4, AC-EV-40.5. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-042](../dogrulama/DEV-042.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-39 ve EV-36 üzerine kişi ve durum filtrelerini bağla. Filtre değiştirmek bakiye veya tercih yazmaz.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-042](kayitlar/DEV-042-finans-bildirim-ui.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-40.1 | [expenses_page.dart](../../lib/features/expenses/presentation/expenses_page.dart), [finance_panel.dart](../../lib/features/expenses/presentation/finance_panel.dart) |
| P-EV-40.2 | [finance_lifecycle_panel.dart](../../lib/features/expenses/presentation/finance_lifecycle_panel.dart) |
| P-EV-40.3 | [notification_page.dart](../../lib/features/notifications/presentation/notification_page.dart) |
| P-EV-40.4 | [finance_ui_test.dart](../../test/finance_ui_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-042](../dogrulama/DEV-042.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Filtre değişikliği ödeme tutarını değiştirmesin. Boş filtre sonucunu bağlantı hatasıyla karıştırma.
