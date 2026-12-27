# EV-29 — Masraf paylaştırma önizlemesi

22 Aralık 2026 · v1.0 · Koddan önce, asistan. UR-07/K-07-01/02/05 hesaplama alt kapsamı, DR-06. Öğretmen küçük prompt/AC ve MVVM korunur. Swift envanterinde finans uygulaması yok; HTML prototipinin tam kuruş/eşit-özel pay yaklaşımı ürün referansıdır. AK-08 artan kuruş kararı kullanıcıya soruldu ve gösterilen katılımcı sırasına göre dağıtım açıkça onaylandı. Ödeme/borç yetkisi varsayılmaz.

### P-EV-29.1 — Kesin para ve saf paylaşım
TRY kuruşu int olarak sakla; double ile parse/hesaplama yapma. Virgül veya nokta ile en fazla iki ondalık, dış boşluk trim; binlik ayırıcı/işaret/üs/NaN/sonsuz veya üçüncü ondalık reddedilsin, sessiz yuvarlama olmasın. Teknik güvenli tamsayı sınırı 2^53−1 kuruş; işlem sırasında taşmayı kontrol et. Toplam >0, katılımcılar tekil/dolu. Eşitte bölüm+kalan ilk gösterilen katılımcılara birer kuruş; özelde sıfır pay mümkün, negatif/eksik/fazla/ilgisiz pay ret. Çıktı immutable; aynı girdi aynı sonuç ve toplam tam. AC-EV-29.1/2/3.

### P-EV-29.2 — Gerçek üyelerle çalışan önizleme
Evim'den ayrı Masraf paylaşımı sayfası aç. Mevcut ev sırasındaki gerçek üyeler ilk açılışta seçili; seçim daralınca kalanların ekrandaki sırası korunur. Toplam, eşit/özel, katılımcı seçimi, özel pay alanları ve Hesapla. Önizleme her kişinin payı, toplam ve katılımcı sırasına göre kalan kuruş açıklaması verir. Alan değişimi eski sonucu temizler. Yeni katılan kişi açık forma kendiliğinden eklenmez; çıkarılan kişi seçilemez. Üyelik/sıra/ad değişimi sonucu geçersiz kılar. Ev/UID kaybında eski sonuç ve kişiler gizlenir; mevcut navigator UID sınırı korunur. İptal/geri hiçbir kayıt/borç oluşturmaz. UI iş kuralını tekrar hesaplamaz. AC-EV-29.4/5.

### P-EV-29.3 — Hedefli kanıt, dürüst sınır
Saf para/dağılım, VM üyelik/invalidasyon, widget gerçek giriş/özel toplam ret/geri/320-2x ve ilgili Evim giriş testi. Analiz+önbellekli normal imzalı iOS/veri koruma; değişmeyen tüm uygulama/backend suite tekrar yok. Source→test/gerçek manuel sınırını tek DEV sonuçta tut. AC-EV-29.6.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-29.1 | Para girişi tam kuruş, bozuk/belirsiz/taşan girdi ret; sessiz yuvarlama yok |
| AC-EV-29.2 | 100 TL Ali/Saner/Mert sırasında 33,34/33,33/33,33; sıra/kalan/toplam ve küçük kuruşlar doğru |
| AC-EV-29.3 | 900 TL için 500/200/200 geçer; eksik/fazla/negatif/ilgisiz pay ret, sıfır pay geçerli |
| AC-EV-29.4 | Gerçek ev üyeleri ve gösterilen sıra; katılma/ayrılma/scope değişimi eski sonucu taşımaz |
| AC-EV-29.5 | Alan değişimi sonucu temizler, hata formu korur; geri/iptal yazmaz; 320/2x kullanılabilir |
| AC-EV-29.6 | Hedefli otomatik/native/veri ve manuel kabul ayrı; finans/ödev bitmiş sayılmaz |

Bu dilim hesaplama önizlemesidir; gider/borç/ödeme kalıcı kaydı oluşturmaz. Bu sınır sayfada açık görünür. Yeni repository/Firestore koleksiyonu ve rules yayını gerekmiyor. Sonraki dilimde gerçek gider+payların atomik backend, sahiplik/idempotency ve finanslı ayrılma kapıları birlikte tasarlanacak; fatura/aylık tekrar, ödeme bildirimi/onayı, düzeltme/silme AK-04/06/08/09 kalan kararları açık. Önizleme K-07-03/04/06 veya 15 online yapı şartını karşılamaz. [Gerçek görev](kayitlar/DEV-031-masraf-paylastirma.md), [sonuç](../dogrulama/DEV-031.md).

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Masraf paylaştırma önizlemesi.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-29.1, P-EV-29.2, P-EV-29.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-29.1, AC-EV-29.2, AC-EV-29.3, AC-EV-29.4, AC-EV-29.5, AC-EV-29.6. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-031](../dogrulama/DEV-031.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-16 üyeleriyle 100 TL üçe bölündüğünde 33,34 + 33,33 + 33,33 TL göster. Önizleme borç yazmaz.

**Bağlam** · K-07-01 · K-07-02 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-031](kayitlar/DEV-031-masraf-paylastirma.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-29.1 | [expense_split.dart](../../lib/features/expenses/domain/expense_split.dart) |
| P-EV-29.2 | [expense_planner_page.dart](../../lib/features/expenses/presentation/expense_planner_page.dart), [expense_planner_view_model.dart](../../lib/features/expenses/application/expense_planner_view_model.dart) |
| P-EV-29.3 | [expense_planner_test.dart](../../test/expense_planner_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-031](../dogrulama/DEV-031.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Önizlemede borç oluşturma. Paylar kuruş toplamını tutturmazsa dağılımı kabul etme.
