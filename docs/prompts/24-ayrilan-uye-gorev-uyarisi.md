# EV-24 — Ayrılan ev üyesi için görev uyarısı ve düzeltme

22 Aralık 2026 · v1.0 · Koddan önce sözleşme. UR-04/05, K-05-01/02, KD-10/EV-23 inaktif üyeyi sessiz atlamama ve DR-06. Kullanıcı evden ayrılan sorumlu/sıra üyesi için görünür uyarı istedi; bekletmek yerine güncel sorumlu/sıra seçme eylemi sunulur. Yeni otomatik sıra atlama politikası kurulmaz.

### P-EV-24.1 — Domain üyelik durumu ve ViewModel
Açık ortak görevde aktif üyeler dışında kalan assignedTo veya rotationMemberIds tespitini saf TaskRules'ta tut; yalnız sıranın o kişiye gelmesini bekleme, listedeki gelecek inaktif kişi de uyarı doğursun. Güncel VM membership callback'i her değerlendirmede kullanılsın; profil adı değil gerçek üye ID kümesi belirlesin. Kişisel/tamamlanan geçmişte gereksiz uyarı yok. Açıklama ve düzeltme etiketi VM'de; sıra ilerletme/actor kuralları değişmez. AC-EV-24.1/2.

### P-EV-24.2 — Açık ve erişilebilir düzeltme
Kartta bu kişi artık evde değil açıklaması ve Sırayı düzenle / Sorumluyu değiştir düğmesi, mevcut TaskEditor'a açılır; completion dairesinin tap alanından ayrı olsun. Formda ayrılan üye uyarısı ve tek aktif üye kaldıysa sırayı kapatma rehberi sun. Kullanıcı picker'da açıkça sırayı kapatır ve sorumlu hâlâ ayrılan kişiyse formdaki assignee null olur; kaydetmeden veri yazılmaz. Aktif sorumlu korunur, iptal değişiklik yapmaz. Uyarı kendi başına veri silmez/atananı değiştirmez. AC-EV-24.2/3/4.

### P-EV-24.3 — Hedefli doğrulama ve güncelleme
Yalnız yeni üyelik uyarısı/domain/VM/widget ile etkilenen sıra/atama testleri; tam uygulama regresyonu yok. Aktif/ayrılmış sorumlu, gelecekteki sıra üyesi, kişisel/geçmiş, tek aktif üyeyle sırayı kapatma+unassign, düzeltme düğmesi+Kaydet/Vazgeç ve dar ekranı kontrol et. Analiz/normal iOS imza/kurulum/kişisel JSON korunumu. Rules/şema aynı kaldığı için yeni deploy yok. Kullanıcının yeni manuel kabulü ayrı bekler. AC-EV-24.1…5.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-24.1 | Açık ortak görevde ayrılan assignee veya sıradaki herhangi bir inaktif ID güncel üyelikten tespit edilir |
| AC-EV-24.2 | Kart ve form anlaşılır uyarı gösterir; düğme mevcut düzenleyiciye gider, yanlışlıkla completion yapmaz |
| AC-EV-24.3 | Sorumlu/sıra güncel kişilerle düzeltilir; tek aktif kişide açıkça sırayı kapatıp ayrılmış sorumluyu kaldırmak mümkündür |
| AC-EV-24.4 | Uyarı/verilen form iptali veri yazmaz; aktif, kişisel, tamamlanan geçmiş ve eski sıranın sessiz atlanmama kuralı korunur |
| AC-EV-24.5 | Hedefli test/native/veri kanıtı ve yeni manuel kabul ayrıdır; rules/Swift/billing değişmez, 15+15 şişirilmez |

Çıktılar: TaskRules/TaskVM/TaskPage/TaskEditor, hedefli test ve PDD/sonuç. Mevcut üyeler aynı verified yetki ve revision ile kaydeder; yeni backend izni gerekmez. Claim'i devralma ve otomatik sıra atlama bu kapsamda eklenmez.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Ayrılan ev üyesi için görev uyarısı ve düzeltme.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-24.1, P-EV-24.2, P-EV-24.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-24.1, AC-EV-24.2, AC-EV-24.3, AC-EV-24.4, AC-EV-24.5. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-026](../dogrulama/DEV-026.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-23 sonrası ayrılmış üyeyi açık görevde görünür kıl. Geçmişi değiştirme ve sessiz atlama yapma.

**Bağlam** · K-05-05 · K-11-03 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-026](kayitlar/DEV-026-ayrilan-uye-gorev-uyarisi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-24.1 | [task_view_model.dart](../../lib/features/tasks/application/task_view_model.dart), [task_rules.dart](../../lib/features/tasks/domain/task_rules.dart) |
| P-EV-24.2 | [task_page.dart](../../lib/features/tasks/presentation/task_page.dart), [task_editor.dart](../../lib/features/tasks/presentation/task_editor.dart) |
| P-EV-24.3 | [departed_task_member_test.dart](../../test/departed_task_member_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-026](../dogrulama/DEV-026.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Uyarıyı göstermek tek başına görevi değiştirmesin. Tamamlanmış geçmişi yeni kişiye atama.
