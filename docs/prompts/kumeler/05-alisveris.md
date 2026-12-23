# EV-05 — Kişisel alışveriş

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Mevcut kod/kayıttan geriye dönük uzlaştırıldı; bu metinlerin geçmişte çalıştırıldığı iddia edilmez.

Gerçek geçmiş: DEV-001, DEV-002, DEV-004, DEV-005. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Kişisel alışveriş için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **UR-06; K-06-01/02/04 kişisel alt kapsam; DR-06**. [Ortak bağlam](README.md), [mimari](../../03-teknik-mimari.md), [veri](../../04-veri-modeli.md), [yetki](../../06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

## Sıralı promptlar

Ortak bağlamı ve referans belgelerin kullanılan sürümünü her uygulama kaydına ekle. Aşağıdaki adımları sırayla, her adımın çıktısını inceleyerek uygula.

### P-EV-05.1 — Ürün işlemlerini bağla

```text
ShoppingItem id/name/quantity/purchased final alanlarını ve JSON dönüşümünü
kur. ShoppingViewModel ad trim 1–500, miktar trim 1–200 UTF-16 sınırını denetlesin.
Yeni kayıtta UUID ve purchased=false; edit id ve purchased korusun, eksik id
hata olsun. Silme yalnız ilgili id; save başarısızsa eski görünüm kalsın.
İsim/miktar boşsa backend/dosya yazma. AC-EV-05.4/5.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-05.2 — Alındı ve yine lazım akışını koru

```text
ShoppingPage Alınacaklar ve Daha önce alınanlar gruplarını göstersin.
Alındı/İşareti geri al/Yine lazım aynı id ve miktarı korusun, kopya üretmesin.
ShoppingEditor ad+miktar(başlangıç 1 adet) ve iptal/kaydet sunsun; klavyede sheet
genişlesin; save hatasında kapanmasın. Silme onayı; Evimiz'de ortak altyapı
yoksa kişisel ürünü gösterme, ortak yazmayı açma. AC-EV-05.1/2/3/5.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-05.3 — Alışveriş kabulü

```text
Boş/201 birim miktar reddi, yazma hatasında önceki purchased korunması, alındı/yine lazım kimlik ve miktarı, klavyede form genişlemesi ve iptali kontrol et. Edit/delete yollarını kaynak ve kişisel kullanıcı kabulüyle ayrı bağla; mevcut testte assertion yoksa otomatik geçti deme. AC-EV-05.1…5.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir.
```

## Kabul kriterleri

| Kimlik | Ölçülebilir koşul | Kontrol / kanıt yolu |
|---|---|---|
| AC-EV-05.1 | Alındı/yine lazım geçişi kimlik ve miktarı korur. | test/view_models_test.dart |
| AC-EV-05.2 | Klavye açıkken ürün formu genişler; iptal kayıt oluşturmaz. | test/personal_flows_test.dart |
| AC-EV-05.3 | Kişisel ürünler ortak sekmede gösterilmez. | test/personal_flows_test.dart |
| AC-EV-05.4 | Boş veya 200 UTF-16 birimini aşan miktar yazılmaz; alındı kaydının save hatasında önceki purchased korunur. | [Tekil kanıt eşleştirmesi](../../PDD-ESLESTIRME.md) |
| AC-EV-05.5 | Ürün edit aynı kimlik/purchased bilgisini korur; silme onayı seçili kaydı kaldırır ve iptal dokunmaz. | [Tekil kanıt eşleştirmesi](../../PDD-ESLESTIRME.md) |

## Kapsam dışı

Ev alışveriş listesi, üstlenen kimliği ve online CRUD.

## Çıktılar

- [lib/features/shopping/domain/shopping_item.dart](../../../lib/features/shopping/domain/shopping_item.dart)
- [lib/features/shopping/application/shopping_view_model.dart](../../../lib/features/shopping/application/shopping_view_model.dart)
- [lib/features/shopping/presentation/shopping_page.dart](../../../lib/features/shopping/presentation/shopping_page.dart)

- [test/view_models_test.dart](../../../test/view_models_test.dart)
- [test/personal_flows_test.dart](../../../test/personal_flows_test.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../../PDD-ESLESTIRME.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi. Bu metinler geriye dönük hazırlanmıştır; gerçek eski DEV kayıtlarının yerine geçmez.
