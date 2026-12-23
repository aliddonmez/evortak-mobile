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
