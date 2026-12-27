# EV-03 — Yerel kalıcılık ve kaynak izolasyonu

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Mevcut kod/kayıttan geriye dönük uzlaştırıldı; bu metinlerin geçmişte çalıştırıldığı iddia edilmez.

Gerçek geçmiş: DEV-001, DEV-003, DEV-009. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Yerel kalıcılık ve kaynak izolasyonu için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **UR-01, UR-04, UR-06; K-01-04; DR-06**. [Ortak bağlam](BAGLAM.md), [mimari](../teslim-belgeleri/03-teknik-mimari.md), [veri](../teslim-belgeleri/04-veri-modeli.md), [yetki](../teslim-belgeleri/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

## Sıralı promptlar

Ortak bağlamı ve referans belgelerin kullanılan sürümünü her uygulama kaydına ekle. Aşağıdaki adımları sırayla, her adımın çıktısını inceleyerek uygula.

### P-EV-03.1 — Dosya sözleşmesini uygula

```text
RecordRepository<T> Future<List<T>> load / Future<void> save sözleşmesini
JsonFileRepository<T> ile uygula. JSON {version:1,records:[...]}; her kayıt Map
ve decode/encode callback'iyle dönüşsün. Ana dosya varsa onu oku; yoksa .bak;
ikisi de yoksa ilk açılış boş. Bozuk mevcut ana dosyada sessiz yedeğe geçme.
.tmp flush → eski ana .bak → .tmp ana sırası ile kaydet; son rename hatasında
eskiyi geri getir. Başarılı commit sonrası yedek temizlik hatası false failure
olmasın. RecordViewModel loaded/busy/error yönetsin; save bitmeden _records
atama. Read hatasında yazma kapansın, eski liste/dosya korunsun.
AC-EV-03.1/2/3/6; bu tek cihaz repository'sidir.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-03.2 — Kişisel kaynakları ayır

```text
LocalPersonalModels root/guest ve root/accounts/<base64url UID> altında
tasks-v1.json,shopping-v1.json kaynaklarını seçsin. Kodlama şifreleme değildir.
PersonalWorkspace hesap hazır değilse modelleri gizlesin; kimlik değişince
iki ViewModel'i birlikte değiştirip eskiyi dispose etsin. Eski async yükleme
B'nin seçimini geri çevirmesin; başlamış eski yazı eski yolda kalsın.
SessionApp UID key'iyle açık form/Navigator'ı değiştirip alt sekmeyi korusun.
Guest verisini hesaba/eve taşıma. AC-EV-03.4/5/7.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-03.3 — Kalıcılık ve kapsam testleri

```text
Gerçek geçici dosyayla yeniden açılış, bozuk arşiv, desteklenmeyen sürüm ve ana yokken .bak kurtarmayı kontrol et. MemoryRepository hata enjeksiyonuyla görünür kayıt korunmasını doğrula. Fake Auth altında gerçek guest/A/B yollarını ve açık editörün hesap değişiminde kapanmasını sınayarak AC-EV-03.1…7 sonuçlarını ayrı kaydet. Gerçek kullanıcı dosyasını silme veya test fixture yapma.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir.
```

## Kabul kriterleri

| Kimlik | Ölçülebilir koşul | Kontrol / kanıt yolu |
|---|---|---|
| AC-EV-03.1 | Dosyaya kaydedilen kayıt yeni repository örneğiyle yeniden okunabilir. | test/local_repository_test.dart |
| AC-EV-03.2 | Bozuk veri ve desteklenmeyen sürüm hata verir; ana dosya yokken geçerli yedek okunabilir. | test/local_repository_test.dart |
| AC-EV-03.3 | Yazma başarısızsa ViewModel kayıt ve tamamlanma durumunu değiştirmez. | test/view_models_test.dart |
| AC-EV-03.4 | Gerçek dosyalarda guest, A, B ayrıdır; çıkış guest verisini geri açar. | [Tekil kanıt eşleştirmesi](../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-03.5 | Hesap değişiminde açık eski form yeni hesaba kayıt yazamaz. | [Tekil kanıt eşleştirmesi](../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-03.6 | Bozuk arşivde loaded=false olur, yeni save reddedilir ve bozuk ana dosyanın baytları değişmez. | [Tekil kanıt eşleştirmesi](../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-03.7 | A kaynağının gecikmiş okuması B seçimini geri getirmez; session stream hatasında modeller gizlenir. | [Tekil kanıt eşleştirmesi](../teslim-belgeleri/08-izlenebilirlik.md) |

## Kapsam dışı

Bulut eşitleme, cihaz dosyası şifrelemesi, Firestore güvenlik kuralları.

## Çıktılar

- [lib/core/data/json_file_repository.dart](../../lib/core/data/json_file_repository.dart)
- [lib/core/data/record_repository.dart](../../lib/core/data/record_repository.dart)
- [lib/core/application/record_view_model.dart](../../lib/core/application/record_view_model.dart)
- [lib/app/personal_workspace.dart](../../lib/app/personal_workspace.dart)
- [lib/app/session_app.dart](../../lib/app/session_app.dart)

- [test/local_repository_test.dart](../../test/local_repository_test.dart)
- [test/view_models_test.dart](../../test/view_models_test.dart)
- [test/personal_workspace_test.dart](../../test/personal_workspace_test.dart)
- [test/account_page_test.dart](../../test/account_page_test.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../teslim-belgeleri/08-izlenebilirlik.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi. Bu metinler geriye dönük hazırlanmıştır; gerçek eski DEV kayıtlarının yerine geçmez.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

EV-02 modellerini misafir ve UID dizinlerinde ayır. Bozuk dosya boş listeyle ezilmez. Hesap değişimini EV-08 ile tekrar denetle.

**Bağlam** · K-01-03 · K-01-04 · K-03-02 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-001](kayitlar/DEV-001-flutter-ilk-aktarim.md) · [DEV-009](kayitlar/DEV-009-hesap-aktarimi.md) · [DEV-013](kayitlar/DEV-013-flutter-pdd-tam-denetim.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-03.1 | [json_file_repository.dart](../../lib/core/data/json_file_repository.dart) |
| P-EV-03.2 | [personal_workspace.dart](../../lib/app/personal_workspace.dart) |
| P-EV-03.3 | [local_repository_test.dart](../../test/local_repository_test.dart), [personal_workspace_test.dart](../../test/personal_workspace_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-001](../dogrulama/DEV-001.md) · [DEV-009](../dogrulama/DEV-009.md) · [DEV-013](../dogrulama/DEV-013.md)
