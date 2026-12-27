# EV-14 — Swift yerel hatırlatma referansını yeniden oluşturma

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez. Bu kümeyi kod üretiminde atla.

Sürüm: 1.0 · 18 Aralık 2026 · **Geriye dönük yeniden oluşturulmuş prompt sözleşmesi.** Eski Swift kapsamının belgelenmesi tamamlandı; bu prompt metinlerinin geçmişte fiilen kullanıldığı iddia edilmez. Flutter aktarımı yapılmadı.

## Amaç

Mevcut Swift davranışını ayrıntılı ve yeniden uygulanabilir küçük adımlarla belgelemek.

## Bağlam

[Modül sözleşmesi](../onceki-belgeler/yardimci-referanslar/hatirlatma-referansi.md), [karar kaydı](../modules/KARAR-KAYDI.md), [veri](../onceki-belgeler/04-veri-modeli.md), [yetki](../onceki-belgeler/06-yetkilendirme.md) ve ortak küme bağlamı geçerlidir. Kaynaklar modül içinde göreli adlarıyla listelidir. Swift kaynakları salt okunurdur; bugünkü görev kod üretmez/deploy yapmaz.

## Sıralı promptlar

### P-EV-14.1 — Plan

```text
Tamamlanmamış, reminderEnabled=true, gelecekte tarihli görevleri tarihe ve eşitlikte kimliğe göre sırala; en çok 60 yerel plan seç. Ortak görev alıcısını sorumlu/üstlenen filtresiyle sınırla.
İş kuralını domain, veri erişimini repository, koordinasyonu ViewModel içinde tut.
İlgili AC-EV-14 koşullarına göre hata/iptal/çakışma senaryosunu doğrula; gerçek sonucu ayrı kaydet.
```

### P-EV-14.2 — İzin ve yaşam döngüsü

```text
Bildirim iznini ve hatayı açık sun. Görev/scope değişince planı yenile; uygun olmayan bekleyenleri kaldır. İzin reddini görevin kaydedilmesine engel yapma. FCM veya uygulama kapalıyken uzaktan tepki uygulanmış gibi gösterme.
İş kuralını domain, veri erişimini repository, koordinasyonu ViewModel içinde tut.
İlgili AC-EV-14 koşullarına göre hata/iptal/çakışma senaryosunu doğrula; gerçek sonucu ayrı kaydet.
```

## Kabul kriterleri

| Kimlik | Beklenen davranış | Kanıt durumu |
|---|---|---|
| AC-EV-14.1 | Yalnız uygun ve ilgili kullanıcıya ait görev planlanır. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-14.2 | Bildirim izni reddedildiğinde görev akışı sürer, planlandı iddiası yapılmaz. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-14.3 | Tamamlanan/silinen veya kapsamdan çıkan görevin bekleyen hatırlatması kaldırılır. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |

## Kapsam dışı

Swift canlı ortamını değiştirme; Flutter'a taşındı veya bugün test edildi iddiası; izin olmadan deploy/harici mesaj. Yeni gider/ödeme/arşiv kapsamı.

## Çıktılar

- [Mevcut referans modülü](../onceki-belgeler/yardimci-referanslar/hatirlatma-referansi.md)
- [Geriye dönük tamamlama kaydı](../onceki-belgeler/GERIYE-DONUK-TAMAMLAMA.md)

Yukarıdaki orijinal Swift dosya adları tarihsel çıktı referansıdır; bu turda yeniden üretilmedi. Yeni Flutter implementasyon dosyaları sonraki gerçek görevde koddan önce seçilecek.

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — Kaynak koddan geriye dönük sözleşme tamamlandı. Gerçek hazırlama görevi DEV-012; Swift/Flutter uygulama kodu değiştirilmedi. AC koşulları test planı/kaynak kanıtıdır, bugünkü test sonucu değildir.

## Güncel okuma eki

Sonradan eklenen açıklama. Yardımcı geçmiş referansı. Flutter üretiminde atlanır.

Hatırlatmada EV-28 ve EV-31 geçerlidir. İzin yalnız kullanıcının eylemiyle istenir.

**Bağlam** · DR-07 · DR-08 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-012](kayitlar/DEV-012-geriye-donuk-belgeleri-tamamlama.md) · [DEV-013](kayitlar/DEV-013-flutter-pdd-tam-denetim.md)
