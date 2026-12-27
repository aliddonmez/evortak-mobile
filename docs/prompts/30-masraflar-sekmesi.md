# EV-30 — Prototip referansıyla Masraflar sekmesi

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

22 Aralık 2026 · v1.0 · Koddan önce. Kullanıcı verdiği HTML'deki Alışveriş yanındaki Masraflar sekmesini inceleyip benzer düzen istedi. [Prototip değerlendirmesi](../teslim-belgeleri/05-ekranlar-ve-akislar.md), UR-07, EV-29 ve öğretmenin çalışan ekran/dürüst kanıt şartı geçerli. HTML salt okunur incelendi: alt gezinme Bugün/İşler/Alışveriş/Masraflar/Evim, Ortak masraflar başlığı, kartlar, kalan pay ve fiş/fatura grupları. Birebir kopya talebi yok; mevcut Bugün/Alışveriş/Hesabım düzenine Masraflar eklenir, İşler veya Evim adıyla yeni kopya sekme oluşturulmaz.

### P-EV-30.1 — Gerçek kapsamla sekme ve giriş
Bugün → Alışveriş → Masraflar → Hesabım; anlamlı AppTab sabitleriyle Hesabım/davet indeksi birlikte güncellensin. Masraflar sayfası prototipin başlık, kısa alt metin, receipt simgesi ve gruplu kart yaklaşımını mevcut SwiftPalette ile sunsun. Çalışan Paylaşımı hesapla eylemi EV-29 sayfasına güncel ev modeliyle gider. Guest/doğrulanmamış/evsiz kullanıcıya doğru açıklama ve Hesabıma git; kaynak yükleme/hata ve retry gerçek VM durumu. Yeni ağ okuması sırf sekme build edildi diye başlatılmaz. Ortak masraf kaydı/borç yokken sahte 0 bakiye/boş veri sorgusu/işlevsiz Masraf ekle/ödeme butonu gösterilmez; kapsam açık. Eski Evim kısayolu aynı sayfaya gider. AC-EV-30.1/2/3.

### P-EV-30.2 — Dar navigasyon kanıtı
Yeni sekme sırası, guest→Hesabım, verified/evli→gerçek paylaştırma, loading/error/evsiz, üyelik/UID değişimi ve 320/2x testleri; etkilenen hesap sekmesi şifre temizliği ve davet→Hesabım/UID route testi hedefli koşulsun. Para aritmetiği/backend değişmediği için bütün domain/security paketi tekrar yok. Analiz, normal önbellekli iOS/veri koruma; PDD/ekran/prototip izi ve gerçek sonuç güncellensin. AC-EV-30.4.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-30.1 | Masraflar Alışveriş yanında, Hesabım ve davet bağlantısı doğru sekmeye gider |
| AC-EV-30.2 | Gerçek evli kullanıcı mevcut hesaplama sayfasına ulaşır; guest/verify/evsiz/loading/hata doğru |
| AC-EV-30.3 | Kimlik/üyelik değişiminde eski kişiler/hesaplama taşınmaz; 320/2x kullanılabilir, sahte bakiye/kayıt yok |
| AC-EV-30.4 | Hedefli gerçek kanıt, normal iOS/veri ve teslim belgeleri tutarlı; finans veya 15+15 bitmiş sayılmaz |

[Gerçek görev](kayitlar/DEV-032-masraflar-sekmesi.md), [sonuç](../dogrulama/DEV-032.md). Kalıcı gider/pay, ödeme, fatura ve fiş sonraki modüllerdir; bu talep onların backend/yetki politikasını değiştirmez.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Prototip referansıyla Masraflar sekmesi.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-30.1, P-EV-30.2. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-30.1, AC-EV-30.2, AC-EV-30.3, AC-EV-30.4. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-032](../dogrulama/DEV-032.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-29 hesaplayıcısını Masraflar girişinden aç. Güncel beş sekme EV-42, ödeme kayıtları EV-39 ile tamamlanır.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-032](kayitlar/DEV-032-masraflar-sekmesi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-30.1 | [evortak_app.dart](../../lib/app/evortak_app.dart), [expenses_page.dart](../../lib/features/expenses/presentation/expenses_page.dart) |
| P-EV-30.2 | [expenses_tab_test.dart](../../test/expenses_tab_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-032](../dogrulama/DEV-032.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Ev değişince önceki evin tutarlarını gösterme. Önizlemeyi ödenmiş masraf olarak kaydetme.
