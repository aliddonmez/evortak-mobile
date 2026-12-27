# EV-01 — Mimari ve başlangıç

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Mevcut kod/kayıttan geriye dönük uzlaştırıldı; bu metinlerin geçmişte çalıştırıldığı iddia edilmez.

Gerçek geçmiş: DEV-001, DEV-008, DEV-009. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Mimari ve başlangıç için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **DR-01, DR-06, DR-07**. [Ortak bağlam](kayitlar/KUME-DIZINI-onceki.md), [mimari](../onceki-belgeler/03-teknik-mimari.md), [veri](../onceki-belgeler/04-veri-modeli.md), [yetki](../onceki-belgeler/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

## Sıralı promptlar

Ortak bağlamı ve referans belgelerin kullanılan sürümünü her uygulama kaydına ekle. Aşağıdaki adımları sırayla, her adımın çıktısını inceleyerek uygula.

### P-EV-01.1 — Bağımlılıkları bağla

```text
EV-00'daki app/core/features düzeninde somut bağımlılıkları main/_Bootstrap
üzerinden bağla. İlk kişisel fazda Task/ShoppingViewModel'e RecordRepository
ver; hesap fazında AccountViewModel ve LocalPersonalModels fabrikasını ekle.
Widget'ta JSON/Firebase yolu seçme; kişisel kaynaklar PersonalWorkspace'te
seçilsin. Auth arayüzünü gerçek Firebase adaptöründen ayır. Bu adım mimariyi
kurar; modeller EV-02, dosya deposu EV-03, Firebase hazır olma EV-07 ile gelir.
Çıktı: main.dart, personal_workspace.dart, evortak_app.dart. AC-EV-01.3.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-01.2 — Başlangıç durumlarını ayır

```text
EV-07 sonrasında FirebaseStartup sunumunu main'e bağla. initialize callback'i
beklerken listeleri gösterme; başarıda builder(true), hata durumunda yeniden
dene veya kişisel devam sun. Kişisel devam builder(false) ile
UnavailableAuthRepository seçsin. SDK hatasını dosya okuma hatası gibi sunma.
Application support kökü açılamazsa ayrı retry sun; veriyi silme. Builder
sunumu SDK ayrıntısı bilmesin. AC-EV-01.1/2; kök dizin hata akışının ayrıca
kaynak incelemesi olduğunu, başlangıç widget testinin bunu kapsamadığını yaz.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

## Kabul kriterleri

| Kimlik | Ölçülebilir koşul | Kontrol / kanıt yolu |
|---|---|---|
| AC-EV-01.1 | SDK beklenirken kişisel listeler henüz açılmaz; başarıda uygulama açılır. | test/firebase_startup_test.dart |
| AC-EV-01.2 | Başlangıç hatasında yeniden deneme sunulur; kişisel devam Auth oturumu açmaz. | test/firebase_startup_test.dart |
| AC-EV-01.3 | View dosyaları somut veri kaynağını seçmez; bağımlılıklar başlangıçta bağlanır. | İnceleme: lib/main.dart, lib/app/personal_workspace.dart |

## Kapsam dışı

Yeni mimari paketi, Android kurulumu ve ortak backend.

## Çıktılar

- [lib/main.dart](../../lib/main.dart)
- [lib/app/firebase_startup.dart](../../lib/app/firebase_startup.dart)
- [lib/core/data/firebase_runtime.dart](../../lib/core/data/firebase_runtime.dart)
- [lib/app/evortak_app.dart](../../lib/app/evortak_app.dart)

- [test/firebase_startup_test.dart](../../test/firebase_startup_test.dart)
- [test/personal_flows_test.dart](../../test/personal_flows_test.dart)
- [lib/app/personal_workspace.dart](../../lib/app/personal_workspace.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../onceki-belgeler/PDD-ESLESTIRME.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi. Bu metinler geriye dönük hazırlanmıştır; gerçek eski DEV kayıtlarının yerine geçmez.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

EV-00 sonrasında portları tanımla. Modeller oluşunca bağla. P-EV-01.2 için EV-07 kurulmasını bekle. SDK hatasında kişisel devam ayrı bir seçimdir.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-001](kayitlar/DEV-001-flutter-ilk-aktarim.md) · [DEV-008](kayitlar/DEV-008-firebase-baslangic.md) · [DEV-009](kayitlar/DEV-009-hesap-aktarimi.md) · [DEV-013](kayitlar/DEV-013-flutter-pdd-tam-denetim.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-01.1 | [main.dart](../../lib/main.dart), [personal_workspace.dart](../../lib/app/personal_workspace.dart) |
| P-EV-01.2 | [firebase_startup.dart](../../lib/app/firebase_startup.dart), [firebase_runtime.dart](../../lib/core/data/firebase_runtime.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-001](../dogrulama/DEV-001.md) · [DEV-008](../dogrulama/DEV-008.md) · [DEV-009](../dogrulama/DEV-009.md) · [DEV-013](../dogrulama/DEV-013.md)
