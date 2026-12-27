# EV-47 — Fiş/fatura/belge ve tam ekran inceleme
DEV-049 v1.0 · Koddan önce. Kullanıcı eki yalnız fişle sınırlamayıp fatura/belge olarak genişletmeyi ve telefonda dokunarak/parmakla büyütüp küçültmeyi istedi. UR-09, DR-05…08, hocanın küçük PDD/AC yöntemi, MVVM+Repository ve önceki kararlar esas. HTML yardımcı hiyerarşi; görev fotoğrafı/OCR/LLM/otomatik para kaydı yok.

## P-EV-47.1 — Dar belge kapsamı ve uyumluluk
Masraf başına **tek ek**,1…1048576 bayt, JPEG/PNG veya PDF. PDF20 sayfaya kadar, şifreli/kilitli veya okunamayan belge reddi; Word/Excel/ZIP/çoklu ek/dışa aktarma yok. PDF dosya adı/uzantısına güvenmeden header+yerel PDFKit parse/sayfa kontrolü; görsel gerçek codec doğrulaması. Seçim yalnız kullanıcı eylemi: Fotoğraflardan veya Dosyalardan. Galeri iptali/dosya iptali uzakta kayıt açmaz. Galeri mevcut1600×3000/75 sıkıştırma; dosyadan alınan PDF/görsel baytları yeniden yazılmaz,1MiB üstü reddi. Orijinal dosya adı/yol ayrı metadata olarak yüklenmez.

Aynı gerçek `expenseReceipts/{expense}`/Storage `receipts/.../image` yolları, schemaVersion1/11 alan/UUID/path ve pending-ready-deleting yaşam döngüsü korunur. Teknik eski Receipt isimleri compatibility adıdır; yeni iş yapısı sayılmaz. Yalnız contentType enum'una application/pdf eklenir. Eski JPEG/PNG değişmeden okunur; kaynak gider/para/geçmiş taşınmaz/silinmez. Eski uygulama PDF'yi anlayamazsa hata verir, boş sayıp üzerine yazamaz. Toplam500 rezervasyon/500MiB bütçe ve creator/aktif üye/arşiv okuyucu yetkileri aynı; çoklu dosya yok.
- AC-47.1: PNG/JPEG/PDF, boş/1MiB üstü/yanlış tür/yanıltıcı uzantı/bozuk/şifreli/>20sayfa PDF seçimi; iptal/okuma hatası başarı değildir. File-selector asıl dosyayı silmez/değiştirmez.
- AC-47.2: eski resim ve mevcut11 alanlı metadata/ID/para kayıtları aynı; PDF MIME yalnız doğrulanmış niyet/başarılı Storage ACK akışında; backend dosyanın gerçek PDF içeriğini kanıtlayamaz, yerel parser reddi ve viewer error vardır.
- AC-47.3: native/picker geç döndüğünde hesap/ev kaybı eski kaynağa yükleme veya görüntü açamaz; kullanıcı seçimi olmadan dosya tarama/otomatik yükleme yok.

## P-EV-47.2 — Yerel görüntüleme
Tek “Belge” kartı; resim/PDF bilgisi, Belge ekle/Belgeyi görüntüle, seçenek menüsünde creator kaldır/onay. Form/listedeki fiş etiketleri belge olur; gerçek ready sorgusu aynı. Dokununca tek tam ekran inceleme görünümü. Resimde pinch/pan, çift dokunma ile3x/normal, sıfırla; küçük ekrana sığdırma. iOS PDFKit ile PDF sayfalarında kaydırma ve pinch zoom; belge bytes bellekten, public URL/harici web viewer/LLM yok. PDF iOS hedefinde desteklenir, Android PDF uygulandı sayılmaz. Yeni bağımsız öğretmen ekranı diye sayılmaz: mevcut ekin inceleme durumu.
- AC-47.4: gerçek resim seçimi/gösterim yalnız kullanıcı basınca; tam ekran aç/kapat, çift dokunma ve pinch matris ölçeği değişir, pan/sıfırla çalışır;320px/2x erişilebilir.
- AC-47.5: gerçek PDF yerel PDFKit view'a bytes olarak gider; çok sayfa kaydırma/zoom, okunamazsa açık hata; plaintext public link/disk indirme/URL paylaşımı yok. iOS build ve gerçek platform parser testi kanıtı, cihaz pinch kabulü ayrı.
- AC-47.6: scope kaybında resim/PDF görünümü kapanır/temizlenir; kapalı ekran arka planında eski bytes kalmaz (ImageCache evict/UIView dispose); arşiv panelinden açılan viewer yalnız okur.

## P-EV-47.3 — Sunucu ve kota
Firestore/Storage MIME enum JPEG/PNG/PDF; haklar, boyut, nonce, status, quota, read/list ve silme şartları aynen. Backend MIME beyanını inceler, belge semantiğini atteste etmez. Native geçersiz dosyayı göndermeden reddeder, yanlış beyanla atılmış dosyada viewer hatası. Eski finans/üyelik şemasına ek alan yok. Dosya seçimi için resmî Flutter file_selector; PDF için Apple PDFKit (yeni ücretli SDK yok).
- AC-47.7: doğrudan demo backend gerçek PDF bayt upload/get/delete ve eski PNG/JPEG korumaları, rol/ev/verified/nonce/boyut/type/ready-list/arşiv; aynı1MiB/500 bütçe. Eski pending yarım işlem uyumlu.
- AC-47.8: gerçek PDF+görsel başarı/hata/iptal iş akışı ve parser/VM/Widget hedefli test; para payload/tek masraf/ACK sonrası seçici aynı. Geniş finans/OS testleri gereksiz tekrarlanmaz.

## P-EV-47.4 — Kanıt/teslim
- AC-47.9: PDD→kaynak→test, ilgili UR/ekran/yetki/modül/karar kaydı güncel; native normal imza/Keychain ve kaldırmadan güncelleme/kişisel hash korunur; canlı exact MIME farkı ve release doğrulanır. Ücretli ürün/Storage konumu/kart veya otomatik push yok.
- AC-47.10: tek kısa Ali yönetici/Saner-Mert üye manuel paket; belge/PDF/gallery/zoom/iptal sonucu beklenir.16 yapı/15 ekran aynı;48 küme/184P/323AC. Eski koşullu kabuller veya öğretmen final kabulü otomatik kapanmaz. GitHub push ayrıca onay bekler.

Resmî API dayanağı: https://pub.dev/packages/file_selector · https://developer.apple.com/documentation/pdfkit/pdfview.md

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Fiş/fatura/belge ve tam ekran inceleme.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-47.1, P-EV-47.2, P-EV-47.3, P-EV-47.4. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-47.1, AC-EV-47.2, AC-EV-47.3, AC-EV-47.4, AC-EV-47.5, AC-EV-47.6, AC-EV-47.7, AC-EV-47.8, AC-EV-47.9, AC-EV-47.10. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-049](../dogrulama/DEV-049.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-46 üzerine JPEG, PNG ve şifresiz 1–20 sayfalık PDF için 1 MiB sınırını koru. Yakınlaştırma ve erişim kaybında kapanışı denetle.

**Bağlam** · K-09-01 · K-09-02 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-049](kayitlar/DEV-049-masraf-belgesi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-47.1 | [expense_receipt.dart](../../lib/features/receipts/domain/expense_receipt.dart), [gallery_receipt_picker.dart](../../lib/features/receipts/data/gallery_receipt_picker.dart) |
| P-EV-47.2 | [document_viewer_page.dart](../../lib/features/receipts/presentation/document_viewer_page.dart), [receipt_view_model.dart](../../lib/features/receipts/application/receipt_view_model.dart) |
| P-EV-47.3 | [firestore.rules 25](../../firebase/firestore.rules#L25), [storage.rules 25](../../firebase/storage.rules#L25) |
| P-EV-47.4 | [expense_document_test.dart](../../test/expense_document_test.dart), [check_document_rules.py](../../tool/check_document_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-049](../dogrulama/DEV-049.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Şifreli veya 20 sayfayı aşan PDF’yi kabul etme. Seçim iptalinde masrafı silme.
