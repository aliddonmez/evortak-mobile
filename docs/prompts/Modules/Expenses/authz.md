# Masraflar, finans ve belgeler — yetki

[Modül](base.md) · [Yetkilendirme](../../../teslim-belgeleri/06-yetkilendirme.md)

- Ödeme, ayrılma, fiş sorgusu ve belge erişimi · [EV-31](base.md#ev-31) · [EV-33](base.md#ev-33) · [EV-39](base.md#ev-39) · [EV-46](base.md#ev-46) · [EV-47](base.md#ev-47)

<a id="ev-45"></a>

<!-- Önceki kaynak: docs/prompts/45-gider-fisi.md -->

# EV-45 — Masrafa özel fiş eki
DEV-047 v1.0 · Koddan önce hazırlanan sözleşme. UR-09/K09-01…04, DR-05…08; öğretmenin küçük prompt/AC, gerçek backend ve izlenebilirlik yöntemi esas. HTML yalnız yardımcı referans. Kullanıcı yalnız fişi ve Iowa Storage'ı yetkilendirdi; görev fotoğrafı/OCR/LLM yok. MVVM + Repository; para algoritmaları değişmez.

## P-EV-45.1 — Veri, yetki ve yaşam döngüsü
Masraf başına tek geçerli ek: `households/{home}/expenseReceipts/{expense}`. Alanlar: schemaVersion:int=1, homeID/expenseID/creatorUID/uploadID/path/contentType/status:string, size:int, createdAt/updatedAt:timestamp. uploadID UUID; path `receipts/{home}/{expense}/{uploadID}/image`. PNG/JPEG, 1…1048576 bayt. pending→ready veya pending/ready→deleting→silinmiş. Diğer alanlar değişmez. Kaynak giderin creator UID'si, aktif doğrulanmış üye iken ekler/kaldırır; yöneticiye ek ayrıcalık yok. Aktif üyeler görüntüler; arşiv kapanış hakkının gerçek sahibi salt okunur görüntüler. Eski giderde metadata yoksa “Fiş eklenmemiş”; eski kayda göç/uydurma yok. Gider/para/geçmiş silinmez/değişmez. Tekil belge get/watch; koleksiyon listesi yok, yeni indeks gerekmez.
- AC-45.1: doğrudan backend diğer ev/üye/anonim/doğrulanmamış ve sahte gider/creator isteklerini reddeder; doğru creator ekleyip siler, diğer üye görüntüler.
- AC-45.2: eşzamanlı rezervasyonda tek kazanan; eski uploadID ile yeni eki güncelleme/silme reddedilir; kaynak gider değişmez.
- AC-45.3: iki servis atomikmiş gibi sunulmaz. Rezervasyon→yükleme ACK+metadata kontrolü→ready; silme işaretle→dosya delete ACK/404→metadata kaldırma. Yarım işlem Yenile/Tamamla veya açık onayla kaldır ile toparlanır; belirsiz timeout başarı değildir. SDK işlemi iptal edilir; geç kalan sonuç hesap/ev değiştiremez.

## P-EV-45.2 — Kota ve güvenli dosya erişimi
Iowa `us-central1`, Standard; mevcut Frankfurt Firestore taşınmaz. Blaze etkinleştirme/kart kullanıcı adımıdır. Faturalandırma 0 TL garantisi verilmez; bütçe uyarısı harcamayı durdurmaz. Yeni teknik `receiptQuota/global`: uploads:int≤500, bytes:int≤524288000, lastHome/lastExpense/lastUpload:string, updatedAt:timestamp. İlk rezervasyonla atomik artar; asla azalmaz. Bu, proje için ihtiyatlı **toplam yükleme bütçesidir**, anlık kullanılan alan veya aylık Google kotası değildir. Silme bütçeyi iade etmez. Rezervasyon başına max1MiB; yarım rezervasyon da sayılır. Üyeye özel limit gibi gösterilmez. Teknik sayaç ders veri yapısı sayılmaz. İstemci image_picker ile galeriden tek JPEG/PNG seçer, çözünürlüğü en çok1600×3000/kalite75 önerir, son bayt/boyut/tür ve decode kontrolü; okunamayan/büyük dosya reddi. Dosya adı ve kişisel yerel yol backend'e yazılmaz; EXIF alanları ayrıca çıkarılıp veritabanına kaydedilmez. Seçiciden gelen dosyanın bütün EXIF'inin silindiği iddia edilmez. Public URL/getDownloadURL/token paylaşımı yok; authenticated getData, sınırlı oturum belleği; hesap/ev değişiminde içerik atılır. İstek yalnız kullanıcı açınca; otomatik tüm fişleri indirme yok.
- AC-45.4: büyük/boş/yanlış tür, listeleme, overwrite ve metadata/token değiştirme reddedilir; sayaç sahteciliği/azaltma/limit aşımı doğrudan backend'de engellenir.
- AC-45.5: arşiv sahibi okuyabilir ama yazamaz; ayrılan kişi/eski kapanmış grantsiz ev okuyamaz. Storage rules başına en fazla iki Firestore belge yolu; Firestore bütçesi emulator ile doğrulanır.
- AC-45.6: iptal hiçbir uzak kayıt oluşturmaz; yükleme/silme hatası başarı değildir; gerçek indirme olmadan önizleme yok. Hatalı içerik MIME beyanına güvenilerek görüntü sayılmaz. Tek dosya okuma tavanı1MiB; bellekte yalnız mevcut fiş.

## P-EV-45.3 — Ekran ve kapsam izolasyonu
Masraf ayrıntısında sade “Fiş” kartı, açıklayıcı boş/pending/error; ekle/yenile/görüntüle ve creator için açık kaldır onayı. Fiş para transferi/ödeme onayı değildir. Hesap/ev kaybında görüntü kapanır, async sonuç ve picker dönüşü eski kapsama yazamaz. Ev arşivinde ilgili giderin fişi yalnız görüntülenir. Yükleme bütçesi mesajı gerçek sebeple gösterilir; tekrar seçim/tamamlama hataları görünür. 320px/2x okunaklı erişilebilir eylemler.
- AC-45.7: UI yetkileri backend ile uyumlu; isim/rol değiştirmek yetki vermez; ekran iptali dosya/para silmez.
- AC-45.8: UID/kapsam değişiminde geç dönen picker/download/upload sonucu gösterilmez/yazılmaz; kapalı arşiv yalnız okur; boş/eski veri doğru gösterilir.

## P-EV-45.4 — Gerçek kanıt ve teslim
Hedefli domain/VM/widget, gerçek Firestore+Storage demo izin/ret/lifecycle/yarış/kota; etkilenen finans/üyelik/arşiv regresyonu, analiz ve iOS build. Canlı billing/bucket/rules doğrulanmadan canlı tamamlandı denmez. Kişisel kayıtları silmeden güncelle; tek Ali/Saner/Mert manuel paket; onaysız push/sonraki modül yok.
- AC-45.9: test sonucu, başarısız/koşullu kontroller, kaynak→test izi ve kurulum belgeleri dürüst; Storage emulatörü canlı Iowa/billing kanıtı değildir.
- AC-45.10: anlamlı fiş metadata yapısı çalışınca envanter16 yapı/15 ekran olabilir; önizleme modalı yeni ekran sayılmaz. Finans kimlikleri/hesap/ev ayrılığı/hatırlatma korunur.

## Bilinen sınırlar ve kaynaklar
Firestore ready alanı tek başına Storage dosyasının varlığını kanıtlayamaz; uygulama gerçek Storage ACK/metadata/bayt kontrolü yapar. Ayrılma/arşivleme ortasında pending kalabilir; salt okunur arşiv yok dosyayı var saymaz. Kötü niyetli istemcinin kurallara uygun metadata silip dosyayı bırakması mümkündür; harcanmış toplam bütçe geri verilmez, dosyalar public değildir. Rules, MIME içeriğini veya internet indirme trafiği toplamını ölçmez. 500 rezervasyon sınırı Google'a ait sert fatura limiti değildir; fazla okuma/diğer servisler ücret doğurabilir. Functions/LLM/otomatik borç yok.
Resmî: https://firebase.google.com/docs/storage/security/rules-conditions · https://firebase.google.com/docs/storage/flutter/download-files · https://cloud.google.com/storage/pricing#cloud-storage-always-free · https://firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024

Firebase kendi servisinde bearer indirme tokenı üretebilir. Uygulama bunları getDownloadURL ile üretmez/paylaşmaz/saklamaz; indirme authenticated SDK ile yapılır. Daha önce yetkiliyken alınmış dosyayı veya servis tokenını uzaktan geri alma garantisi yoktur. Erişim kaybı testleri yeni kimlik doğrulamalı istekler içindir; bu sınır gizlenmez.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Masrafa özel fiş eki.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-45.1, P-EV-45.2, P-EV-45.3, P-EV-45.4. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-45.1, AC-EV-45.2, AC-EV-45.3, AC-EV-45.4, AC-EV-45.5, AC-EV-45.6, AC-EV-45.7, AC-EV-45.8, AC-EV-45.9, AC-EV-45.10. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-047](../../../dogrulama/DEV-047.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-31 ve EV-41 sonrasında tek ek için rezervasyon, yükleme, doğrulama ve kaldırma kur. EV-47 PDF desteğini ekler.

**Bağlam** · K-09-01 · K-09-02 · K-09-04 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-047](../../kayitlar/DEV-047-gider-fisi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-45.1 | [expense_receipt.dart](../../../../lib/features/receipts/domain/expense_receipt.dart), [firestore.rules 29](../../../../firebase/firestore.rules#L29) |
| P-EV-45.2 | [firebase_receipt_repository.dart](../../../../lib/features/receipts/data/firebase_receipt_repository.dart), [storage.rules 34](../../../../firebase/storage.rules#L34) |
| P-EV-45.3 | [receipt_panel.dart](../../../../lib/features/receipts/presentation/receipt_panel.dart), [receipt_view_model.dart](../../../../lib/features/receipts/application/receipt_view_model.dart) |
| P-EV-45.4 | [receipt_module_test.dart](../../../../test/receipt_module_test.dart), [check_receipt_rules.py](../../../../tool/check_receipt_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-047](../../../dogrulama/DEV-047.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Yarım yüklemeyi hazır gösterme. Ek kaldırma harcanmış kotayı geri vermesin.
