# EV-13 — Swift ortak veri ve sıra referansını yeniden oluşturma

Sürüm: 1.0 · 18 Aralık 2026 · **Geriye dönük yeniden oluşturulmuş prompt sözleşmesi.** Eski Swift kapsamının belgelenmesi tamamlandı; bu prompt metinlerinin geçmişte fiilen kullanıldığı iddia edilmez. Flutter aktarımı yapılmadı.

## Amaç

Mevcut Swift davranışını ayrıntılı ve yeniden uygulanabilir küçük adımlarla belgelemek.

## Bağlam

[Modül sözleşmesi](../../modules/ortak-veri-referansi.md), [karar kaydı](../../KARAR-KAYDI.md), [veri](../../04-veri-modeli.md), [yetki](../../06-yetkilendirme.md) ve ortak küme bağlamı geçerlidir. Kaynaklar modül içinde göreli adlarıyla listelidir. Swift kaynakları salt okunurdur; bugünkü görev kod üretmez/deploy yapmaz.

## Sıralı promptlar

### P-EV-13.1 — Alan ve kaynaklar

```text
Private users/uid ve shared households/home görev/alışveriş feedlerini repository katmanında birleştir. Eski personal=false veriyi paylaşma; cache UID+ev ayrımı ve generation ile geç sonuç engeli sağla.
İş kuralını domain, veri erişimini repository, koordinasyonu ViewModel içinde tut.
İlgili AC-EV-13 koşullarına göre hata/iptal/çakışma senaryosunu doğrula; gerçek sonucu ayrı kaydet.
```

### P-EV-13.2 — Atomik ortak yazma

```text
Görev ve alışveriş için bağımsız _state revision uygula. Her pakette +1 ve kayıtlarda yeni _revision doğrula; eski sürümün bütün paketini reddet. Offline yerel sonucu sunucu kabulü gibi sunma.
İş kuralını domain, veri erişimini repository, koordinasyonu ViewModel içinde tut.
İlgili AC-EV-13 koşullarına göre hata/iptal/çakışma senaryosunu doğrula; gerçek sonucu ayrı kaydet.
```

### P-EV-13.3 — Aktör ve dönüşüm

```text
Sorumlu/üstlenen/gerçek yapanı ayır. Yalnız kendi üstlenmesini bırak; tamamlamada gerçek actor kaydet. 2–50 aktif tekil üye sırasını planlanan sorumlu üzerinden ilerlet, tek successor üret; geri almada açık successor silinsin.
İş kuralını domain, veri erişimini repository, koordinasyonu ViewModel içinde tut.
İlgili AC-EV-13 koşullarına göre hata/iptal/çakışma senaryosunu doğrula; gerçek sonucu ayrı kaydet.
```

## Kabul kriterleri

| Kimlik | Beklenen davranış | Kanıt durumu |
|---|---|---|
| AC-EV-13.1 | Aynı evdeki üye diğerinin kişisel verisini okuyamaz. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-13.2 | Görev ve alışveriş revisionları bağımsız; eski sürüm yazısı yeni veriyi ezmez. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-13.3 | Ev değişince eski feed veya editör yeni eve kayıt taşımaz. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-13.4 | A sırasını B yaparsa yapan B, sonraki sıra B; üstlenme/erteleme sırayı ilerletmez. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-13.5 | Sonraki tamamlanmışsa geri alma reddedilir; açık sonraki tek paketle kaldırılır. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |

## Kapsam dışı

Swift canlı ortamını değiştirme; Flutter'a taşındı veya bugün test edildi iddiası; izin olmadan deploy/harici mesaj. Yeni gider/ödeme/arşiv kapsamı.

## Çıktılar

- [Mevcut referans modülü](../../modules/ortak-veri-referansi.md)
- [Geriye dönük tamamlama kaydı](../../GERIYE-DONUK-TAMAMLAMA.md)

Yukarıdaki orijinal Swift dosya adları tarihsel çıktı referansıdır; bu turda yeniden üretilmedi. Yeni Flutter implementasyon dosyaları sonraki gerçek görevde koddan önce seçilecek.

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — Kaynak koddan geriye dönük sözleşme tamamlandı. Gerçek hazırlama görevi DEV-012; Swift/Flutter uygulama kodu değiştirilmedi. AC koşulları test planı/kaynak kanıtıdır, bugünkü test sonucu değildir.
