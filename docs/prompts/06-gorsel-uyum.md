# EV-06 — Swift görünümü ve navigasyon

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Mevcut kod/kayıttan geriye dönük uzlaştırıldı; bu metinlerin geçmişte çalıştırıldığı iddia edilmez.

Gerçek geçmiş: DEV-002, DEV-004, DEV-005, DEV-009. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Swift görünümü ve navigasyon için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **DR-06; UR-04, UR-06**. [Ortak bağlam](BAGLAM.md), [mimari](../teslim-belgeleri/03-teknik-mimari.md), [veri](../teslim-belgeleri/04-veri-modeli.md), [yetki](../teslim-belgeleri/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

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
| AC-EV-06.4 | Güncel kabuk Türkçe, Bugün/Alışveriş/Hesabım sekmeleri ve IndexedStack kullanır; aynı kaynağın sekme geçişi ViewModel kayıtlarını sıfırlamaz. | [Tekil kanıt eşleştirmesi](../teslim-belgeleri/08-izlenebilirlik.md) |

## Kapsam dışı

Yeni ürün tasarımı, otomatik piksel eşliği iddiası ve tamamlanmamış ekranların sayılması.

## Çıktılar

- [lib/app/swift_style.dart](../../lib/app/swift_style.dart)
- [lib/app/evortak_app.dart](../../lib/app/evortak_app.dart)
- [lib/features/account/presentation/account_page.dart](../../lib/features/account/presentation/account_page.dart)

- [test/personal_flows_test.dart](../../test/personal_flows_test.dart)
- [test/account_page_test.dart](../../test/account_page_test.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../teslim-belgeleri/08-izlenebilirlik.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi. Bu metinler geriye dönük hazırlanmıştır; gerçek eski DEV kayıtlarının yerine geçmez.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

EV-04 ve EV-05 üzerinde BAGLAM görsel kurallarını kullan. Haricî uygulama gerekmez. Son düzen EV-42…44 ile belirlenir.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-002](kayitlar/DEV-002-swift-arayuz-uyumu.md) · [DEV-004](kayitlar/DEV-004-canli-swift-karsilastirma.md) · [DEV-005](kayitlar/DEV-005-kayit-islem-menusu.md) · [DEV-009](kayitlar/DEV-009-hesap-aktarimi.md) · [DEV-013](kayitlar/DEV-013-flutter-pdd-tam-denetim.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-06.1 | [swift_style.dart](../../lib/app/swift_style.dart), [evortak_app.dart](../../lib/app/evortak_app.dart) |
| P-EV-06.2 | [experience_ui_test.dart](../../test/experience_ui_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-002](../dogrulama/DEV-002.md) · [DEV-004](../dogrulama/DEV-004.md) · [DEV-005](../dogrulama/DEV-005.md) · [DEV-009](../dogrulama/DEV-009.md) · [DEV-013](../dogrulama/DEV-013.md)
