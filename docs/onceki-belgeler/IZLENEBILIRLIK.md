# EvOrtak — Gereksinim, prompt, kod ve kanıt izi

20 Aralık 2026 · DEV-018. Asıl tekil AC/test/source bağlantıları [PDD-ESLESTIRME](PDD-ESLESTIRME.md) içindedir; aşağıdaki tablo ürün kapsamını özetler.

| Gereksinim | Sözleşme / küçük prompt | Gerçek çıktı | Kanıt ve sınır |
|---|---|---|---|
| UR-01 / K-01-01…04 | EV-03/08; hesap | Auth port/SDK/VM/form; PersonalWorkspace/SessionApp | 9 adım kullanıcı kabulü; fake/widget/dosya; ev verified kapısı demo |
| UR-02 / K-02-01…04 | EV-15; ev/davet | Firestore home/current/invitation, link binding | 114 demo kontrollerinin ilgili kısmı; üretim rules eşit; yeni canlı kabul bekliyor |
| UR-03 / K-03-01…04 | EV-15/16; yetki | owner/member + home/scope kuralları | UI gizlemesine ek backend ret; kişisel/ortak görev remote henüz yok |
| UR-04/05 | EV-02/04/13 | Kişisel TaskRules/VM/UI; saf ortak domain | Yerel/saf test var; ortak UI/backend/revizyon bekliyor |
| UR-06 | EV-05/03/13 | Kişisel ShoppingItem/VM/UI/JSON | Yerel test var; üstlenme/ortak CRUD/online kalıcılık bekliyor |
| UR-07/08/09/10 | Gelecek modüller | Gider/ödeme/ek/uzaktan bildirim uygulanmadı | Gereksinim var; kod/test veya 15 yapı karşılığı sayılmaz |
| UR-11 / K-11-03 alt kapsam | EV-16 v1.2 P-16.5…9; gerçek DEV-017 v1.1 | Member leave, owner remove/close | Atomik demo/VM/widget; borç kapısı/devir/salt-okunur arşiv değil |
| UR-12 / K-12-04 davet alt kapsamı | EV-15/16.1 | Online transaction ve sınırlı bekleme/yenileme | Ortak offline kuyruk/eşitleme yok; gerçek retry kabulü bekliyor |
| DR-01…08 | 01…07, SART, matris | Güncel proje/doküman/source | Final 15+15/Git teslim hâlâ açık |

## Gerçek görev zinciri

DEV-001…005 kişisel liste/görünüm/bulgu; DEV-006…008 ayrı Core/iOS hazırlığı; DEV-009 hesap; DEV-010 engelli mail markası; DEV-011…013 örnek/geriye dönük belge; DEV-014 ev/davet kodu; DEV-015 Frankfurt kurulumu/yayın; DEV-016 yönetim/yenileme; DEV-017 satır/ayrılma; DEV-018 bu denetimdir. Tam metin ve gerçek sonuçlar [görev dizininde](../prompts/kayitlar/DIZIN-onceki.md).

Güncel 39 lib, 84 test, 17 küme/58 prompt/93 AC ve ayrı 114 demo kontrolü. Yeni dört küçük prompt eski aynı P-16.5 işini ayrıştırır; yeni test/özellik veya geçmişte çalıştırılmış yeni talimat sayılmaz. Mevcut kaynaklardaki P-16.5 etiketi v1.1'in gerçek izidir; güncel rol dağılımı dış tabloda açık.

Yerel Git indeksinde yalnız README ve .gitignore izleniyor; uygulama/belgeler henüz untracked. Bu denetim commit/push yapmadı, uzak GitHub durumunu doğrulamadı. Kod/commit bağı bu nedenle nihai teslim için açık kalır; olmayan commit atanmaz.

## DEV-019 güncel iz

UR-06 / K-06-01/02/04 ve UR-12 / K-12-01/02 alışveriş alt kapsamı → EV-17 v1.0 P-17.1…5 / AC-17.1…6 → SharedShoppingBatch, FirestoreShoppingRepository, SharedShoppingWorkspace, RecordViewModel feed, ShoppingPage → test/shared_shopping_test.dart ve tool/check_shopping_rules.py → [DEV-019](../dogrulama/DEV-019.md). Gerçek iki hesap/offline restart kabulü bekler; K-06-03 üstlenen kişi ve K-12-03 görev/ek çakışması bu dilimle tamamlanmaz.


### Ortak alışveriş kullanıcı kabulü — 21 Aralık

UR-06 K-06-01/02/04 ve UR-12 K-12-01/02 alışveriş alt kapsamı → EV-17 → [manuel 1–7 ve 9](../dogrulama/ORTAK-ALISVERIS-MANUEL-TESTLER.md) kullanıcı bildirimiyle geçti. Test 8 gerçek iki cihaz yarış kabulü bekliyor; demo yarış kanıtı ayrı. K-06-03 üstlenen kişi, ortak görev ve finans bu sonuçla tamamlanmaz. Önceki DEV-019 yürütme kaydı değiştirilmedi.

## DEV-020 — ortak görev temel izi

UR-03/04/12 temel görev alt kapsamı → EV-18 P-18.1…5 / AC-18.1…7 → TaskVM/SharedTaskRules/codec/ortak adaptör/workspace/UI/rules → shared_task_test ve check_task_rules → [DEV-020](../dogrulama/DEV-020.md). Manuel iki hesap/offline testleri henüz bekler. K-04-02 planlanan sorumlu kısmı, K-04-03 üstlenme ve UR-05 ortak dönüşüm bu dilimde tamamlanmaz.


### EV-18 kullanıcı kabulü — 21 Aralık

UR-03/04/12 temel görev alt kapsamı → EV-18 → [manuel 1–8](../dogrulama/ORTAK-GOREV-MANUEL-TESTLER.md) kullanıcı bildirimiyle geçti. 9 gerçek iki cihaz yarış kabulü bekliyor; demo yarış kanıtı ayrı. Atama/üstlenme ve ortak tekrar/dönüşüm bu sonuçla tamamlanmaz. Geçmiş DEV-020 yürütme kaydı değiştirilmedi.

## DEV-021 atama/üstlenme izi

UR-04 K-04-02/03 ve UR-03/12 ilgili alt kapsamı → EV-19 P-19.1…5 / AC-19.1…7 → domain/VM/codec/UI/rules → task_participation_test / check_task_participation_rules → [DEV-021](../dogrulama/DEV-021.md). [Yeni manuel kabul](../dogrulama/GOREV-ATAMA-MANUEL-TESTLER.md) bekliyor. Bu adım UR-05 ortak tekrar/dönüşümü tamamlamaz.

## DEV-022 güncel bağlantı izi
UR-12 / K-12-01/02 / DR-06 → EV-20 P-20.1…4 / AC-20.1…6 → RecordVM/recoverable port/SDK reset/native hint/RecordPage → [kaynak-test eşleştirmesi](PDD-ESLESTIRME.md) → [gerçek kanıt](../dogrulama/DEV-022.md). Manuel atama 9 hata→yeniden kabul bekliyor; diğer atama testlerinin geçtiği varsayılmaz. Güncel 21/77/119; yeni ekran/yapı sayılmaz.

## DEV-023 — ortak tekrar güncellemesi
UR-04/05/12, K-05-03/04, DR-06 → EV-21 P-21.1…4 / AC-21.1…7 → domain/VM/codec/editor/rules → 130 Flutter/259 demo/native hazır. Production yayın açık kullanıcı onayıyla tamamlandı; yeni manuel kabul bekliyor. Güncel 22/81/126; 15+15/final açık. [Gerçek durum](../dogrulama/DEV-023.md).

## DEV-024 — otomatik bağlantı
UR-12/K-12-01/02 ve DR-06 → EV-22 P-22.1…3 / AC-22.1…5 → coordinator/main/RecordVM → yeni otomatik takip testleri ve mevcut regresyon → DEV-024. Ortak tekrar kullanıcı 1–7 geçti/8 bekliyor, otomatik radyo kabulü ayrı. [Gerçek sonuç](../dogrulama/DEV-024.md).

## DEV-025 — dönüşümlü görev
UR-04/05/12, K-05-01…04, DR-06 → EV-23 P-23.1…4 / AC-23.1…7 → task domain/VM/codec/UI/rules → hedefli Dart ve 41 task-only demo → native/yayın/manuel sınırı. Tam uygulama testi bu adımın kanıtı diye sunulmadı. [Gerçek sonuç](../dogrulama/DEV-025.md).


DEV-025 son durum: açık kullanıcı onayıyla yalnız Flutter rules yayını ve silmeden normal iOS güncellemesi tamamlandı; 7 kişisel JSON hash değeri aynı. Yeni manuel kabul bekliyor; önceki hedefli kontroller yeniden çalıştırılmadı. [Yayın kanıtı](../dogrulama/DEV-025.md).

## DEV-026 — ayrılan üye uyarısı
UR-04/05/DR-06 → EV-24 P-24.1…3 / AC-24.1…5 → TaskRules/TaskVM/Page/Editor → hedefli yeni ve ilgili sıra/atama kontrolleri → DEV-026. Yeni manuel sonuç otomatik testten ayrıdır. [Gerçek sonuç](../dogrulama/DEV-026.md).

## DEV-027 — hesap ad soyad
UR-01/K-01-05 ve DR-03/06 → EV-25 P-25.1…3 / AC-25.1…5 → Account/Auth SDK/VM/Page/NameEditor → hedefli hesap+workspace testleri → DEV-027 ve yeni manuel profil kabulü. [Gerçek sonuç](../dogrulama/DEV-027.md).

## DEV-029 — K-05-05 toplu görev düzeltme
Yeni kullanıcı koşulu için domain planı→VM scope/üyelik/stale kontrolü→mevcut revision/batch ile tek save uygulanır. Önizleme/Uygula açıktır; geçmiş/kişisel/sağlam görevler silinmez/değişmez. Sıra filtrelenir, yetersiz sıra kapanır ve ayrılan sorumlu güncel kişiye atanır. Hedefli kanıt ve yeni manuel kabul ayrıdır; rules/şema/rol ve altı online yol aynı, 15+15/final açık. [Güncel sözleşme ve sonuç](../dogrulama/DEV-029.md).

## DEV-033 — Güncel finans izi
UR-07/08 ve ilgili UR-10/11/12 → [EV-31](../prompts/31-masraflar-tam-modul.md) → [ayrıntılı kaynak/test eşleştirmesi](PDD-ESLESTIRME.md) → [gerçek DEV-033 sonucu](../dogrulama/DEV-033.md). UR-09 fiş kullanıcı kararıyla ertelendi, otomatik geçti sayılmaz. K-11-03 finans guard'ı artık backend'dedir; ayrı arşiv erişimi/devir kapsamı bitmiş sayılmaz.

## DEV-034 — Kalan plan izi
DR-02/03/07/08 ve ilgili UR-05/07/08/10/11/12 → [EV-32 P-32.1…3 / AC-32.1…4](../prompts/32-prototip-kalan-plan.md) → [gerçek görev](../prompts/kayitlar/DEV-034-prototip-kalan-plan.md) → [KALAN-PLAN](KALAN-PLAN.md) + ana belge bağlantıları → [belge/sayım/kaynak koruma kanıtı](../dogrulama/DEV-034.md). Uygulama kaynak çıktısı yok; gelecek modüllerin kod/test karşılığı henüz planlıdır.

DEV-035: UR-11/K-11-01/03 ve DR-06 → [EV-33](../prompts/33-finans-ayrilma-hata-bildirimi.md) → [VM/ekran/test kanıtı](../dogrulama/DEV-035.md). Borç koruması değiştirilmeden görünür hata düzeltildi; manuel 6 tekrar, 12 açıklama/13 bekliyor.

DEV-036: UR-04/05/12, K-05-06 ve DR-02…08 → [EV-34 v1.1](../prompts/34-gorev-ayrintisi-gecmis.md) → [kaynak/test eşleştirmesi](PDD-ESLESTIRME.md) → [gerçek sonuç](../dogrulama/DEV-036.md). D08/E12 uygulandı; kullanıcı kabulü bekler.
