# Alışveriş — yetki

[Modül](base.md) · [Yetkilendirme](../../../teslim-belgeleri/06-yetkilendirme.md)

- Ortak veri ve üyelik · [EV-13](../Tasks/base.md#ev-13) · [EV-17](base.md#ev-17)

<a id="ev-26"></a>

<!-- Önceki kaynak: docs/prompts/26-alisveris-ustlenme.md -->

# EV-26 — Ortak alışverişi üstlenme

22 Aralık 2026 · v1.0 · Koddan önce. UR-06/K-06-03, UR-03/12 ve DR-06. Sonraki plan dilimi; öğretmen PDD/katman kuralları ve kullanıcı hedefli test tercihi korunur.

### P-EV-26.1 — Domain, VM ve eski kayıt
Ortak needed ürüne nullable claimedBy UID ekle; yalnız güncel kişi boş ürünü üstlenir, kendi üstlenmesini bırakır. Başkasının claim'i devralınmaz. Üstlenme alındı değildir; mevcut her güncel üyenin alındı yapması claim'i temizler, yine lazım unclaimed açar. Edit name/quantity claim'i korur; stale form claim/purchase değişimini fark edip reddeder. Personal claim kapalı, kişisel JSON dört eski alanıyla kalır; eski shared wire claimedBy yokken null okunur. AC-EV-26.1/2/3.

### P-EV-26.2 — Backend ve mevcut kart
Mevcut revision/batch/UID scope ve DEV-024 automatic retry kullanılır. Backend optional field/type/purchased shape, create unclaimed, self claim/release, başkasının claim'ini editle silmeme ve purchase/reset geçişlerini doğrulasın; aynı revision yarışı tek kazanan. Kartta current member adıyla Üstlenen, ayrı Ben üstleniyorum/Üstlenmeyi bırak eylemi, başkasında devralma yok. UI SDK/üyelik kuralı üretmez; main UID ve üye adlarını bağlar. Silme yetkisi ve tarihsel CRUD genişletilmez. AC-EV-26.1/2/3/4.

### P-EV-26.3 — Hedefli kanıt ve teslim
Yalnız shopping VM/domain/codec/widget ve kişisel shopping akışını kontrol et; yeni doğrudan demo claim/permission/stale/race/legacy kontrolleri, bütün uygulama/security suite'i otomatik açma. Analiz/normal iOS imza/kişisel JSON korunumu; somut kaynak ve kanıt sonrası yalnız Flutter rules yayını. Yeni manuel Ali/Saner/Mert ve offline kabulü ayrı; bildirilmemiş önceki testler kapanmaz. AC-EV-26.1…5.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-26.1 | Self claim/release ve diğer üyelerde doğru ad; üstlenmek purchase değildir |
| AC-EV-26.2 | Başkası release/devralma/forged UID yapamaz; stale/race tek revision ile korunur |
| AC-EV-26.3 | Eski wire/personal JSON, edit koruma ve purchase/reopen claim temizliği doğru |
| AC-EV-26.4 | Ayrı kart eylemi ve stale form anlaşılır; mevcut görünüm/otomatik pending akışı korunur |
| AC-EV-26.5 | Hedefli kanıt/yayın/native/veri/manuel sınırı ve şart/PDD kaydı doğru |

Yeni paket/online yol/bağımsız ekran yok. Üstlenen evden ayrılmışsa etiket Eski ev üyesi olur; güncel üye mevcut alındı işlemiyle ürünü sonuçlandırabilir, yeni devralma yetkisi eklenmez. Gerçek yapan geçmişi/FCM ayrı kapsamdır.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Ortak alışverişi üstlenme.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-26.1, P-EV-26.2, P-EV-26.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-26.1, AC-EV-26.2, AC-EV-26.3, AC-EV-26.4, AC-EV-26.5. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-028](../../../dogrulama/DEV-028.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-17 sonrası ürünü yalnız kendine al ve kendi üstlenmeni bırak. Eski kayıtta eksik alan boş okunur.

**Bağlam** · K-06-03 · K-06-04 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-028](../../kayitlar/DEV-028-alisveris-ustlenme.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-26.1 | [shopping_rules.dart](../../../../lib/features/shopping/domain/shopping_rules.dart), [shopping_view_model.dart](../../../../lib/features/shopping/application/shopping_view_model.dart) |
| P-EV-26.2 | [shopping_page.dart](../../../../lib/features/shopping/presentation/shopping_page.dart), [firestore.rules 984](../../../../firebase/firestore.rules#L984) |
| P-EV-26.3 | [shopping_participation_test.dart](../../../../test/shopping_participation_test.dart), [check_shopping_participation_rules.py](../../../../tool/check_shopping_participation_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-028](../../../dogrulama/DEV-028.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Başka üyenin üstlenmesini kendi adına kaldırma. Satın alınmış üründe etkin üstlenme bırakma.
