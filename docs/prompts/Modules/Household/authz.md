# Ev, davet ve yönetim — yetki

[Modül](base.md) · [Yetkilendirme](../../../teslim-belgeleri/06-yetkilendirme.md)

- Üyelik, yönetim ve ayrılma · [EV-09](../../Security/Authorization.md#ev-09) · [EV-15](base.md#ev-15) · [EV-16](base.md#ev-16) · [EV-33](../Expenses/base.md#ev-33)

<a id="ev-38"></a>

<!-- Önceki kaynak: docs/prompts/38-karsilikli-yonetici-devri.md -->

# EV-38 — Karşılıklı yönetici devri

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.
23 Aralık 2026 · v1.0 koddan önce DEV-040. [Tam sözleşme](../../../modules/yonetici-devri.md); AGENTS/KALAN-PLAN, öğretmen PDD ve UR-11/K-11-02/DR-02/03/04/07/08. HTML yardımcı; finans/üyelik/alarmlar korunur. Hedef yalnız gerçek kanıtla 11/14.

### P-EV-38.1 — Saf talep ve durum kuralları
D11 on alan, pending/terminal/revision/tarih/aktör, target membership nesli; eski optional pointer/epoch uyumu. Kendi/ayrılmış hedef ve stale karar tanımlı. AC-38.1/2.
### P-EV-38.2 — Atomik yönetici ve backend yetki
Offer+pointer, accept+owner+epoch+pointer, reject/cancel+pointer aynı transaction. Tek pending/UUID history, yalnız rolün gerçek aktörü, immutable final. Ayrılıp yeniden gelen hedefe eski karar yok; kapanmış ev ret. Borç devirle silinmez. AC-38.3/4/5/6.
### P-EV-38.3 — Eski davet ve bildirim entegrasyonu
Kabulde adminEpoch ilerler; yeni invite.ownerEpoch, eski belgede default. Önceki dönem aktif davet preview/accept ret, eski owner geri gelince de canlanmaz; mantıksal superseded history. Aynı source transaction D10 target/sender bildirimini ekler ve devir route'una götürür; metadata yetki vermez. AC-38.7/8.
### P-EV-38.4 — MVVM ve ayrı ekran
UID factory/port/repository + page-owned VM; server membership/live/cache/pending/error/late guard. Evim'den E14, aktif hedef/teklif, pending ve rol kararları, terminal liste/yenile/iptal ve 320/2x. Backend rolü UI'da erken yazma. AC-38.9/10.
### P-EV-38.5 — Gerçek hedefli ve etkilenen regresyon
Saf/VM/widget/gerçek adapter→backend; self/outsider/yanlış actor/iki yönlü eksik atomik parça, departed/rejoin, duplicate/stale/paralel/kapalı ev; mevcut finans/üyelik/davet/bildirim korumaları ve byte invariants. Analiz ve normal imzalı veri koruyan iOS. AC-38.11.
### P-EV-38.6 — Belgeler/yayın/tek kabul
Gerçek kaynak-test izi, veri/UI/UR/yetki/karar/envanter; yalnız kanıtla 11/14, final 15/15 değil. Yalnız evortak-flutter rules yayını; tek Ali yönetici/Saner-Mert üye manuel paket, sonucu bekle; sonraki modül yok. AC-38.12.

| Kabul | Ölçülebilir koşul |
|---|---|
| AC-EV-38.1 | Katı 10 alan/revision/tarih model; eski missing pointer/epoch uyumlu |
| AC-EV-38.2 | Teklif sadece başka aktif aynı ev üyesine, rol henüz değişmez |
| AC-EV-38.3 | Teklif ve pointer iki yönlü atomik; tek pending, paralel teklif ezmez |
| AC-EV-38.4 | Yalnız aynı nesilde hedef kabul/reddeder; yalnız gönderen manager iptal; kendine/yetkisiz ret |
| AC-EV-38.5 | Kabulde request+owner+epoch atomik; üye listesi/finans aynı, eski manager üye |
| AC-EV-38.6 | Terminal/stale/tekrar/paralel karar, target leave-rejoin ve kapalı ev ret/tek sonuç |
| AC-EV-38.7 | Eski dönem davetleri kabul/preview ve eski manager'a dönüşte geçersiz; yeni manager daveti çalışır |
| AC-EV-38.8 | Doğru alıcıya tekil source bildirim, link yalnız devir ekranı; tıklama karar vermez |
| AC-EV-38.9 | UID/home/verified/dispose/late/offline eski veri veya rol başarısı sızdırmaz |
| AC-EV-38.10 | Ayrı E14/nav, role controls, confirm/iptal/hata/empty/320-2x işlevli |
| AC-EV-38.11 | Gerçek gerekli test/analiz/native/Keychain ve kişisel hash; eski finans kapısı korunur |
| AC-EV-38.12 | Tam belge/iz/yayın/gerçek 11/14, tek manuel paket, sonraki modül yok |

Çıktı: admin_transfers feature, household factory/page ve invitation epoch compatibility, notification types/proof/route, ilgili rules/tests/tools/docs. Finans canonical şema/ödemeler/yerel alarmlar, Storage/Blaze/Swift/Git veya gerçek kullanıcı verisini otomatik değiştirme dışarıda.

## v1.1 — Bildirimdeki talebe odak (ilgili değişiklikten önce)
AC-38.8: devir bildirimi sourceID'yi E14'e geçirir. Son 50 dışında da olsa aynı evde o talep server'dan okunur ve ayrıca gösterilir; tıklamak yeni/başka teklife karar değildir. Varsayılan Evim girişi son 50/pending görünümüdür. Yetki/UID/nesil ve terminal immutable sınırları aynı; yeni ekran veya P/AC yok.

v1.1 UI ayrıntısı (ilgili değişiklikten önce): Household modelinde optional adminEpoch okunur; Evim açıkken owner veya dönem değiştiğinde eski davet listesi temizlenip yeni yönetici için tekrar yüklenir. A→B→A snapshot birleşmesinde de eski aktif davet kartı kalmaz; metadata ayrı yapı sayılmaz.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Karşılıklı yönetici devri.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-38.1, P-EV-38.2, P-EV-38.3, P-EV-38.4, P-EV-38.5, P-EV-38.6. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-38.1, AC-EV-38.2, AC-EV-38.3, AC-EV-38.4, AC-EV-38.5, AC-EV-38.6, AC-EV-38.7, AC-EV-38.8, AC-EV-38.9, AC-EV-38.10, AC-EV-38.11, AC-EV-38.12. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-040](../../../dogrulama/DEV-040.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-16 ve EV-36 sonrası hedef kabul edene kadar yönetici aynı kalır. Yeni yönetim döneminde önceki davet geçersizdir.

**Bağlam** · K-02-03 · K-03-03 · K-03-04 · K-10-05 · K-11-02 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-040](../../kayitlar/DEV-040-karsilikli-yonetici-devri.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-38.1 | [admin_transfer.dart](../../../../lib/features/admin_transfers/domain/admin_transfer.dart) |
| P-EV-38.2 | [firestore_admin_transfer_repository.dart](../../../../lib/features/admin_transfers/data/firestore_admin_transfer_repository.dart), [firestore.rules 259](../../../../firebase/firestore.rules#L259) |
| P-EV-38.3 | [firestore_invitation_repository.dart](../../../../lib/features/household/data/firestore_invitation_repository.dart), [notification_plan.dart](../../../../lib/features/notifications/domain/notification_plan.dart) |
| P-EV-38.4 | [admin_transfer_page.dart](../../../../lib/features/admin_transfers/presentation/admin_transfer_page.dart), [admin_transfer_view_model.dart](../../../../lib/features/admin_transfers/application/admin_transfer_view_model.dart) |
| P-EV-38.5 | [admin_transfer_test.dart](../../../../test/admin_transfer_test.dart), [check_admin_transfer_rules.py](../../../../tool/check_admin_transfer_rules.py) |
| P-EV-38.6 | [admin_transfer_wire_test.dart](../../../../test/admin_transfer_wire_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-040](../../../dogrulama/DEV-040.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Ayrılıp dönen hedef eski üyelikle devir kabul edemesin. Sunucu onayından önce yönetici satırını değiştirme.


<a id="ev-41"></a>

<!-- Önceki kaynak: docs/prompts/41-ev-arsivi.md -->

# EV-41 — Son üyeye salt okunur ev arşivi

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.
DEV-043 v1.0 koddan önce; [tam sözleşme](../../../modules/ev-arsivi.md). AGENTS/öğretmen/KALAN-PLAN, mevcut borç ve erişim kararları korunur.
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
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-41.1, P-EV-41.2, P-EV-41.3, P-EV-41.4, P-EV-41.5. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-41.1, AC-EV-41.2, AC-EV-41.3, AC-EV-41.4, AC-EV-41.5, AC-EV-41.6, AC-EV-41.7, AC-EV-41.8, AC-EV-41.9, AC-EV-41.10. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-043](../../../dogrulama/DEV-043.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-16 ve EV-39 sonrası yalnız uygun son üyeye okuma hakkı ver. Eski kapanışlar yeni hak üretmez.

**Bağlam** · K-09-02 · K-11-04 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-043](../../kayitlar/DEV-043-ev-arsivi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-41.1 | [home_archive.dart](../../../../lib/features/archives/domain/home_archive.dart) |
| P-EV-41.2 | [firestore_home_archive_repository.dart](../../../../lib/features/archives/data/firestore_home_archive_repository.dart), [firestore.rules 68](../../../../firebase/firestore.rules#L68) |
| P-EV-41.3 | [firestore.rules 7](../../../../firebase/firestore.rules#L7) |
| P-EV-41.4 | [home_archive_page.dart](../../../../lib/features/archives/presentation/home_archive_page.dart), [home_archive_view_model.dart](../../../../lib/features/archives/application/home_archive_view_model.dart) |
| P-EV-41.5 | [home_archive_test.dart](../../../../test/home_archive_test.dart), [check_archive_rules.py](../../../../tool/check_archive_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-043](../../../dogrulama/DEV-043.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Açık finans varken arşivleme. Önceden kapanmış eve sonradan otomatik okuma hakkı tanıma.
