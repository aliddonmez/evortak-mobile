# EV-04 — Kişisel görev ekranı ve editörü

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Mevcut kod/kayıttan geriye dönük uzlaştırıldı; bu metinlerin geçmişte çalıştırıldığı iddia edilmez.

Gerçek geçmiş: DEV-001, DEV-002, DEV-003, DEV-004, DEV-005. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Kişisel görev ekranı ve editörü için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **UR-04, UR-05; K-04-01, K-05-03; DR-06**. [Ortak bağlam](kayitlar/KUME-DIZINI-onceki.md), [mimari](../onceki-belgeler/03-teknik-mimari.md), [veri](../onceki-belgeler/04-veri-modeli.md), [yetki](../onceki-belgeler/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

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
| AC-EV-04.4 | Görev formu dar ekranda kullanılabilir; görev klavye/iptal kapsamı otomatik assertion ile ayrıca ayrılır. | T-PF-02 dar ekran; klavye/iptal kaynak ve kullanıcı bildirimi, [ayrıntı](../onceki-belgeler/PDD-ESLESTIRME.md) |
| AC-EV-04.5 | Bekleyen görevler tarih artan/tarihsiz sonda, tamamlananlar completedAt azalan sıralanır. | [Tekil kanıt eşleştirmesi](../onceki-belgeler/PDD-ESLESTIRME.md) |
| AC-EV-04.6 | Görev formunda Vazgeç kaydetme çağırmadan kapanır; görev silme onayı iptali değişiklik yapmaz. | [Tekil kanıt eşleştirmesi](../onceki-belgeler/PDD-ESLESTIRME.md) |

## Kapsam dışı

Ortak görev CRUD ve bütün cihazlar için görsel eşlik.

## Çıktılar

- [lib/features/tasks/presentation/task_page.dart](../../lib/features/tasks/presentation/task_page.dart)
- [lib/features/tasks/presentation/task_editor.dart](../../lib/features/tasks/presentation/task_editor.dart)
- [lib/core/presentation/record_page.dart](../../lib/core/presentation/record_page.dart)

- [lib/features/tasks/application/task_view_model.dart](../../lib/features/tasks/application/task_view_model.dart)
- [test/personal_flows_test.dart](../../test/personal_flows_test.dart)
- [test/view_models_test.dart](../../test/view_models_test.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../onceki-belgeler/PDD-ESLESTIRME.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi. Bu metinler geriye dönük hazırlanmıştır; gerçek eski DEV kayıtlarının yerine geçmez.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

EV-02 ve EV-03 üzerine kişisel formu bağla. Boşken Ekle kapalıdır. Kaydetme hatasında yazılan başlık kaybolmaz.

**Bağlam** · K-04-01 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-001](kayitlar/DEV-001-flutter-ilk-aktarim.md) · [DEV-002](kayitlar/DEV-002-swift-arayuz-uyumu.md) · [DEV-003](kayitlar/DEV-003-gorev-uyari-akisi.md) · [DEV-004](kayitlar/DEV-004-canli-swift-karsilastirma.md) · [DEV-005](kayitlar/DEV-005-kayit-islem-menusu.md) · [DEV-013](kayitlar/DEV-013-flutter-pdd-tam-denetim.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-04.1 | [task_editor.dart](../../lib/features/tasks/presentation/task_editor.dart), [task_view_model.dart](../../lib/features/tasks/application/task_view_model.dart) |
| P-EV-04.2 | [task_page.dart](../../lib/features/tasks/presentation/task_page.dart), [record_page.dart](../../lib/core/presentation/record_page.dart) |
| P-EV-04.3 | [personal_flows_test.dart](../../test/personal_flows_test.dart), [view_models_test.dart](../../test/view_models_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-001](../dogrulama/DEV-001.md) · [DEV-002](../dogrulama/DEV-002.md) · [DEV-003](../dogrulama/DEV-003.md) · [DEV-004](../dogrulama/DEV-004.md) · [DEV-005](../dogrulama/DEV-005.md) · [DEV-013](../dogrulama/DEV-013.md)
