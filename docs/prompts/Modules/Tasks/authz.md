# Görevler, sıra, geçmiş ve hatırlatmalar — yetki

[Modül](base.md) · [Yetkilendirme](../../../teslim-belgeleri/06-yetkilendirme.md)

- Üyelik, atama ve toplu düzeltme · [EV-18](base.md#ev-18) · [EV-24](base.md#ev-24) · [EV-27](base.md#ev-27) · [EV-35](base.md#ev-35)

<a id="ev-19"></a>

<!-- Önceki kaynak: docs/prompts/19-gorev-atama-ustlenme.md -->

# EV-19 — Görev atama ve üstlenme

21 Aralık 2026 · v1.0 · Koddan önce. UR-03/04; K-04-02/03; mevcut EV-18 temeli. Swift GorevAtama ve TaskParticipation davranışı esas, HTML yalnız yardımcı akış referansı. Ödev şartı gerçek rol/yetki/CRUD/PDD; ekran/şema sayısı şişirilmez.

## Amaç / veri uyumluluğu
Ortak tek seferlik göreve güncel üyeden isteğe bağlı sorumlu, yalnız kendi adına üstlenme/bırakma ekle. assignedTo planlanan, claimedBy geçici üstlenen, completedBy gerçek yapan. Eski task belgelerinde iki yeni alan yoksa null okunur; kişisel JSON/alışveriş/eski geçmiş korunur. Yeni atama aktif üyeye; eski üyeden kalan değişmeyen referans yalnız geçmiş/sunum bilgisidir, erişim vermez. Tamamlama claim'i temizler, assignment'ı korur; undo completion alanlarını temizler, assignment'ı korur. Ortak tekrar/dönüşüm ve bildirim henüz yok.

## Sıralı küçük promptlar — uygulama metni

### P-EV-19.1 — Domain ve VM
HomeTask.edit için eski atamayı koruma ile açıkça null'a temizleme ayrımı ekle. Kişisel atama yasak. Ortak VM'ye güncel UID→görünen ad callback'i; yeni atamada aktif üyelik doğrulaması. Claim/release mevcut TaskRules kurallarını kullansın, busy/pending/dispose kapıları korunsun. Düzenlenen task form açıldıktan sonra ad/tarih/assignment/claim/done değişmişse eski editor sessiz üzerine yazmasın; güncel kaydı yeniden açma hatası versin. AC-EV-19.1/2/6.

### P-EV-19.2 — Wire ve eski belge okuma
Task codec assignedTo/claimedBy optional alanlarını okusun/yazsın; eski EV-18 required alanlarını zorunlu tutup yalnız bu iki optional alanı kabul et. Shopping codec kesin şeması değişmesin. Alanlar null veya geçerli UID string; done görevin claim'i null. Metadata/state/revision/atomik paket korunur; tüm belgeleri göç için yeniden yazma. AC-EV-19.1/3.

### P-EV-19.3 — Backend aktör geçişleri
Create claim=null; assignment null veya aktif üye. Açık edit claim'i değiştiremez; assignment yeni değeriyse aktif üye olmalı. Claim ayrı paket: old null→auth.uid; release yalnız old auth.uid→null; ad/tarih/assignment bu geçişte aynı kalır. Başkası üstlenmişse devralma ve onun adına claim/release ret. Completion başka güncel üye tarafından yapılabilir ama claim=null, assignment aynı, gerçek actor/server time. Undo assignment korunur. Değişmeyen eski üye referansı üyelik vermez; completed geçmiş ret. Revision yarış ve üyelik kaybı backend'de doğrulanır. AC-EV-19.2/3/4/5.

### P-EV-19.4 — Swift tarzı UI
Ortak editöre nullable Sorumlu Cupertino seçimi ekle; güncel görünen adları kullan, e-posta/UID gösterme. Kişiselde seçici yok. Kartta Sorumlu/Üstlenen/Yapan ayrıdır; açık unclaimed task için Ben üstleniyorum, kendi claim'inde Üstlenmeyi bırak; diğer üye claim'inde bu eylemler görünmez. Tamamlama ayrı dairede kalır. Busy/pending kapısı, uzun ad/dar ekran ve iptal/eskimiş form davranışı korunur. AC-EV-19.5/6.

### P-EV-19.5 — Kanıt ve teslim
VM assign/unassign/invalid-member/personal/stale-form/claim/release/other-complete/undo, codec eski/yeni kayıt, UI seçim/iptal/actor ayrımı/320 büyük yazı testleri. Demo rules yetkili tüm geçişler, sahte aktör/yabancı release, aynı-revision claim yarışı, yarım paket/üyelik kaybı ve eski belgenin okunabilirliği. Analyze/full suite/normal imzalı iOS/Keychain/hash ve yalnız Flutter rules yayını. Kullanıcıya yeni açıklamalı manuel test ver, geçti sayma. AC-EV-19.1…7.

## Kabul

| Kimlik | Ölçülebilir sonuç |
|---|---|
| AC-EV-19.1 | Eski task null aktör alanlarıyla okunur; kişisel kayıt ve shopping şeması korunur; atama temizlenebilir |
| AC-EV-19.2 | Claim yalnız self/null→self, release yalnız kendi claim'i; başkasının claim'i ret |
| AC-EV-19.3 | Atama/claim revision paketine bağlı, eski/yarım işlem ret, eşzamanlı claim tek kazanan |
| AC-EV-19.4 | Başkası tamamlarsa gerçek yapan değişir, assignment korunur, claim temizlenir; undo assignment'ı korur |
| AC-EV-19.5 | Yeni assignee güncel üye; kişisel atama/başkası adına claim/yabancı ve ayrılan yazısı ret; eski referans erişim vermez |
| AC-EV-19.6 | Nullable seçici/iptal, ayrı aktör etiketleri ve doğru düğmeler; stale form/busy/pending engeli; dar ekran taşmaz |
| AC-EV-19.7 | İlgili otomatik/native/koruma kanıtı ve manuel kabul ayrımı; hocanın şart durumu gerçek kaydedilir |

## Çıktılar / kapsam dışı
HomeTask/TaskRules/SharedTaskRules/TaskVM, task codec ve ortak codec requiredFields uzantısı, main composition, TaskEditor/TaskPage, Firestore rules, Dart/demo testleri ve ilgili PDD/modül/şema/kabul belgeleri. Yeni koleksiyon veya bağımsız ekran eklenmez. Tek seferlik ortak görev, kişisel tekrar devam eder. İnaktif eski claim'i başka üyeye devretme, dönüşüm ve üyelik sonrası sıra düzenleme yeni özellik olarak bu adımda eklenmez.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-19.1, AC-EV-19.2, AC-EV-19.3, AC-EV-19.4, AC-EV-19.5, AC-EV-19.6, AC-EV-19.7. Yazım varyantları kaynak/test izinde eşleştirilir.

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-18 üzerine sorumlu, üstlenen ve yapanı ayrı tut. Başkası üstlenmeyi kendi adına bırakamaz.

**Bağlam** · K-04-02 · K-04-03 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-021](../../kayitlar/DEV-021-gorev-atama-ustlenme.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-19.1 | [task_rules.dart](../../../../lib/features/tasks/domain/task_rules.dart), [task_view_model.dart](../../../../lib/features/tasks/application/task_view_model.dart) |
| P-EV-19.2 | [shared_task_rules.dart](../../../../lib/features/tasks/domain/shared_task_rules.dart) |
| P-EV-19.3 | [firestore.rules 823](../../../../firebase/firestore.rules#L823) |
| P-EV-19.4 | [task_editor.dart](../../../../lib/features/tasks/presentation/task_editor.dart), [task_page.dart](../../../../lib/features/tasks/presentation/task_page.dart) |
| P-EV-19.5 | [task_participation_test.dart](../../../../test/task_participation_test.dart), [check_task_participation_rules.py](../../../../tool/check_task_participation_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-021](../../../dogrulama/DEV-021.md)
