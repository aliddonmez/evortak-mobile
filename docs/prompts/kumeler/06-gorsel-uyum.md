# EV-06 — Swift görünümü ve navigasyon

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Mevcut kod/kayıttan geriye dönük uzlaştırıldı; bu metinlerin geçmişte çalıştırıldığı iddia edilmez.

Gerçek geçmiş: DEV-002, DEV-004, DEV-005, DEV-009. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Swift görünümü ve navigasyon için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **DR-06; UR-04, UR-06**. [Ortak bağlam](README.md), [mimari](../../03-teknik-mimari.md), [veri](../../04-veri-modeli.md), [yetki](../../06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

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
| AC-EV-06.3 | Görsel eşlik yalnız gerçek referans ve cihaz kanıtıyla kabul edilir. | Manuel: docs/05-ekranlar-ve-akislar.md; tam eşlik bekliyor |
| AC-EV-06.4 | Güncel kabuk Türkçe, Bugün/Alışveriş/Hesabım sekmeleri ve IndexedStack kullanır; aynı kaynağın sekme geçişi ViewModel kayıtlarını sıfırlamaz. | [Tekil kanıt eşleştirmesi](../../PDD-ESLESTIRME.md) |

## Kapsam dışı

Yeni ürün tasarımı, otomatik piksel eşliği iddiası ve tamamlanmamış ekranların sayılması.

## Çıktılar

- [lib/app/swift_style.dart](../../../lib/app/swift_style.dart)
- [lib/app/evortak_app.dart](../../../lib/app/evortak_app.dart)
- [lib/features/account/presentation/account_page.dart](../../../lib/features/account/presentation/account_page.dart)

- [test/personal_flows_test.dart](../../../test/personal_flows_test.dart)
- [test/account_page_test.dart](../../../test/account_page_test.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../../PDD-ESLESTIRME.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi. Bu metinler geriye dönük hazırlanmıştır; gerçek eski DEV kayıtlarının yerine geçmez.
