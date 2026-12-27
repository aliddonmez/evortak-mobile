# EV-48 — Belge kaldırma onayının uygulamayla tutarlılığı
DEV-050 v1.2 · İlk sözleşme v1.0; her revizyonun eki koddan önce. Kullanıcı Belgeyi kaldır UI'ının diğer silme işlemleri gibi olmasını istedi. UR-09/K09-03, DR-06/07/08; hocanın küçük PDD/AC yöntemi ve mevcut Cupertino silme akışı referans. Veri/para/rol/yükleme bütçesi/Storage kuralları aynı;49 küme/186P/327AC,16 yapı/15 ekran.
- P-EV-48.1: Material AlertDialog yerine uygulamadaki silme/ayrılma onaylarıyla aynı alttan CupertinoActionSheet. Başlık, korunacak masraf/geçmiş ve bütçe açıklaması; kırmızı destructive Belgeyi kaldır ve ayrı Vazgeç. Mevcut seçenek menüsü, onay sonucu ve scope/busy korumaları sürer. AC-48.1: görünür destructive eylem ve ayrı iptal; menü/onay dışında kaldırma tetiklenmez. AC-48.2: Vazgeç uzak kayıt değiştirmez; onay yalnız mevcut yetkili eki kaldırır, masraf/para korunur; geç scope sonucu işlem başlatmaz.
- P-EV-48.2: mevcut kaldırma iptal/onay widget kontrolünü hedefli çalıştır, analiz ve aynı paketlerle normal imzalı iOS güncelleme/kişisel hash kontrolü. AC-48.3: gerçek sonuç; backend/domain değişmediği için rules yayını ve bütün uygulama/fiş testi tekrarı yok. AC-48.4: kaynak→test/belge izi, tek görsel kullanıcı kontrolü; önceki belge/PDF/cihaz kabulleri kendiliğinden kapanmaz, onaysız push/sonraki modül yok.

## v1.1 — Kullanıcının köşeli menü geri bildirimi (koddan önce)
Kullanıcı özellikle “Belgeyi kaldır” yazısının bulunduğu köşeli yüzeyi düzeltti. Aynı P48.1 kapsamında seçenek menüsüne20px dış/14px satır köşesi, hafif kırmızı yüzey, çöp simgesi ve rahat satır boşluğu; onay akışı aynı. **AC-48.5:**320px/2x açık-koyu menü satırı kesilmez; kaldır→onay/vazgeç aynı çalışır. Mevcut iki hedefli widget kontrolü yeterli; backend/yeni paket/geniş test yok. Toplam49 küme/186P/328AC;16/15 aynı.

## v1.2 — Daha hafif menü (koddan önce)
Aynı P48.1/AC48.5 revizyonu: kullanıcı v1.1 görünümünü kaba buldu. İçteki renkli kutu kaldırılır; tek kart yüzeyi,16px dış köşe,18px ince çöp simgesi,15px normal ağırlıklı metin ve48px dokunma satırı kullanılır. Hafif gölge; aynı menü/onay/iptal ve yetki. AC48.5 dar ekran/2x açık-koyu erişilebilirliğini korur; ayrıca gerçek widget menüsü açık görsel yakalamayla incelenir. İki mevcut hedefli test/analiz ve kayıt koruyan native güncelleme; backend testi/yayını gerekmez. Sayılar49/186/328 ve16/15 aynı.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Belge kaldırma onayının uygulamayla tutarlılığı.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-48.1, P-EV-48.2. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-48.1, AC-EV-48.2, AC-EV-48.3, AC-EV-48.4, AC-EV-48.5. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-050](../dogrulama/DEV-050.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-47 sonrası son sürüm v1.2 geçerlidir. Tek yüzeyli menüden ayrı kaldırma onayı aç. Vazgeç uzak belgeyi değiştirmez.

**Bağlam** · K-09-03 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-050](kayitlar/DEV-050-belge-kaldirma-ui.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-48.1 | [receipt_panel.dart](../../lib/features/receipts/presentation/receipt_panel.dart) |
| P-EV-48.2 | [receipt_module_test.dart 257](../../test/receipt_module_test.dart#L257) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-050](../dogrulama/DEV-050.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Kaldırma menüsünü açmak veya vazgeçmek silme başlatmasın. Onay masraf geçmişini değiştirmesin.
