# EV-49 v1.0 — Çakışan yazı sonrasında canlı listenin toparlanması
DEV-051; kullanıcı iki cihaz tekrar görev testinde Ali başarılı, Saner liste yüklenemedi/bekleyen yazı gördü. UR görev/ortak liste, mevcut revizyon/tek gerçekleşme kuralları korunur. Koddan önce:50 küme/188P/333AC;16 yapı/15 ekran aynı.
- P-EV-49.1: gerçek repository→VM akışında geçici çözümlenemeyen snapshot ve ret/rollback sırasını yeniden üret. VM canlı akışı tek hata sonrası kalıcı kapatmasın; geçerli snapshot listeyi geri getirsin. Backend ret/tek kazanan/yetki/UID koruması değişmez, yazı otomatik tekrar gönderilmez. AC49.1: önce başarısız regresyon, sonra geçici hatadan geçerli sunucuya otomatik dönüş. AC49.2: reddedilen yazı başarı sayılmaz; pending/ilerleme temizlenir, kazananın tek sonraki görevi görünür. AC49.3: gerçekten bozuk/yetkisiz veri gösterilmez; durmuş SDK akışı açık yenilemede yeniden bağlanır, kapanan hesap sonucu uygulanmaz.
- P-EV-49.2: ilgili canlı akış/offline/tekrar/sıra ve alışveriş regresyonları, analiz, mevcut paketlerle simülatör ve gerçek telefon release derleme/yerinde güncelleme. AC49.4: hedefli sonuçlar ve kod-test izi; değişmeyen backend finans testleri/yayın yok. AC49.5: kullanıcıya yalnız başarısız üçüncü testin tekrarı; önceki testler geçmiş varsayılmaz, sonraki modül/onaysız push yok.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Çakışan yazı sonrasında canlı listenin toparlanması.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-49.1, P-EV-49.2. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-49.1, AC-EV-49.2, AC-EV-49.3, AC-EV-49.4, AC-EV-49.5. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-051](../dogrulama/DEV-051.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-20 ve EV-22 sonrasında geçici okuma hatasında abonelik korunur. Geçerli sunucu kaydı listeyi toparlar, yazı reddi ayrı görünür.

**Bağlam** · K-05-04 · K-12-03 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-051](kayitlar/DEV-051-eszamanli-liste-toparlanma.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-49.1 | [record_view_model.dart](../../lib/core/application/record_view_model.dart), [record_stream_recovery_test.dart](../../test/record_stream_recovery_test.dart) |
| P-EV-49.2 | [record_stream_recovery_test.dart](../../test/record_stream_recovery_test.dart), [offline_recovery_test.dart](../../test/offline_recovery_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-051](../dogrulama/DEV-051.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Geçici bozuk görüntüde akışı kapatma. Geçerli sunucu görüntüsü gelince ikinci yazma olmadan toparlan. Yetki reddini başarıya çevirme, kalıcı bozuk veriyi boş listeyle gizleme veya kayıt silme.
