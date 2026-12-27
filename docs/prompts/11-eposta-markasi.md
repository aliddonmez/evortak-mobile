# EV-11 — E-posta marka düzenlemesi

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez. Bu kümeyi kod üretiminde atla.

Sürüm: 1.0 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Engelli; uygulanmadı.

Gerçek geçmiş: DEV-010. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

E-posta marka düzenlemesi için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **UR-01 sunum kalitesi; DEV-010**. [Ortak bağlam](kayitlar/KUME-DIZINI-onceki.md), [mimari](../onceki-belgeler/03-teknik-mimari.md), [veri](../onceki-belgeler/04-veri-modeli.md), [yetki](../onceki-belgeler/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

## Sıralı promptlar

Ortak bağlamı ve referans belgelerin kullanılan sürümünü her uygulama kaydına ekle. Aşağıdaki adımları sırayla, her adımın çıktısını inceleyerek uygula.

### P-EV-11.1 — Marka taslağını koru

```text
DEV-010 içindeki görünen gönderici EvOrtak ve Türkçe konu taslağını referans al. Doğrulanmamış domain/özel SMTP uydurma; Swift konsolunun varsayılan şablonunu özel HTML tasarım gibi anlatma.
Yalnız aşağıdaki çıktı kapsamındaki ilgili dosyaları değiştir. Başka davranışı koru.
İlgili AC-EV-11 kriterlerini kontrol et; sonucu, çalıştırılmayanları ve kalan eksikleri ayrı kaydet.
```

### P-EV-11.2 — Engeli ve kabulü ayır

```text
Firebase şablon güncelleme engelini belgede koru. Kullanıcının destek başvurusunu gönderildi/yanıtlandı varsayma. Gerçek değişiklik mümkün olduğunda yeni mailin gönderen/konu ve bağlantı işlevini ayrı doğrula; şimdi ayar değiştirme veya destek mesajı gönderme.
Yalnız aşağıdaki çıktı kapsamındaki ilgili dosyaları değiştir. Başka davranışı koru.
İlgili AC-EV-11 kriterlerini kontrol et; sonucu, çalıştırılmayanları ve kalan eksikleri ayrı kaydet.
```

## Kabul kriterleri

| Kimlik | Ölçülebilir koşul | Kontrol / kanıt yolu |
|---|---|---|
| AC-EV-11.1 | Gelen yeni mailde görünen gönderici ve konu onaylanan marka metni olur. | Engelli: değişiklik kaydedilmedi; yeni mail testi yok |
| AC-EV-11.2 | Doğrulama bağlantısı ilgili hesabı doğrular; başka hesabı etkilemez. | Plan: canlı kontrol bekliyor |

## Kapsam dışı

Destek talebi gönderme, SMTP/ücretli sağlayıcı kurma, özel domain veya deploy.

## Çıktılar

- [docs/prompts/DEV-010-hesap-eposta-markasi.md](kayitlar/DEV-010-hesap-eposta-markasi.md)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../onceki-belgeler/PDD-ESLESTIRME.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

## Güncel okuma eki

Sonradan eklenen açıklama. Taslak. Uygulama adımı olarak çalıştırılmaz.

E-posta markası için servis değişikliği üretme. Kimlik doğrulama ve şifre sıfırlama EV-08 kapsamındadır.

**Bağlam** · DR-07 · DR-08 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-010 (girdi)](kayitlar/DEV-010-hesap-eposta-markasi.md)
