# EV-04 — Kişisel görev ekranı ve editörü

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Mevcut kod/kayıttan geriye dönük uzlaştırıldı; bu metinlerin geçmişte çalıştırıldığı iddia edilmez.

Gerçek geçmiş: DEV-001, DEV-002, DEV-003, DEV-004, DEV-005. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Kişisel görev ekranı ve editörü için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **UR-04, UR-05; K-04-01, K-05-03; DR-06**. [Ortak bağlam](README.md), [mimari](../../03-teknik-mimari.md), [veri](../../04-veri-modeli.md), [yetki](../../06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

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
| AC-EV-04.4 | Görev formu dar ekranda kullanılabilir; görev klavye/iptal kapsamı otomatik assertion ile ayrıca ayrılır. | T-PF-02 dar ekran; klavye/iptal kaynak ve kullanıcı bildirimi, [ayrıntı](../../PDD-ESLESTIRME.md) |
| AC-EV-04.5 | Bekleyen görevler tarih artan/tarihsiz sonda, tamamlananlar completedAt azalan sıralanır. | [Tekil kanıt eşleştirmesi](../../PDD-ESLESTIRME.md) |
| AC-EV-04.6 | Görev formunda Vazgeç kaydetme çağırmadan kapanır; görev silme onayı iptali değişiklik yapmaz. | [Tekil kanıt eşleştirmesi](../../PDD-ESLESTIRME.md) |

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

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../../PDD-ESLESTIRME.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi. Bu metinler geriye dönük hazırlanmıştır; gerçek eski DEV kayıtlarının yerine geçmez.
