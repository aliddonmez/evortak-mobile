# EV-44 — Finans filtreleri ve ayrıntı okunaklılığı
DEV-046 v1.0 · Koddan önce. Kullanıcı ödeme geçmişindeki Herkes/Tüm durumlar açılır menülerini eski, görev/masraf ayrıntılarını okunaksız buldu. Hocanın PDD yöntemi, UR-04/05/07/08 ve DR-05/06/07/08, mevcut MVVM/Repository/para/ücretsiz ortam kararları esas; HTML yardımcı görsel referans. 15/15 aynı.
- P-EV-44.1: Kişi/Durum için projeye uygun seçim alanı ve alttan açılan işaretli seçenek listesi; aynı filtre değerleri/sorguları. AC-44.1: Herkes/borçlu/alacaklı/isteyen/karşı taraf ve bütün durumlar doğru eski parametreyi iletir; Vazgeç yazmaz/sorgulamaz. AC-44.2: yükleme/devre dışı/kapsam kaybı korunur; açık seçimde eski hesap/ev için sorgu yapılmaz;320/2x uzun etiketler kesilmez.
- P-EV-44.2: Görev ayrıntısı/geçmişinde başlık-durum, sorumluluk, takvim/tekrar, işlemler ve gerçek geçmişi okunaklı kartlara ayır. AC-44.3: doğru sorumlu/üstlenen/yapan/tekrar/sıra, eski gerçek metadata ve kayıp/silinmiş görev geçmişi aynıdır. AC-44.4: tamamla/geri al/üstlen/düzenle/sil, açık onay ve busy/scope/error engelleri korunur; ana eylem belirgindir.
- P-EV-44.3: Masraf ayrıntısında tutar/durum, kişi/vade, paylar/kalan-bekleyen, ödeme/düzeltme ve işlem geçmişi ayrı hiyerarşide; ilgili masraf/görev bağlantısı belirgin. AC-44.5: aynı kuruşlar ve snapshot adları; taslak/iptal/kuruma ödeme ile üye ödemesi ayrımı korunur. AC-44.6: taraf yetkisi, onay/ret/geri çekme/düzeltme, açık onay ve hata/kalıcılık davranışı değişmez.
- P-EV-44.4: İlgili filtre, görev geçmişi/ayrıntısı ve finans UI/domain regresyonu; açık/koyu320/2x görsel/test ve imzalı veri koruyan iOS güncellemesi. AC-44.7: ölçülmüş hedefli test/analiz/native veri koruma kanıtı; değişmeyen backend gereksiz tekrar yok. AC-44.8: belge/kaynak-test izi ve tek kısa kullanıcı kontrolü; iş şeması/OS/ücretli servis/sayım değişmez; onaysız push/sonraki faz yok.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Finans filtreleri ve ayrıntı okunaklılığı.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-44.1, P-EV-44.2, P-EV-44.3, P-EV-44.4. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-44.1, AC-EV-44.2, AC-EV-44.3, AC-EV-44.4, AC-EV-44.5, AC-EV-44.6, AC-EV-44.7, AC-EV-44.8. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-046](../dogrulama/DEV-046.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-40 ve EV-42 sonrası seçimleri alttan aç. Filtreler görev geçmişini ve gider ayrıntısındaki tam geçmişi kesmez.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-046](kayitlar/DEV-046-filtre-ayrinti-ui.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-44.1 | [sheet_choice_field.dart](../../lib/core/presentation/sheet_choice_field.dart), [finance_lifecycle_panel.dart](../../lib/features/expenses/presentation/finance_lifecycle_panel.dart) |
| P-EV-44.2 | [task_detail_page.dart](../../lib/features/tasks/presentation/task_detail_page.dart) |
| P-EV-44.3 | [expense_detail_page.dart](../../lib/features/expenses/presentation/expense_detail_page.dart) |
| P-EV-44.4 | [detail_ui_test.dart](../../test/detail_ui_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-046](../dogrulama/DEV-046.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Kişi filtresini değiştirmek durum filtresini sıfırlamasın. Ayrıntı ekranına girerken ödeme onaylama.
