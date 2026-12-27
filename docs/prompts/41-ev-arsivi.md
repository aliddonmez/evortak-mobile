# EV-41 — Son üyeye salt okunur ev arşivi

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.
DEV-043 v1.0 koddan önce; [tam sözleşme](../modules/ev-arsivi.md). AGENTS/öğretmen/KALAN-PLAN, mevcut borç ve erişim kararları korunur.
1. P-EV-41.1: immutable D12 model/port ve eski veri/kimlik sözleşmesi. AC-41.1 katı sekiz alan/snapshot; AC-41.2 eski kapanmış eve otomatik yeni hak yok.
2. P-EV-41.2: son üye/finance gate ve atomik home+membership+archive, backend iki yönlü bağ. AC-41.3 son kişi/açık finans ret; AC-41.4 eksik/forged paket ret ve repeat/parallel tek sonuç.
3. P-EV-41.3: yalnız okuyucuya kaynak read, tüm closed source yazıları ret, scoped list. AC-41.5 başka/ayrılan hesap/global sorgu ret; AC-41.6 gerçek kaynak/V1-V2/history read ve aynı kimlik; işlem/yeniden açma yok.
4. P-EV-41.4: Account→E15, page-owned VM, açık archive onayı ve scope/error/empty/320-2x. AC-41.7 navigation ve onay/Vazgeç; AC-41.8 UID/late/yenile/okunamayan veri korunur.
5. P-EV-41.5: hedefli gerçek adapter/domain/widget/rules ve etkilenen regresyon, native/data/belge/iz. AC-41.9 gerçek kanıtla 15/15 (final kabul değil); AC-41.10 tek güvenli manuel paket/kullanıcı sonucunu bekle/push hatırlat.

v1.1 kapanış kapısı (ilgili kuraldan önce): Son üyeli yeni kapanışta arşiv belgesi zorunludur; eski client'ın yalnız deletedAt+üyelik silme paketi reddedilir. Böylece üç parça iki yönlü atomiktir. Çok kişili tarihsel kapatma arşiv hakkı üretmez ve eski closed kaynaklara geriye dönük hak açılmaz. Eski testlerde yalnız son-üye kapanışı beklentisi yeni açık sözleşmeyle uyarlanır; koşulsuz payload zenginleştirme yok.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Son üyeye salt okunur ev arşivi.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-41.1, P-EV-41.2, P-EV-41.3, P-EV-41.4, P-EV-41.5. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-41.1, AC-EV-41.2, AC-EV-41.3, AC-EV-41.4, AC-EV-41.5, AC-EV-41.6, AC-EV-41.7, AC-EV-41.8, AC-EV-41.9, AC-EV-41.10. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-043](../dogrulama/DEV-043.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-16 ve EV-39 sonrası yalnız uygun son üyeye okuma hakkı ver. Eski kapanışlar yeni hak üretmez.

**Bağlam** · K-09-02 · K-11-04 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-043](kayitlar/DEV-043-ev-arsivi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-41.1 | [home_archive.dart](../../lib/features/archives/domain/home_archive.dart) |
| P-EV-41.2 | [firestore_home_archive_repository.dart](../../lib/features/archives/data/firestore_home_archive_repository.dart), [firestore.rules 68](../../firebase/firestore.rules#L68) |
| P-EV-41.3 | [firestore.rules 7](../../firebase/firestore.rules#L7) |
| P-EV-41.4 | [home_archive_page.dart](../../lib/features/archives/presentation/home_archive_page.dart), [home_archive_view_model.dart](../../lib/features/archives/application/home_archive_view_model.dart) |
| P-EV-41.5 | [home_archive_test.dart](../../test/home_archive_test.dart), [check_archive_rules.py](../../tool/check_archive_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-043](../dogrulama/DEV-043.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Açık finans varken arşivleme. Önceden kapanmış eve sonradan otomatik okuma hakkı tanıma.
