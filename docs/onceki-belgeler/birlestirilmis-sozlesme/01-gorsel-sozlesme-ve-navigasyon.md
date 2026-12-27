# FL-01 — Görsel dil ve navigasyon

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Görsel referans dosyası gerektirmeden güncel sade EvOrtak görünümünü tarif et.

## Bağlam
Gereksinim:UR-01…12; DR-03/06. Önkoşul:FL-00. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

Tasarım sabitleri: useMaterial3=false; sistem iOS fontu/Cupertino simgeleri; Türkçe locale/delegates, açık-koyu sistem teması. Renkler açık/koyu: accent #315CCE/#ADC3FF; background #F5F7FB/#141B29; card #FFFFFF/#202B3C; soft #E9EFFC/#263958; secondary #58677D/#B2BFD2; onAccent #FFFFFF/#12264F. Başlık gövdeye göre belirgin, ikincil metin silik ama okunur; varsayılan Material mor/indigo tasarımına geçme.
Yerleşim: içerik max760 mantıksal px, ana yatay kenar20–24; kart iç16–20; kart radius20, özet/hero24; bölüm arası16–20, etiket-alan arası8–10. Ana sayfa başlığı34 kalın; ayrıntı merkez başlık17 semibold; kart başlık17–20 semibold, gövde15–17, açıklama13–15. Hafif secondary alpha0.10 kenar, ağır gölge/gradyan/kalabalık chip yok. Ana buton accent dolgulu radius22, ikincil sade metin/tonlu satır, en az44 px dokunma alanı. Klavye açık form kaydırılır; alt sheet üst köşeleri28, SafeArea ve altta klavye boşluğu vardır.
Alt çubuk CupertinoTabBar/sabit IndexedStack: güneş Bugün, sepet Alışveriş, belge Masraflar, ev Evim, kişi Hesabım; seçili dolu simge/accent, diğer secondary; yükseklik50+SafeArea ve büyük yazıda uyumlu. Sekme geçişi VM/scroll'u sıfırlamaz. UID/ev değişiminde eski form/rota kapanır, seçili sekme güvenli korunur. Evimiz/Bana özel selector: soft zemin, card seçili kapsül,9 px dikey iç boşluk.
Form header: solda Vazgeç, ortada Yeni/Düzenle, sağda Ekle/Kaydet. Doğrulama açıklaması ilgili alan/eylemde. Silme/ayrılma için alttan CupertinoActionSheet, ayrı Vazgeç, destructive kırmızı. Finans Kişi/Durum filtresi eski dropdown değil, tonlu yuvarlatılmış seçim satırı→alttan işaretli liste; seçim kaynağı değiştirmez. Gerçek veri yüklenmeden sahte sıfır tutar/görev sayısı gösterme.

## Sıralı küçük promptlar

### P-FL-01.1 — Tema bileşenleri

```text
Ortak tema ve renk erişimi, kart/bölüm/header/ana-ikincil eylem ve onay bileşenlerini yukarıdaki değerlerle kur. Bileşenler iş kuralı, repository veya Firebase bilmesin. Renk anlamları/kontrast açık-koyuda korunur.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-01 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-01.2 — Beş sekmeli kabuk

```text
FL-00 sırasıyla IndexedStack ve anlamlı AppTab sabitlerini bağla. Misafir/doğrulanmamış/evsiz kişinin ortak sayfası gerçek gate ve Hesabım/Evim yolunu sunsun; kişisel liste ortakmış gibi görünmesin. UI üretildikçe gerçek sayfayı bağla, örnek veri koyma.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-01 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-01.3 — Görsel sözleşme kontrolleri

```text
390×844 ve320 px/2x yazıda açık-koyu sentetik widget yakalamaları üret. Uzun isim/para/hata/klavye ve bütün eylem hedeflerinin kesilmediğini doğrula. Ana ekran, form, detay, filtre ve silme onayını karşılaştır; yakalama üretimini işlev testinden ayır.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-01 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-01.1:** Sekme sırası/simgeler/renk paleti sayısal sözleşmeyle eşleşir; ana formda Vazgeç/Ekle veya Kaydet görünür.
- **AC-FL-01.2:** 320 px/2x ve uzun metinde overflow/erişilemeyen buton yok; form klavyede kaydırılır.
- **AC-FL-01.3:** UID değişimi eski rota/forma yazı taşımaz; sekme rebuild'i yeni veri aboneliği açmaz.
- **AC-FL-01.4:** Filtre/onaylar yuvarlatılmış sade alt seçimdir; iptal veri veya filtre sorgusu yazmaz.

## Çıktılar
- `lib/app/evortak_app.dart`
- `lib/app/session_app.dart`
- `lib/core/presentation/`
- `test/experience_ui_test.dart`
- `test/home_sections_ui_test.dart`
- `test/detail_ui_test.dart`

## Kapsam dışı
Yeni ekran saymak için varyant üretmek; haricî görsel veya uygulama koduna bağımlılık; bütün iş kurallarını widget içine taşıma.
