# EV-46 — Fişi görünür ve kolay erişilir yap
DEV-048 v1.0 · Koddan önce. Kullanıcı DEV-047 fiş manuel testlerini geçti bildirdi; bu tur önerilen üç UI akışını yetkilendirdi. UR-07/09, DR-05…08, hocanın küçük PDD/AC yöntemi, mevcut MVVM+Repository ve HTML yardımcı hiyerarşisi esas. Fiş/para/sahiplik/1MiB/500 rezervasyon sözleşmesi EV-45 aynı.16 yapı/15 ekran; yeni iş yapısı/ekran yok.

## P-EV-46.1 — Ayrıntı fiş kartı
Fiş kartını masraf başlık/tutarından hemen sonra getir. Projeye uygun ikon, hafif vurgu ve tek belirgin ana eylem: yoksa creator için Fiş ekle, hazırsa Fişi görüntüle. Büyük ikincil kaldır/yenile eylemlerini başlıktaki küçük erişilebilir seçeneklere al. Dosya yalnız açık kullanıcı eylemiyle indirilir; otomatik thumbnail yok. Hata/bekleyen/kapsam kaybı ve arşiv salt okunur korunur.
- AC-46.1: gerçek fiş kartı ilk özetin altında; aynı creator/üye/arşiv yetkileri. Kaldır seçenek→açık onay/vazgeç; gider/para değişmez.
- AC-46.2: 320px/2x, uzun hata, açık/koyu görünüm, erişilebilir etiket/dokunma; görsel indirmesi yalnız basınca, kapsam kaybında önizleme temizlenir.

## P-EV-46.2 — Kaydet sonrası isteğe bağlı fiş
Yalnız yeni masraf formunda, fiş capability'si olan üretim kaynağında opsiyonel “Kaydettikten sonra fiş ekle”. Varsayılan kapalı; geçici form tercihidir, gider payload'una ek alan değildir. Başarılı server ACK'den sonra bir defa ayrıntıya geç ve fiş seçiciyi aç. Hata/iptal/scope değişiminde açılmaz. Seçici iptali masrafı geri almaz; tekrar masraf yaratmaz. Eski düzenle/boş dönem akışı ve String ID route sonucu korunur.
- AC-46.3: seçili/yok/iptal/hata; ACK öncesi dosya isteği yok; kayıt tek, payload aynı, String sonuç aynı.
- AC-46.4: geç tamamlanan kayıt/picker ve hesap/ev kaybı eski kapsama rota/yükleme başlatmaz; kullanıcı geri dönüp yeniden açınca seçici kendiliğinden tekrarlanmaz.

## P-EV-46.3 — Liste fiş işareti / maliyet
Ayrı domain ReceiptBadgeSource capability; repository tek `expenseReceipts.where(status==ready).limit(500).snapshots()` aboneliğiyle yalnız geçerli gerçek hazır fişlerin gider ID kümesini verir. Koleksiyon bir ev altında; Firestore list yalnız aktif verified member + limit1…500 + ready filtresi. Arşiv koleksiyon listesi açılmaz. Yeni alan/para kaynağı/indeks yok (tek status indeksi).500, mevcut proje toplam rezervasyon tavanıdır; keyfi sınırsız tarama yok. Görseller indirilmez; fişi olmayan her gider için boş belge okuması yok. İlk abonelik hazır fiş belgeleri kadar Firestore okuması getirir (boş sorgunun da minimum maliyeti vardır); “ücretsiz/sıfır maliyet” iddiası yok. Tek abonelik state boyunca sabit, dispose/kapsam kaybında iptal. Hata/bilinmeyen durumda simge yok, “fiş yok” iddiası değil.
- AC-46.5: yalnız ready kayıt için küçük fiş simgesi/etiket; tutar/sıralama/masrafa gitme aynı. Tek abonelik, rebuild'de yeniden sorgu ve otomatik image download yok.
- AC-46.6: doğrudan demo backend üye ready+limit sorgusuna izin verir; outsiders/unverified/limitsiz/over500/filtresiz/pending/archive reddedilir. Tekil get ve mevcut fiş yazı korumaları sürer.

## P-EV-46.4 — Hedefli kanıt ve teslim
- AC-46.7: fiş domain/VM/UI, finans form/ayrıntı/liste ve yeni sorgunun rules testleri + eski80 fiş izin/ret lifecycle regresyonu; analiz, normal imzalı iOS/kaldırmadan güncelleme/veri hash. Ortak para algoritması değişmediği için tüm uygulama/finans göç/OS testi tekrar yok. Canlı rules kaynak farkı yalnız receipt list; onaylı proje/Iowa, kayıt silme yok.
- AC-46.8: gerçek kaynak→test izi, kullanıcı önceki kabulü, yeni kısa tek görsel/akış paketi. Kullanıcı sonucu beklenir; sonraki modül ve onaysız commit/push yok.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Fişi görünür ve kolay erişilir yap.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-46.1, P-EV-46.2, P-EV-46.3, P-EV-46.4. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-46.1, AC-EV-46.2, AC-EV-46.3, AC-EV-46.4, AC-EV-46.5, AC-EV-46.6, AC-EV-46.7, AC-EV-46.8. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-048](../dogrulama/DEV-048.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-45 sonrası yeni gider kaydı onaylanınca seçiciyi bir kez aç. İptal masrafı geri almaz. Liste yalnız hazır ekleri işaretler.

**Bağlam** · K-09-01 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-048](kayitlar/DEV-048-fis-gorunurlugu.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-46.1 | [expense_detail_page.dart](../../lib/features/expenses/presentation/expense_detail_page.dart), [receipt_panel.dart](../../lib/features/receipts/presentation/receipt_panel.dart) |
| P-EV-46.2 | [expense_editor.dart](../../lib/features/expenses/presentation/expense_editor.dart), [expenses_page.dart](../../lib/features/expenses/presentation/expenses_page.dart) |
| P-EV-46.3 | [firestore_finance_repository.dart](../../lib/features/expenses/data/firestore_finance_repository.dart), [firestore.rules 32](../../firebase/firestore.rules#L32) |
| P-EV-46.4 | [receipt_visibility_test.dart](../../test/receipt_visibility_test.dart), [check_receipt_badge_rules.py](../../tool/check_receipt_badge_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-048](../dogrulama/DEV-048.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Liste işareti için belge baytlarını indirme. Yetkisiz veya bekleyen belgeyi hazır işaretleme.
