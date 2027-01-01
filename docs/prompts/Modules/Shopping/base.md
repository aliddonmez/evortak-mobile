# Alışveriş

<a id="ev-05"></a>

<!-- Önceki kaynak: docs/prompts/05-alisveris.md -->

# EV-05 — Kişisel alışveriş

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Geçerli geliştirme sözleşmesi.

Gerçek geçmiş: DEV-001, DEV-002, DEV-004, DEV-005. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Kişisel alışveriş için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **UR-06; K-06-01/02/04 kişisel alt kapsam; DR-06**. [Ortak bağlam](../../Rules/general_rules.md), [mimari](../../../teslim-belgeleri/03-teknik-mimari.md), [veri](../../../teslim-belgeleri/04-veri-modeli.md), [yetki](../../../teslim-belgeleri/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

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
| AC-EV-05.4 | Boş veya 200 UTF-16 birimini aşan miktar yazılmaz; alındı kaydının save hatasında önceki purchased korunur. | [Tekil kanıt eşleştirmesi](../../../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-05.5 | Ürün edit aynı kimlik/purchased bilgisini korur; silme onayı seçili kaydı kaldırır ve iptal dokunmaz. | [Tekil kanıt eşleştirmesi](../../../teslim-belgeleri/08-izlenebilirlik.md) |

## Kapsam dışı

Ev alışveriş listesi, üstlenen kimliği ve online CRUD.

## Çıktılar

- [lib/features/shopping/domain/shopping_item.dart](../../../../lib/features/shopping/domain/shopping_item.dart)
- [lib/features/shopping/application/shopping_view_model.dart](../../../../lib/features/shopping/application/shopping_view_model.dart)
- [lib/features/shopping/presentation/shopping_page.dart](../../../../lib/features/shopping/presentation/shopping_page.dart)

- [test/view_models_test.dart](../../../../test/view_models_test.dart)
- [test/personal_flows_test.dart](../../../../test/personal_flows_test.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../../../teslim-belgeleri/08-izlenebilirlik.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

EV-02 ve EV-03 üzerine ürün formunu bağla. Yine lazım aynı kimliği ve miktarı korur.

**Bağlam** · K-06-01 · K-06-02 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-001](../../kayitlar/DEV-001-flutter-ilk-aktarim.md) · [DEV-005](../../kayitlar/DEV-005-kayit-islem-menusu.md) · [DEV-013](../../kayitlar/DEV-013-flutter-pdd-tam-denetim.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-05.1 | [shopping_view_model.dart](../../../../lib/features/shopping/application/shopping_view_model.dart), [shopping_page.dart](../../../../lib/features/shopping/presentation/shopping_page.dart) |
| P-EV-05.2 | [shopping_rules.dart](../../../../lib/features/shopping/domain/shopping_rules.dart), [shopping_view_model.dart](../../../../lib/features/shopping/application/shopping_view_model.dart) |
| P-EV-05.3 | [personal_flows_test.dart](../../../../test/personal_flows_test.dart), [view_models_test.dart](../../../../test/view_models_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-001](../../../dogrulama/DEV-001.md) · [DEV-005](../../../dogrulama/DEV-005.md) · [DEV-013](../../../dogrulama/DEV-013.md)


<a id="ev-17"></a>

<!-- Önceki kaynak: docs/prompts/17-ortak-alisveris.md -->

# EV-17 — Ortak alışveriş

21 Aralık 2026 · v1.0 · Koddan önce hazırlanmış yeni Flutter sözleşmesi.
UR-04/06/12; KD-01/05/11/12; EV-13 salt okunur Swift referansı.

## Amaç / bağlam
Evimiz alışverişini güncel doğrulanmış ev üyeleri arasında paylaş. Bana özel JSON ve eski guest/UID kayıtlarını aynen koru. Yeni ortak ürünler yalnız seçili evde doğar; otomatik göç yok. Görev/atama/dönüşüm ayrı sonraki dilimdir.

## Sıralı küçük promptlar — fiilen uygulanacak metin

### P-EV-17.1 — Paket ve revision
ShoppingItem için SDK bağımsız ortak paket oluştur: benzersiz güvenli ID, temiz 1–500 ad/1–200 miktar, bool purchased; state schemaVersion=1/revision>=1. Her değişiklik state revision+1 ve yalnız değişen belgelerin _revision alanını aynı pakette günceller; silme aynı state geçişine bağlıdır. Bozuk snapshot boş başarıya dönüşmez. AC-EV-17.1/2.

### P-EV-17.2 — Firestore adaptörü ve yetki
households/{home}/shopping/{id}, rezerv _state; gerçek zamanlı tek koleksiyon snapshot'ı metadata ile tutarlı okunur. Batch online/offline sıraya girebilir; stale revision paketinin tamamı rules tarafından reddedilir, otomatik eski veriyi yeniden yazma yok. Verified current member şartı her read/write için backend'dedir; şema/alan tipleri/revision/state silme reddi doğrulanır. Context UID ve yalnız Flutter projesine bağlıdır. AC-EV-17.2/3/4.

### P-EV-17.3 — ViewModel ve kaynak yaşam döngüsü
RecordRepository canlı feed uzantısı ile cache/pending/ack/error ayrımını VM'ye taşı. Yerel repository davranışını koru. UID/home/verification değişince eski model ve listener bırakılır, geç sonuçlar yeni alanı etkilemez. Kuyruk sunucuda onaylandı diye gösterilmez; bekleyen pakette ikinci yazı engellenir. Red halinde otomatik retry yok; güncel feed ve anlaşılır hata. AC-EV-17.3/5.

### P-EV-17.4 — Mevcut alışveriş görünümü
Swift görünümünü koruyarak Bana özel/Evimiz gerçek model seçsin. Guest/doğrulanmamış/evsiz/loading/error için açık kapı ve yenileme; kişisel alana dönüş erişilebilir. Ortak editor alanı Evimiz, ürün ekle/düzenle/alındı/yine lazım/sil onayı var. Cache ve bekleyen onay görünür; alan değişiminde açık editor başka eve yazamaz. AC-EV-17.5/6.

### P-EV-17.5 — Kanıt ve kabul
Saf paket, canlı VM ack/ret/cache/late-dispose ve workspace UID/home değişimi, widget kişisel/ortak seçimi; demo rules tüm izin/ret/yarım paket/stale revision/iki hesap yarışı kontrolü. Analyze/full suite, normal imzalı iOS build; gerçek kişisel kayıtlar korunur. Yayın için yalnız yetkili Flutter backend kullanılır; gerçek hesap/ev silme testi yapılmaz. Sonuçlara çalıştırılmayan adımı geçti yazma. AC-EV-17.1…6.

## Ölçülebilir kabul

| AC | Sonuç |
|---|---|
| AC-EV-17.1 | Yeni/düzenleme/toggle/silme aynı ID ve diğer kayıtları korur; hatalı/çift ID/bozuk paket reddedilir |
| AC-EV-17.2 | State+1 / item revision ve atomiklik zorunlu; eksik state, eski revision, bilinmeyen alan ve state delete ret |
| AC-EV-17.3 | Cache, pending ve server ack ayrıdır; red görünür ve ikinci kör yazı yok |
| AC-EV-17.4 | İki güncel üye CRUD yapar; yabancı/unverified/ayrılan/kapalı ev ve kişisel yol erişimi ret |
| AC-EV-17.5 | UID/home değişimi eski ortak listeyi temizler; kişisel JSON paylaşılmaz/değişmez; geç cevap görünümü geri getirmez |
| AC-EV-17.6 | Mevcut tasarımda Evimiz CRUD, onay iptali, gate/retry ve durum metni işlevsel; canlı iki hesap kabulü ayrıca kaydedilir |

## Çıktılar / kapsam dışı
lib/features/shopping/domain/shared_shopping.dart; shopping/data adaptörü; core repository/VM feed; app shared workspace/bağlantı; shopping UI ve SwiftStyle RecordEditorHeader için geriye uyumlu cancelLabel (pending=Kapat); firebase/firestore.rules; test/shared_shopping_test.dart ve demo harness; güncel modül/veri/yetki/eşleştirme/sonuç.
Görev paylaşımı, sorumlu/üstlenme, push, finans, Android Firebase, kişisel bulut eşitleme ve Swift değişikliği kapsam dışıdır. Offline yeni ev oluşturma yok. Cache authorization yerine geçmez; offline gönderinin sonucu sunucuda belli olur.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-17.1, AC-EV-17.2, AC-EV-17.3, AC-EV-17.4, AC-EV-17.5, AC-EV-17.6. Yazım varyantları kaynak/test izinde eşleştirilir.

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-05 ve EV-16 sonrası ortak ürün yazısını durum revizyonuna bağla. Eksik veya eski revizyonda paketin tamamını reddet.

**Bağlam** · K-03-01 · K-03-02 · K-06-01 · K-06-02 · K-06-04 · K-12-01 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-019](../../kayitlar/DEV-019-ortak-alisveris.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-17.1 | [shared_shopping.dart](../../../../lib/features/shopping/domain/shared_shopping.dart) |
| P-EV-17.2 | [firestore_shopping_repository.dart](../../../../lib/features/shopping/data/firestore_shopping_repository.dart), [firestore.rules 984](../../../../firebase/firestore.rules#L984) |
| P-EV-17.3 | [record_view_model.dart](../../../../lib/core/application/record_view_model.dart), [shared_shopping_workspace.dart](../../../../lib/app/shared_shopping_workspace.dart) |
| P-EV-17.4 | [shopping_page.dart](../../../../lib/features/shopping/presentation/shopping_page.dart) |
| P-EV-17.5 | [shared_shopping_test.dart](../../../../test/shared_shopping_test.dart), [check_shopping_rules.py](../../../../tool/check_shopping_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-019](../../../dogrulama/DEV-019.md)
