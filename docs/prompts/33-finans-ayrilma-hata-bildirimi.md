# EV-33 — Finans nedeniyle reddedilen ev işlemini açık göster

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

22 Aralık 2026 · v1.0 · Koddan önce. Kullanıcı Masraflar manuel testinde borç varken ayrılma/çıkarma engelinin çalıştığını, ancak görünür hata çıkmadığını bildirdi. Test 12 açıklama istiyor; gerçek iki cihazlı 13 bekliyor. UR-11/K-11-01/03, DR-06/07/08; [finans sözleşmesi](../modules/masraflar.md), [kalan plan](../teslim-belgeleri/12-pdd-denetimi.md). Öğretmen PDD/MVVM/kanıt kuralları ve HTML'nin açık geri bildirim yaklaşımı korunur.

### P-EV-33.1 — İşlem hata sonucunu canlı okumadan ayır
HouseholdViewModel başarısız işlemin gerçek kullanıcı mesajını korusun; aynı evin arka plan snapshot'ı ekran error alanını temizlese de işlem açıklaması kaybolmasın. Yeni işlem başladığında eski sonuç taşınmasın. Mevcut bool başarı sözleşmesi/üyelik/borç ve Repository yetkileri değişmesin. AC-EV-33.1.

### P-EV-33.2 — Reddedilen ayrılma/çıkarma/kapatmaya görünür uyarı
Evim'de açık onaydan sonra başarısız ayrılma, üye çıkarma ve ev silmede Cupertino uyarısı gerçek hata mesajını göstersin. Sayfanın altındaki satıra kaydırmak gerekmesin; Tamam ile kapanabilsin. Vazgeç/başarı uyarı açmasın; geç hata kapalı sayfaya veya değişmiş hesap/ev kaynağına gösterilmesin. UI borç/yetki kuralını tekrar uygulamasın. AC-EV-33.2/3.

### P-EV-33.3 — Dar kanıt ve manuel sonucu kaydet
VM sonucu/arka plan güncellemesi, üç hata uyarısı, iptal/başarı, kapatılmış scope ve dar büyük metin için hedefli kontroller; mevcut ev yönetimi regresyonu ve analiz. Backend/para şeması değişmediği için tüm uygulama/finans rules paketi tekrar koşulmaz. Normal imzalı iOS güncelleme/veri koruma; test 12'nin zil→ayar, ödeyen, gelecek vade 10:00 ve planlanan alarm sayısını açıkla. 12 ve 13'ü geçti sayma. AC-EV-33.4.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-33.1 | Başarısız işlem bool=false, gerçek açıklama korunur; sonraki canlı okuma hata açıklamasını değiştirmez, yeni işlem eski açıklamayı temizler |
| AC-EV-33.2 | Ayrılma/çıkarma/silme retlerinde görünür kapatılabilir uyarı; mevcut üyelik/kayıtlar aynı |
| AC-EV-33.3 | Vazgeç/başarı uyarı açmaz, geç hata kapalı/eski scope'a taşınmaz; 320/2x kullanılabilir |
| AC-EV-33.4 | Hedefli gerçek test/analiz/native/belge kanıtı; alarm ve iki cihaz manuel kabulü açık |

Çıktılar: HouseholdViewModel, HouseholdPage, hedefli feedback testi ve DEV-035 kayıtları. Rules, finans domain/repository/veri şeması, alarm zamanlama, paketler ve çalışma sırası değişmez. [Gerçek görev](kayitlar/DEV-035-finans-ayrilma-hata-bildirimi.md) · [Sonuç](../dogrulama/DEV-035.md).

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Finans nedeniyle reddedilen ev işlemini açık göster.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-33.1, P-EV-33.2, P-EV-33.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-33.1, AC-EV-33.2, AC-EV-33.3, AC-EV-33.4. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-035](../dogrulama/DEV-035.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-16 ve EV-31 sonrasında borç nedeniyle reddedilen ayrılma görünür kalır. Liste yenilemesi işlem hatasını silmez.

**Bağlam** · K-11-01 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-035](kayitlar/DEV-035-finans-ayrilma-hata-bildirimi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-33.1 | [household_view_model.dart](../../lib/features/household/application/household_view_model.dart) |
| P-EV-33.2 | [household_page.dart](../../lib/features/household/presentation/household_page.dart) |
| P-EV-33.3 | [household_finance_feedback_test.dart](../../test/household_finance_feedback_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-035](../dogrulama/DEV-035.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Finans engelinde üyeliği silme. Başka eve geçildiyse önceki ret penceresini açma.
