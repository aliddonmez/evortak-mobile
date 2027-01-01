# Bugün

- E01 Bugün · [EV-04](BugunScreen.md#ev-04) · [EV-06](BugunScreen.md#ev-06) · [EV-42](BugunScreen.md#ev-42) · [EV-49](../Modules/Core/base.md#ev-49)
- E02 Görev formu · [EV-04](BugunScreen.md#ev-04) · [EV-19](../Modules/Tasks/authz.md#ev-19) · [EV-21](../Modules/Tasks/base.md#ev-21) · [EV-23](../Modules/Tasks/base.md#ev-23) · [EV-28](../Modules/Tasks/base.md#ev-28)
- E12 Görev ayrıntısı · [EV-24](../Modules/Tasks/base.md#ev-24) · [EV-34](../Modules/Tasks/base.md#ev-34) · [EV-35](../Modules/Tasks/base.md#ev-35)

<a id="ev-04"></a>

<!-- Önceki kaynak: docs/prompts/04-gorev-arayuzu.md -->

# EV-04 — Kişisel görev ekranı ve editörü

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Geçerli geliştirme sözleşmesi.

Gerçek geçmiş: DEV-001, DEV-002, DEV-003, DEV-004, DEV-005. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Kişisel görev ekranı ve editörü için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **UR-04, UR-05; K-04-01, K-05-03; DR-06**. [Ortak bağlam](../Rules/general_rules.md), [mimari](../../teslim-belgeleri/03-teknik-mimari.md), [veri](../../teslim-belgeleri/04-veri-modeli.md), [yetki](../../teslim-belgeleri/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

## Sıralı promptlar

Ortak bağlamı ve referans belgelerin kullanılan sürümünü her uygulama kaydına ekle. Aşağıdaki adımları sırayla, her adımın çıktısını inceleyerek uygula.

### P-EV-04.1 — Formu ViewModel ile bağla

```text
TaskViewModel ile add/edit/delete/toggle kişisel işlemlerini bağla. Yeni
görev UUID, personal=true,done=false; edit aynı id ve plan alanlarını korusun.
Başlık trim sonrası 1–500; completed görev edit'i reddedilsin. TaskEditor başlık,
tarih/saat, nullable günlük/haftalık tekrar, alan ve Vazgeç/Ekle/Kaydet sunsun.
Kaydet sonucu true ise kapan; hatada değerleri tut; iptal save çağırmasın.
TaskRules kuralını widget içinde yeniden üretme. AC-EV-04.1/2/4/6.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-04.2 — Liste durumlarını göster

```text
TaskPage ve RecordPage yükleme, boş, hata/retry durumlarını ayırsın.
Bekleyenler tarihe göre (tarihsiz sonda), tamamlananlar completedAt azalan
sıralansın. busy/loaded=false iken yeni yazı açma. Evimiz seçimi kişisel
veriyi gösterip ortakmış gibi sunmasın. Düzenle/Sil menüsü ve silme onayı ver.
Geri alma reddini eylemin yapıldığı sayfada göster, mesajı yeni forma taşıma.
AC-EV-04.3/5 ve AC-EV-06.1. Bu adım gerçek ortak CRUD üretmez.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-04.3 — Görev UI ve domain kontrolü

```text
320 pikselde boş/geçerli form, tamamla ve hata sonrası tekrar kaydı; geri alma reddinin yeni forma taşınmamasını kontrol et. Tamamlanmış görevin edit reddi VM içinde de olsun. İptal/klavye ve sıralamanın hangi kısmında otomatik assertion olmadığını açık yaz; AC-EV-04.4/5/6 için ürün formu testini görev klavye testi diye kullanma.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir.
```

## Kabul kriterleri

| Kimlik | Ölçülebilir koşul | Kontrol / kanıt yolu |
|---|---|---|
| AC-EV-04.1 | Boş başlık kaydedilmez; geçerli kişisel görev oluşturulur. | test/personal_flows_test.dart |
| AC-EV-04.2 | Tamamlanan görev düzenlenemez; izinli geri alma sonrası düzenlenebilir. | test/view_models_test.dart |
| AC-EV-04.3 | Geri alma reddi ve kaydetme hatası kullanıcıya görünür; yeniden deneme mümkündür. | test/personal_flows_test.dart |
| AC-EV-04.4 | Görev formu dar ekranda kullanılabilir; görev klavye/iptal kapsamı otomatik assertion ile ayrıca ayrılır. | T-PF-02 dar ekran; klavye/iptal kaynak ve kullanıcı bildirimi, [ayrıntı](../../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-04.5 | Bekleyen görevler tarih artan/tarihsiz sonda, tamamlananlar completedAt azalan sıralanır. | [Tekil kanıt eşleştirmesi](../../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-04.6 | Görev formunda Vazgeç kaydetme çağırmadan kapanır; görev silme onayı iptali değişiklik yapmaz. | [Tekil kanıt eşleştirmesi](../../teslim-belgeleri/08-izlenebilirlik.md) |

## Kapsam dışı

Ortak görev CRUD ve bütün cihazlar için görsel eşlik.

## Çıktılar

- [lib/features/tasks/presentation/task_page.dart](../../../lib/features/tasks/presentation/task_page.dart)
- [lib/features/tasks/presentation/task_editor.dart](../../../lib/features/tasks/presentation/task_editor.dart)
- [lib/core/presentation/record_page.dart](../../../lib/core/presentation/record_page.dart)

- [lib/features/tasks/application/task_view_model.dart](../../../lib/features/tasks/application/task_view_model.dart)
- [test/personal_flows_test.dart](../../../test/personal_flows_test.dart)
- [test/view_models_test.dart](../../../test/view_models_test.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../../teslim-belgeleri/08-izlenebilirlik.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

EV-02 ve EV-03 üzerine kişisel formu bağla. Boşken Ekle kapalıdır. Kaydetme hatasında yazılan başlık kaybolmaz.

**Bağlam** · K-04-01 · [Ortak kurallar](../Rules/general_rules.md) · [Uygulama sırası](../README.md)

**Özgün girdi** · [DEV-001](../kayitlar/DEV-001-flutter-ilk-aktarim.md) · [DEV-002](../kayitlar/DEV-002-swift-arayuz-uyumu.md) · [DEV-003](../kayitlar/DEV-003-gorev-uyari-akisi.md) · [DEV-004](../kayitlar/DEV-004-canli-swift-karsilastirma.md) · [DEV-005](../kayitlar/DEV-005-kayit-islem-menusu.md) · [DEV-013](../kayitlar/DEV-013-flutter-pdd-tam-denetim.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-04.1 | [task_editor.dart](../../../lib/features/tasks/presentation/task_editor.dart), [task_view_model.dart](../../../lib/features/tasks/application/task_view_model.dart) |
| P-EV-04.2 | [task_page.dart](../../../lib/features/tasks/presentation/task_page.dart), [record_page.dart](../../../lib/core/presentation/record_page.dart) |
| P-EV-04.3 | [personal_flows_test.dart](../../../test/personal_flows_test.dart), [view_models_test.dart](../../../test/view_models_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-001](../../dogrulama/DEV-001.md) · [DEV-002](../../dogrulama/DEV-002.md) · [DEV-003](../../dogrulama/DEV-003.md) · [DEV-004](../../dogrulama/DEV-004.md) · [DEV-005](../../dogrulama/DEV-005.md) · [DEV-013](../../dogrulama/DEV-013.md)


<a id="ev-06"></a>

<!-- Önceki kaynak: docs/prompts/06-gorsel-uyum.md -->

# EV-06 — Swift görünümü ve navigasyon

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Geçerli geliştirme sözleşmesi.

Gerçek geçmiş: DEV-002, DEV-004, DEV-005, DEV-009. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Swift görünümü ve navigasyon için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **DR-06; UR-04, UR-06**. [Ortak bağlam](../Rules/general_rules.md), [mimari](../../teslim-belgeleri/03-teknik-mimari.md), [veri](../../teslim-belgeleri/04-veri-modeli.md), [yetki](../../teslim-belgeleri/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

## Sıralı promptlar

Ortak bağlamı ve referans belgelerin kullanılan sürümünü her uygulama kaydına ekle. Aşağıdaki adımları sırayla, her adımın çıktısını inceleyerek uygula.

### P-EV-06.1 — Ortak stili koru

```text
SwiftStyle/SwiftPalette/GroupedSection/RecordEditorHeader/RecordActions ile
mevcut açık-koyu tema, kart, kapsül düğme, form hiyerarşisi ve kayıt menüsünü
Flutter'da birleştir. Material3 varsayılanına geçme; useMaterial3=false kalsın.
Türkçe locale/delegates, Cupertino alt sekmeleri ve IndexedStack kullan.
İçerik en fazla 760 genişlik; platform font/simgeleri kaynakla uyumlu olsun.
AC-EV-06.1/2/4; source-only görsel incelemeyi piksel kabulü sayma.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-06.2 — Görsel sapmayı kaydet

```text
Bugün/Alışveriş/editör/Hesabım durumlarını 05 ekran sözleşmesine bağla.
İlk iki sekmeye hesap fazında Hesabım üçüncü sekmesi eklenmesini ayrı anlat.
390 genişlik/klavye ve 320 genişlik widget akışlarını ilgili testlerle eşleştir.
Cam/yüzen alt çubuk ve tarih/tekrar seçici farklarını açıkça kaydet. Form,
buton, dialog ve oturum durumunu sırf sayı için yeni ekran sayma.
AC-EV-06.3/4; manuel görsel eşlik halen ayrı kabul olabilir.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

## Kabul kriterleri

| Kimlik | Ölçülebilir koşul | Kontrol / kanıt yolu |
|---|---|---|
| AC-EV-06.1 | Kişisel/ortak görünüm geçişinde kişisel kayıtlar ortak içerikte görünmez. | test/personal_flows_test.dart |
| AC-EV-06.2 | Hesap formu dar ekranda açılır ve sekmeler/form doğrulaması çalışır. | test/account_page_test.dart |
| AC-EV-06.3 | Görsel eşlik yalnız gerçek referans ve cihaz kanıtıyla kabul edilir. | Manuel: docs/teslim-belgeleri/05-ekranlar-ve-akislar.md; tam eşlik bekliyor |
| AC-EV-06.4 | Güncel kabuk Türkçe, Bugün/Alışveriş/Hesabım sekmeleri ve IndexedStack kullanır; aynı kaynağın sekme geçişi ViewModel kayıtlarını sıfırlamaz. | [Tekil kanıt eşleştirmesi](../../teslim-belgeleri/08-izlenebilirlik.md) |

## Kapsam dışı

Yeni ürün tasarımı, otomatik piksel eşliği iddiası ve tamamlanmamış ekranların sayılması.

## Çıktılar

- [lib/app/swift_style.dart](../../../lib/app/swift_style.dart)
- [lib/app/evortak_app.dart](../../../lib/app/evortak_app.dart)
- [lib/features/account/presentation/account_page.dart](../../../lib/features/account/presentation/account_page.dart)

- [test/personal_flows_test.dart](../../../test/personal_flows_test.dart)
- [test/account_page_test.dart](../../../test/account_page_test.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../../teslim-belgeleri/08-izlenebilirlik.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

EV-04 ve EV-05 üzerinde BAGLAM görsel kurallarını kullan. Haricî uygulama gerekmez. Son düzen EV-42…44 ile belirlenir.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](../Rules/general_rules.md) · [Uygulama sırası](../README.md)

**Özgün girdi** · [DEV-002](../kayitlar/DEV-002-swift-arayuz-uyumu.md) · [DEV-004](../kayitlar/DEV-004-canli-swift-karsilastirma.md) · [DEV-005](../kayitlar/DEV-005-kayit-islem-menusu.md) · [DEV-009](../kayitlar/DEV-009-hesap-aktarimi.md) · [DEV-013](../kayitlar/DEV-013-flutter-pdd-tam-denetim.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-06.1 | [swift_style.dart](../../../lib/app/swift_style.dart), [evortak_app.dart](../../../lib/app/evortak_app.dart) |
| P-EV-06.2 | [experience_ui_test.dart](../../../test/experience_ui_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-002](../../dogrulama/DEV-002.md) · [DEV-004](../../dogrulama/DEV-004.md) · [DEV-005](../../dogrulama/DEV-005.md) · [DEV-009](../../dogrulama/DEV-009.md) · [DEV-013](../../dogrulama/DEV-013.md)


<a id="ev-42"></a>

<!-- Önceki kaynak: docs/prompts/42-genel-ui-deneyimi.md -->

# EV-42 — Genel UI ve kullanıcı deneyimi
DEV-044 v1.0 · Koddan önce. Kullanıcı bütün uygulama için sade, kullanıcı odaklı görsel iyileştirme istedi; HTML Evim/Bugün yalnız yardımcı referans. Özgün ders şartları → UR-01…12/DR-01/03/05/06/07/08 → mevcut kararlar esas. Para/üyelik/kalıcılık/izin/şema değişmez; 15 yapı/15 ekran aynı.

- P-EV-42.1: Ortak açık/koyu renk, okunaklı tipografi, daha sakin kart/bölüm/form ve ana/ikincil eylem dili kur. AC-42.1: ortak bileşenler ışık/koyu temada okunur; 320 genişlik/2x metinde eylemler kesilmez. AC-42.2: formların kaydet/iptal, hata/boş/bekleme ve yıkıcı onay davranışları korunur.
- P-EV-42.2: Mevcut Evim ekranını alt menüden erişilebilir yap; hesap ve davet yönlendirmelerini yeni indeksle koru. AC-42.3: Bugün/Alışveriş/Masraflar/Evim/Hesabım sırası, misafir/doğrulanmamış için hesap yönü, doğrulanmış kendi UID evine erişim. AC-42.4: ev/hesap değişiminde eski sayfa görünmez; arşiv/devir/davet/ayrılma kapıları aynıdır; yeni ekran sayılmaz.
- P-EV-42.3: Bugün gerçek kapsam adını, bekleyen/tamamlanan özetini ve görünür Yeni görev eylemini; alışveriş gerçek adetlerini göstersin. AC-42.5: filtrelenmeyen listeye sahte “yalnız bugün” sayımı veya örnek isim/tutar eklenmez; kişisel/ortak seçim korunur. AC-42.6: cihaz hatırlatma durumu gerçek model enabled/permission/ready/error ile güncellenir; izin açma çağrısı yapılmaz.
- P-EV-42.4: Hesap/Evim, masraf ve diğer ayrıntılarda ortak görsel dili uygula; masraf planlama ikincil, gerçek kayıt/ödemeler erişilir kalsın. AC-42.7: isim yanında küçük düzenleme, okunaklı üyeler/rol, Ev arşivleri/bildirim/finans filtreleri erişilir. AC-42.8: masraf tutarları/hesaplama/ödeme/iptal yetkileri, kaydetmeden önizleme ayrımı korunur.
- P-EV-42.5: UI/nav/hesap/ev/görev/alışveriş/finans/bildirim/arşiv/form hedefli regresyonu ve normal imzalı veri koruyan iOS güncellemesi. AC-42.9: ölçülmüş test/analiz/native sonuçları ile ışık/koyu/320/2x görsel kanıt; değişmeyen backend testleri gereksiz koşulmaz. AC-42.10: kaynak-test izi, referans farkı, tek kullanıcı görsel paketi ve açık kabul durumu kaydedilir; onaysız push/sonraki faz yok.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Genel UI ve kullanıcı deneyimi.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-42.1, P-EV-42.2, P-EV-42.3, P-EV-42.4, P-EV-42.5. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-42.1, AC-EV-42.2, AC-EV-42.3, AC-EV-42.4, AC-EV-42.5, AC-EV-42.6, AC-EV-42.7, AC-EV-42.8, AC-EV-42.9, AC-EV-42.10. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-044](../../dogrulama/DEV-044.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-41 sonrası beş sekmeyi Bugün, Alışveriş, Masraflar, Evim, Hesabım sırasıyla bağla. Durum sekme geçişinde korunur.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](../Rules/general_rules.md) · [Uygulama sırası](../README.md)

**Özgün girdi** · [DEV-044](../kayitlar/DEV-044-genel-ui-deneyimi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-42.1 | [swift_style.dart](../../../lib/app/swift_style.dart), [experience_widgets.dart](../../../lib/core/presentation/experience_widgets.dart) |
| P-EV-42.2 | [evortak_app.dart](../../../lib/app/evortak_app.dart) |
| P-EV-42.3 | [task_page.dart](../../../lib/features/tasks/presentation/task_page.dart) |
| P-EV-42.4 | [account_page.dart](../../../lib/features/account/presentation/account_page.dart), [expense_detail_page.dart](../../../lib/features/expenses/presentation/expense_detail_page.dart) |
| P-EV-42.5 | [experience_ui_test.dart](../../../test/experience_ui_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-044](../../dogrulama/DEV-044.md)


## Güncel kullanım / okuma eki · Sıralı uygulama ve sınır kontrolü

**P-EV-42.1**
1. BAGLAM renklerini ortak temada uygula. Açık ve koyu temada başlık, tutar ve hata metni arka plandan ayırt edilsin.
2. Her formda kaydetme ve iptal eylemlerini belirginleştir. 320 px genişlikte 2× yazıyla taşma hatası veya kesilmiş işlem adı olmasın.
3. Uzun başlık ve klavye açıkken son alana ve kaydetmeye kaydırarak eriş. İptal sıfır yazma üretsin.
4. Bekleyen işlemde çift dokunma ikinci yazı üretmesin. Ret halinde girişler korunsun. Yıkıcı işlem açık onay olmadan başlamasın.

Tema değişikliğinde rol kapılarını kaldırma. Ana listede sahte sayaç veya örnek tutar gösterme.
