# Evim

- E06 Evim · [EV-15](../Modules/Household/base.md#ev-15) · [EV-16](../Modules/Household/base.md#ev-16) · [EV-33](../Modules/Expenses/base.md#ev-33) · [EV-43](EvimScreen.md#ev-43)
- E14 Yönetici devri · [EV-38](../Modules/Household/authz.md#ev-38)
- E15 Ev arşivleri · [EV-41](../Modules/Household/authz.md#ev-41)

<a id="ev-43"></a>

<!-- Önceki kaynak: docs/prompts/43-evim-hesabim-duzeni.md -->

# EV-43 — Evim ve Hesabım bilgi düzeni
DEV-045 v1.0 · Koddan önce. Kullanıcı DEV-044 sonrasında HTML’deki ayrılmış ayar yapısını özellikle Evim/Hesabım için istedi. Öğretmen/PDD → UR-01/02/03/10/11 ve DR-05/06/07/08; mevcut iş kuralları,15/15 sayımı korunur.
- P-EV-43.1: Evim ana görünümünde ev özeti/üyeler ve kısa gezinme satırları; davetler ve ayarlar ayrı açılır. AC-43.1: ad formu/davet ayrıntısı/kapatma ana görünümde yok, kendi alanından erişilir. AC-43.2: owner-only davet/yönetim ve üyelerin kendi ad/ayrılma yetkileri aynıdır; açık onay ve hata görünürlüğü korunur.
- P-EV-43.2: Hesabım profil → kişisel tercihler → ev/geçmiş → cihaz bilgisi → çıkış sırasıyla düzenlenir. AC-43.3: bildirimler profil satırlarının arasından ayrılır, arşiv/isim düzenle/çıkış işlevleri kaybolmaz; çıkış en alttadır. AC-43.4: açık ayar/davet sayfasında ev/rol/hesap değişirse eski veri/eylemler kapanır; karakter girilince form butonu güncellenir, geri dönmek yazmaz.
- P-EV-43.3: Yalnız etkilenen hesap/ev/davet/arşiv ve gezinme UI testleri;320/2x ve normal imzalı veri koruyan iOS güncellemesi. AC-43.5: ad kaydet, davet kopyala/paylaş/iptal/geçmiş kaldır, çıkarma/ayrılma/arşiv iptal kontrolleri taşınan konumda geçer. AC-43.6: gerçek sonuç/kaynak-test izi/tek kısa görsel kabul; yeni iş kaydı/ekran sayımı şişirilmez, backend/para/OS/ücretli servis/push yok.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Evim ve Hesabım bilgi düzeni.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-43.1, P-EV-43.2, P-EV-43.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-43.1, AC-EV-43.2, AC-EV-43.3, AC-EV-43.4, AC-EV-43.5, AC-EV-43.6. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-045](../../dogrulama/DEV-045.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-42 üzerinde davetleri ve yönetim işlemlerini Evim alt sayfalarına ayır. Üye yönetici eylemlerini görmez.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](../Rules/general_rules.md) · [Uygulama sırası](../README.md)

**Özgün girdi** · [DEV-045](../kayitlar/DEV-045-evim-hesabim-duzeni.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-43.1 | [household_page.dart](../../../lib/features/household/presentation/household_page.dart), [household_section_page.dart](../../../lib/features/household/presentation/household_section_page.dart) |
| P-EV-43.2 | [account_page.dart](../../../lib/features/account/presentation/account_page.dart) |
| P-EV-43.3 | [home_sections_ui_test.dart](../../../test/home_sections_ui_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-045](../../dogrulama/DEV-045.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Ev ayarlarına girip geri dönmek ad kaydı yazmasın. Yönetici olmayan kullanıcı davet yönetimine geçemesin.
