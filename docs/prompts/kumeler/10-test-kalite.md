# EV-10 — Test, kanıt ve izlenebilirlik

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Mevcut kod/kayıttan geriye dönük uzlaştırıldı; bu metinlerin geçmişte çalıştırıldığı iddia edilmez.

Gerçek geçmiş: DEV-001…009 geçmiş kanıtları. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Test, kanıt ve izlenebilirlik için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **DR-06, DR-07, DR-08; ilgili UR/K**. [Ortak bağlam](README.md), [mimari](../../03-teknik-mimari.md), [veri](../../04-veri-modeli.md), [yetki](../../06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

## Sıralı promptlar

Ortak bağlamı ve referans belgelerin kullanılan sürümünü her uygulama kaydına ekle. Aşağıdaki adımları sırayla, her adımın çıktısını inceleyerek uygula.

### P-EV-10.1 — Riske göre test seç

```text
AC'leri birim/widget/gerçek dosya/kaynak incelemesi/native/manuel/backend
olarak ayır. TaskRules, dosya hatası/yedek, VM, form/iptal, başlangıç ve hesap
izolasyonu için mevcut gerçek test adlarını ve assertion kapsamını eşleştir.
Fake Auth ile gerçek SDK/posta, yerel dosya ile sunucu rules kanıtını karıştırma.
Test olmayan kriteri passed yapma. AC-EV-10.1; 52 test envanteri kanıt değildir.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-10.2 — Kanıtı kaydet

```text
Değişiklik riskine göre analyze/test ve gerekliyse normal imzalı iOS kontrolü
çalıştır. Komut/tarih/ortam/gerçek sonucu DEV doğrulamasına kaydet; belge-only
işte link/kimlik/koruma kontrolünü uygulama testi diye sunma. Gerçek DEV metni
ve kullanılan küme sürümünü koru; kaynakta yorum etiketi yoksa dış eşleştirme
kullan ve örnekten bu uyarlamayı açık yaz. AC-EV-10.2/3.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

## Kabul kriterleri

| Kimlik | Ölçülebilir koşul | Kontrol / kanıt yolu |
|---|---|---|
| AC-EV-10.1 | Her yeni davranışın kabul kriteri, kod yolu ve gerçek doğrulama kaydı ilişkilidir. | docs/PDD-ESLESTIRME.md |
| AC-EV-10.2 | Test listesi ile test sonucu ayrıdır; 52 eski test yeni çalıştırılmış gibi sunulmaz. | docs/dogrulama/DEV-009.md |
| AC-EV-10.3 | Planlı/engelli/kısmi/tamam durumları ve kalan backend işleri görünür kalır. | docs/IZLENEBILIRLIK.md |

## Kapsam dışı

Bu belge değişiminde yeni uygulama testi geçmişi üretme veya bütün UR gruplarını geçti sayma.

## Çıktılar

- [docs/PDD-ESLESTIRME.md](../../../docs/PDD-ESLESTIRME.md)
- [docs/IZLENEBILIRLIK.md](../../../docs/IZLENEBILIRLIK.md)
- [docs/dogrulama/DEV-011.md](../../../docs/dogrulama/DEV-011.md)

- [test/task_rules_test.dart](../../../test/task_rules_test.dart)
- [test/local_repository_test.dart](../../../test/local_repository_test.dart)
- [test/view_models_test.dart](../../../test/view_models_test.dart)
- [test/personal_flows_test.dart](../../../test/personal_flows_test.dart)
- [test/firebase_startup_test.dart](../../../test/firebase_startup_test.dart)
- [test/account_view_model_test.dart](../../../test/account_view_model_test.dart)
- [test/account_page_test.dart](../../../test/account_page_test.dart)
- [test/personal_workspace_test.dart](../../../test/personal_workspace_test.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../../PDD-ESLESTIRME.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi. Bu metinler geriye dönük hazırlanmıştır; gerçek eski DEV kayıtlarının yerine geçmez.
