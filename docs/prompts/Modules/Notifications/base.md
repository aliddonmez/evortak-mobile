# Bildirim merkezi

<a id="ev-36"></a>

<!-- Önceki kaynak: docs/prompts/36-bildirim-merkezi.md -->

# EV-36 — Bildirim merkezi ve hesaba bağlı tercihler

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.
23 Aralık 2026 · güncel v1.1; ilk v1.0 koddan önce DEV-038, v1.1 ilgili toplu sınır değişikliğinden önce. [Tam veri/olay/yetki/UI sözleşmesi](../../../modules/bildirim-merkezi.md), AGENTS/KALAN-PLAN, UR-10/K-10-01…03 ve DR-02/03/04/07/08 esas. Üçüncü kişi HTML yardımcı referans; demo üretim değildir.

### P-EV-36.1 — Domain ve ölçülebilir olay planı
Sözleşmedeki D09/D10 tip/alan/null/ID kuralları ve saf görev/ödeme/join alıcı planı; actor/alıcı ayrımı, deterministic ID, tercihler yalnız görünürlük. AC-36.1/2.
### P-EV-36.2 — Atomik üretim ve backend yetki
Gerçek task save/finance transaction/invite accept aynı atomik pakete plan ekler; rules aynı kaynak geçişi ve alıcıyı doğrular. Private içerik immutable, recipient metadata dışında update yok. Mevcut yetki/borç/history korunur; 10/20/1000 bütçe hedefli ölçülür. AC-36.3/4/5.
### P-EV-36.3 — Repository/VM ve UID kapsamı
Firestore inbox live page+cursor, cache/pending/hata, transaction tercih revision, okundu/gizle/restore; eski hesap sonuçları atılır. Server güncel üyelik ile open guard, bozuk kaynak boş başarı değil. AC-36.6/7.
### P-EV-36.4 — Gerçek navigasyon ve tercihler
Hesabım girişi/rozet, bildirim listesi/filtre/ayarlar ve görev/masraf/Evim route'u; 320/2x, loading/error/empty/iptal, scope kaybında içerik gizleme. Cihaz alarmı ayrı, push iddiası yok. AC-36.8/9.
### P-EV-36.5 — Hedefli test ve korunmuş sürüm
Domain/VM/widget/adaptör + doğrudan rules alıcı/olay/sahte mesaj/duplicate/yarış/üyelik/eski veri, max finans ve görev/alarm regresyonu; analiz ve imzalı native veri koruyan sürüm. Etkilenmeyen tüm uygulama gereksiz tekrar değil. AC-36.10/11.
### P-EV-36.6 — Kanıt ve tek kabul paketi
Kaynak-test izi/veri/UI/yetki/envanter ve gerçek DEV sonucu. Ancak uygulandı/doğrulandıysa 10/13; final 15+15 değil. Ali yönetici, Saner/Mert üye açıklamalı tek manuel paket; sonuç beklenir, devir modülü yok. AC-36.12.

| Kabul | Ölçülebilir sonuç |
|---|---|
| AC-EV-36.1 | Katı D09/D10 codec; missing prefs default, bozuk belge hata; OS alanı yok |
| AC-EV-36.2 | Mert Saner sorumlu task'ı üstlenir→yalnız Saner; self/ilgisiz alıcı yok; ödeme karşı tarafı/join yönetici doğru |
| AC-EV-36.3 | Gerçek batch/transaction'da doğrulanan kaynak olmadan create ret, forged actor/type/alıcı/zaman ret |
| AC-EV-36.4 | Aynı olay duplicate/replay çoğalmaz; yeni revision yeni olay; notification immutable ve private |
| AC-EV-36.5 | Önceki görev/history/finans/borç/join yetkileri geçer; ilgili en büyük batch bütçede |
| AC-EV-36.6 | Tercih/read/hidden kalıcı; UID/ev değişiminde eski callback içerik/yazı sızdırmaz |
| AC-EV-36.7 | Güncel server üyelik doğrulanmadan link açılmaz; üyelik kaybı/başka ev/eski kaynak engelli |
| AC-EV-36.8 | E13 giriş/rozet/okundu/gizle/restore/sayfalama/ilgili kayıt gerçek; iptal yazmaz |
| AC-EV-36.9 | 320/2x ve loading/error/empty/cache/pending durumları açık |
| AC-EV-36.10 | Yerel görev/fatura alarmı/izin davranışı korunur; tercih uzaktan OS açmaz; push yok |
| AC-EV-36.11 | Hedefli test/analiz/normal imzalı native/yayın ve veri koruma gerçek kanıtlı |
| AC-EV-36.12 | Belgeler/iz/gerçek 10/13 ve tek manuel paket; kullanıcı sonucu bekler |

Çıktı sınırı: notifications feature/workspace, main/session/EvOrtak/account composition; task/finance/invite repository entegrasyonu; ilgili rules/test/tool/docs. Finans şeması/para politikası, Storage/Functions/Blaze/push, Swift, veri silme ve izinsiz Git dışarıda.

## v1.1 — Toplu görev alıcı sınırı (ilgili düzeltmeden önce)
Toplu görev onarımında aynı işlemde aynı alıcıya yönelen aynı tür atama olayları tek bildirimde birleştirilir; kaynak ilk gerçek değişen görevdir, UI görev sorumluluğu güncellendi der ve o ayrıntıyı açar. Görevlerin tamamının asıl atomik onarımı korunur; bildirim sayısı görev sayısıyla büyümez. Birleştirme mesajı görev adedi veya bütün görevler için tamamlanma iddiası içermez. Normal tek görev claim/complete ve farklı yeni tekrar olayları kendi türleriyle kalır. AC-36.2/5 gerçek çok görevli batch ile doğrulanır. Yeni P/AC/yapı yok.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Bildirim merkezi ve hesaba bağlı tercihler.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-36.1, P-EV-36.2, P-EV-36.3, P-EV-36.4, P-EV-36.5, P-EV-36.6. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-36.1, AC-EV-36.2, AC-EV-36.3, AC-EV-36.4, AC-EV-36.5, AC-EV-36.6, AC-EV-36.7, AC-EV-36.8, AC-EV-36.9, AC-EV-36.10, AC-EV-36.11, AC-EV-36.12. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-038](../../../dogrulama/DEV-038.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-15, EV-19 ve EV-31 olaylarını tek işlemde alıcıya bağla. Hesap tercihi yerel cihaz iznini açamaz.

**Bağlam** · K-10-01 · K-10-02 · K-10-04 · K-10-05 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-038](../../kayitlar/DEV-038-bildirim-merkezi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-36.1 | [notification_models.dart](../../../../lib/features/notifications/domain/notification_models.dart), [notification_plan.dart](../../../../lib/features/notifications/domain/notification_plan.dart) |
| P-EV-36.2 | [firestore.rules 181](../../../../firebase/firestore.rules#L181) |
| P-EV-36.3 | [firestore_notification_repository.dart](../../../../lib/features/notifications/data/firestore_notification_repository.dart), [notification_view_model.dart](../../../../lib/features/notifications/application/notification_view_model.dart) |
| P-EV-36.4 | [notification_page.dart](../../../../lib/features/notifications/presentation/notification_page.dart) |
| P-EV-36.5 | [notification_test.dart](../../../../test/notification_test.dart), [check_notification_rules.py](../../../../tool/check_notification_rules.py) |
| P-EV-36.6 | [finance_notification_wire_test.dart](../../../../test/finance_notification_wire_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-038](../../../dogrulama/DEV-038.md)


## Güncel kullanım / okuma eki · Sıralı uygulama ve sınır kontrolü

**P-EV-36.2**
1. Kaynak olaydan alıcıları çıkar. Aktörü ve ilgisiz üyeyi dışla.
2. Kaynak ve revizyondan kararlı bildirim kimliğini üret. Aynı olay tekrarlandığında ikinci kayıt oluşmasın.
3. Bildirimi kaynak değişikliğiyle aynı atomik yazıma bağla. Kaynaksız oluşturmayı reddet.
4. Alıcı dışında okumayı, alıcının da içerik değiştirmesini reddet. Okundu ve gizleme geçişlerini ayrı doğrula.

Kaynak işlem reddedildiğinde alıcıda bildirim kalmasın. Tercih değişikliği cihaz izni istemesin.
