# EV-09 — Ev, davet ve online veri tasarımı

Sürüm: 1.0 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Taslak; uygulanmadı.

Gerçek geçmiş: Henüz kodlama görevi yok. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Ev, davet ve online veri tasarımı için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **UR-02, UR-03, UR-12; DR-02/03/04/05**. [Ortak bağlam](README.md), [mimari](../../03-teknik-mimari.md), [veri](../../04-veri-modeli.md), [yetki](../../06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

## Sıralı promptlar

Ortak bağlamı ve referans belgelerin kullanılan sürümünü her uygulama kaydına ekle. Aşağıdaki adımları sırayla, her adımın çıktısını inceleyerek uygula.

### P-EV-09.1 — Önce açık kararları çöz

```text
docs/02-gereksinimler.md AK-03/04/06/07/12 kararlarını, KARAR-KAYDI içindeki KD-03…12 kaynak kararlarını ve tamamlanan Swift referans modüllerini incele. Kaynakta kesin olan tek aktif ev, yönetici daveti, en fazla 7 gün ve mevcut ortak CRUD kurallarını tekrar belirsiz sayma. Gerçekten açık kapasite/yeni finans/ayrılma-arşiv kararlarını varsayarak kodlama. Açık soruların karar kaydını oluştur.
Yalnız aşağıdaki çıktı kapsamındaki ilgili dosyaları değiştir. Başka davranışı koru.
İlgili AC-EV-09 kriterlerini kontrol et; sonucu, çalıştırılmayanları ve kalan eksikleri ayrı kaydet.
```

### P-EV-09.2 — Şema ve backend sözleşmesini tasarla

```text
Anlamlı veri adaylarının bağımsız yaşam döngülerini, sorgularını, ilişkilerini ve sahipliklerini gerekçelendir. Ev+kurucu üyeliği ile tek kullanımlık davet kabulünün atomik/idempotent geçişini tasarla. Yetki ve çakışma senaryoları hazırlanıp kararlar netleşmeden implementasyon/deploy yapma.
Yalnız aşağıdaki çıktı kapsamındaki ilgili dosyaları değiştir. Başka davranışı koru.
İlgili AC-EV-09 kriterlerini kontrol et; sonucu, çalıştırılmayanları ve kalan eksikleri ayrı kaydet.
```

## Kabul kriterleri

| Kimlik | Ölçülebilir koşul | Kontrol / kanıt yolu |
|---|---|---|
| AC-EV-09.1 | Başka eve doğrudan okuma/yazma ve kendine rol yükseltme backend tarafından reddedilir. | Plan: K-03-01/03; test yok |
| AC-EV-09.2 | Ev ve kurucu üyeliği birlikte oluşur; eşzamanlı davette en fazla bir kabul oluşur. | Plan: K-02-01/04; test yok |
| AC-EV-09.3 | Üyelik kaybında erişim kalkar; offline davet/ödeme başarı sayılmaz. | Plan: K-11-03, K-12-04; test yok |

## Kapsam dışı

Henüz kararlaştırılmamış kuralları varsayma, servis açma, deploy ve uygulandı iddiası.

## Çıktılar

- [docs/04-veri-modeli.md](../../../docs/04-veri-modeli.md)
- [docs/06-yetkilendirme.md](../../../docs/06-yetkilendirme.md)
- [docs/02-gereksinimler.md](../../../docs/02-gereksinimler.md)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../../PDD-ESLESTIRME.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

20 Aralık / DEV-014: bu geniş planın ev/davet alt dilimi [EV-15](15-ev-davet-flutter.md) ve [Flutter modülü](../../modules/ev-davet.md) ile implementasyona geçti. Ortak görev/ürün/revizyon planı tamamlandı sayılmaz; canlı ev kurulumu/kabul bekliyor.
