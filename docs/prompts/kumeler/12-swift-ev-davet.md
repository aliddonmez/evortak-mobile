# EV-12 — Swift ev/davet referansını yeniden oluşturma

Sürüm: 1.0 · 18 Aralık 2026 · **Geriye dönük yeniden oluşturulmuş prompt sözleşmesi.** Eski Swift kapsamının belgelenmesi tamamlandı; bu prompt metinlerinin geçmişte fiilen kullanıldığı iddia edilmez. Flutter aktarımı yapılmadı.

## Amaç

Mevcut Swift davranışını ayrıntılı ve yeniden uygulanabilir küçük adımlarla belgelemek.

## Bağlam

[Modül sözleşmesi](../../modules/ev-davet-referansi.md), [karar kaydı](../../KARAR-KAYDI.md), [veri](../../04-veri-modeli.md), [yetki](../../06-yetkilendirme.md) ve ortak küme bağlamı geçerlidir. Kaynaklar modül içinde göreli adlarıyla listelidir. Swift kaynakları salt okunurdur; bugünkü görev kod üretmez/deploy yapmaz.

## Sıralı promptlar

### P-EV-12.1 — Ev ve üyelik

```text
Tek aktif ev, Household ve current membership modellerini tarif et. Doğrulanmış evsiz kullanıcıda ev+kurucu yönetici üyeliğini tek transaction yap. Adı 2–60 aralığında doğrula; hesap değişince geç yanıtı ele.
İş kuralını domain, veri erişimini repository, koordinasyonu ViewModel içinde tut.
İlgili AC-EV-12 koşullarına göre hata/iptal/çakışma senaryosunu doğrula; gerçek sonucu ayrı kaydet.
```

### P-EV-12.2 — Üye adları

```text
Ev üyelerini gerçek memberIDs sırasıyla göster. Yalnız kullanıcının kendi 1–40 karakter displayName alanını güncellemesine izin ver; e-posta paylaşma.
İş kuralını domain, veri erişimini repository, koordinasyonu ViewModel içinde tut.
İlgili AC-EV-12 koşullarına göre hata/iptal/çakışma senaryosunu doğrula; gerçek sonucu ayrı kaydet.
```

### P-EV-12.3 — Davet yaşam döngüsü

```text
Yöneticiye en fazla 7 günlük, tek kullanımlık 64 hex davet üret/list/revoke akışı ver. Link önizlemesi tüketmesin; kabul membership+ev+invite tek transaction olsun; offline ve ikinci aktif evi reddet.
İş kuralını domain, veri erişimini repository, koordinasyonu ViewModel içinde tut.
İlgili AC-EV-12 koşullarına göre hata/iptal/çakışma senaryosunu doğrula; gerçek sonucu ayrı kaydet.
```

## Kabul kriterleri

| Kimlik | Beklenen davranış | Kanıt durumu |
|---|---|---|
| AC-EV-12.1 | Ev oluşturma yarım ev/üyelik bırakmaz; mevcut üye ikinci ev açamaz. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-12.2 | Üye yalnız kendi adını değiştirir; e-postalar evde paylaşılmaz. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-12.3 | Önizleme daveti tüketmez; expired/revoked/accepted kabul edilmez. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-12.4 | İki eşzamanlı kabulde bir başarı olur; diğerinde yeni üyelik oluşmaz. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |

## Kapsam dışı

Swift canlı ortamını değiştirme; Flutter'a taşındı veya bugün test edildi iddiası; izin olmadan deploy/harici mesaj. Yeni gider/ödeme/arşiv kapsamı.

## Çıktılar

- [Mevcut referans modülü](../../modules/ev-davet-referansi.md)
- [Geriye dönük tamamlama kaydı](../../GERIYE-DONUK-TAMAMLAMA.md)

Yukarıdaki orijinal Swift dosya adları tarihsel çıktı referansıdır; bu turda yeniden üretilmedi. Yeni Flutter implementasyon dosyaları sonraki gerçek görevde koddan önce seçilecek.

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — Kaynak koddan geriye dönük sözleşme tamamlandı. Gerçek hazırlama görevi DEV-012; Swift/Flutter uygulama kodu değiştirilmedi. AC koşulları test planı/kaynak kanıtıdır, bugünkü test sonucu değildir.
