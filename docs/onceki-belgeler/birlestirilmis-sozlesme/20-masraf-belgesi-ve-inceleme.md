# FL-20 — Fiş, fatura, belge ve dokunmatik inceleme

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Masrafın tek özel ekini güvenli, görünür ve gerçek dosya yaşam döngüsüyle tamamla.

## Bağlam
Gereksinim:UR-09; K-09-01…04; DR-02/05/06. Önkoşul:FL-01/03/13/19. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

D16 households/{home}/expenseReceipts/{expense}: tam11 alan schemaVersion1, homeID, expenseID, creatorUID, uploadID, path, contentType, status, size, createdAt, updatedAt; String kimlikler, UUID uploadID, int size1…1048576, sunucu Timestamp. Path=receipts/{home}/{expense}/{uploadID}/image sabit nesne adı; PDF için de aynı, image adını yeni yola taşıma. contentType image/jpeg, image/png, application/pdf. Tek ek, pending→ready veya pending/ready→deleting→metadata silinmiş; diğer alan immutable. Eksik metadata belge eklenmemiş, eski görsel aynı; legacy/malformed hata boş sayılmaz.
Yalnız gider creator aktif, doğrulanmış üye iken ekle/kaldır, owner ayrıcalığı yok; aktif, doğrulanmış üyeler ve gerçek arşiv grant sahibi tekil okur. Arşivde yazı yok. Kaynak gider/para/history hiçbir ek işleminde değişmez. UID/home scope her async seçim/upload/download/viewer aşamasında sabit. Eski uploadID yeni belgeye dokunamaz, overwrite yok.
Teknik receiptQuota/global:uploads int≤500, bytes int≤524288000, lastHome, lastExpense, lastUpload, updatedAt. Rezervasyon metadata+quota artışı atomik; asla azalmaz. Toplam proje ömür boyu yükleme bütçesi, Google aylık kotası/depolanan alan veya sert fatura limiti değil; yarım rezervasyon da harcar, silme iade etmez. Konum Iowa/us-central1 Standard ve Firestore Frankfurt ayrı; aktif faturalandırma/CloudStorage kullanıcı kurulumudur,0 ücret garantisi yok.
İki servis atomik değil: metadata rezervasyonu→SDK upload ACK+metadata eşleşmesi→ready. Delete onay→deleting marker→dosya delete ACK/404→metadata delete. Yarım iş Yenile/Tamamla veya açık kaldır ile toparlanır; timeout/late sonucu başarı sayılmaz. Dosya fiziksel kaldıysa backend bunun silindiğini kanıtlayamaz, olası yetim özel nesneler/kota sınırı açıklanır; keyfi data-loss cleanup yok.
Picker yalnız kullanıcıyla Fotoğraflardan veya Dosyalardan. Fotoğraf JPEG/PNG en çok 1600×3000/kalite75, son baytlar katı boyut/header+gerçek görsel codec; dosyadan JPEG/PNG/PDF baytları değiştirilmez. PDF header+yerel PDFKit parse, şifresiz 1…20 sayfa; bozuk/şifreli/>20 sayfa/>1 MiB/yanıltıcı uzantı reddi. Dosya adı/yerel yol/ayrıştırılmış EXIF backend'e kaydedilmez; tüm EXIF silindi garantisi yok. PublicURL/getDownloadURL/harici web görüntüleyici/paylaşma yok; authenticated getData ve sınırlı oturum belleği. Eski yetkiliyken alınmış dosya/token uzaktan geri çağrılır denmez. MIME backend beyanı gerçek PDF semantiğini kanıtlamaz; yerel parser+viewer hatası gerekir.
Görünür UI: E11 tutar/durum özetinin hemen altında tek Belge kartı (soft zemin veya ince accent kenar, belge simgesi/Belge başlığı/kısa açıklama); boşta Belge ekle, ready Belgeyi görüntüle, pending gerçek durum+yenile. Creator için üç nokta→tek sade kart zeminli popup,16 px köşe/18 px ince çöp simgesi/15 px normal metin/48 px dokunma satırı/hafif gölge; renkli iç kutu/kalın kırmızı blok yok. Kaldır→alttan CupertinoActionSheet korunan masraf/geçmiş ve harcanmış bütçe açıklaması, kırmızı Belgeyi kaldır, ayrı Vazgeç. E10 yalnız yeni giderde “Kaydettikten sonra belge ekle” varsayılan kapalı geçici form tercihi; başarılı server ACK→ayrıntı→kaynak picker bir kez. Seçim iptali gideri geri almaz/kopyalamaz.
E09 küçük belge işareti yalnız gerçek ready ID. Tek expenseReceipts where status==ready limit500 metadata aboneliği; her build veya her gider için ayrı sorgu yok, otomatik görsel indirme yok. Firestore list yalnız aktif, doğrulanmış üye + ready + limit1…500; arşiv koleksiyon listesi kapalı, tekil get açık grant uyarınca. Bilinmeyen/error simge yok demek kesin belge yok değil.
Viewer mevcut ekin durumudur, yeni öğretmen ekranı diye sayılmaz. Resim tam ekran pinch1…6x/pan, çift dokunma 3x/normal, Görseli sığdır; decode belleği 1600×3000 fit ile sınırla. PDF iOS PDFKit UIView bytes bellekten, çok sayfa kaydır/pinch; başarısızlık açıklanır. Scope kaybında viewer temizlenir/native view dispose/ImageCache evict; uygulama diske indirme/webURL yok.

**Platform sözleşmesi:** Flutter data adaptörü platform kanalıyla yalnız belge baytlarını, MIME türünü ve doğrulama/görüntüleme isteğini iletir. iOS PDFKit şifre/sayfa/parse denetimini ve yerel görünümü sağlar; domain veya widget Firebase erişmez. Kullanıcıya Fotoğraf Arşivi izin açıklaması Türkçe gösterilir. Desteklenmeyen platformda açık kullanılabilirlik hatası, başarısız parse'da yeniden seçme sunulur. Uygulama özel belgeyi genel indirme bağlantısına dönüştürmez.

## Sıralı küçük promptlar

### P-FL-20.1 — Belge domain ve doğrulayıcı

```text
ExpenseDocument/ExpenseReceipt katı şema/bytes/MIME/nonce/size/PDF koşullarını kur. Gallery/file_selector portları ve iOS PDFKit parser/repository capability. Eski Receipt sınıf/yol adları teknik uyum, işlevaynı; eskiresimler korunsun.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-20 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-20.2 — İki servis lifecycle ve rules

```text
Firestore rezervasyon+toplamkota veStorage intent/creator/status/nonce/read/size/MIME kuralları; Storagebaşına en çok iki Firestore get sınırında home+intent/grant bağını tasarla. Upload/delete gerçek SDK ACK; yarım hata explicitretry. Aynıfonksiyonu finans mutasyonu gibi gösterme, ana expense değişmesin.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-20 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-20.3 — Belge kartı, hazır işareti ve ACK seçicisi

```text
E11 üst özette görünür Belge kartı, creator menüsü ve aynı onay akışını; E10 isteğe bağlı kaydet-sonrası bir kez picker'ı bağla. E09 ready işareti tek boundedmetadata query'den, otomatik image indirmesi yok. İptal/ACK öncesi/scope kaybında ikinci gider veya eski hesaba upload başlamasın.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-20 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-20.4 — Tam ekran resim/PDF inceleme

```text
ImageViewer pinch/pan/çift dokun3x-normal/sığdır ve boundeddecode; PDFKit UIView yalnız bellek bytes ile çok sayfa/zoom. Tam ekran kapatma ve scope kaybında native/cache temizliği; publicURL/webviewer/dışaaktarma yok. Hata okunamadı olarak görünür, belge yok diye üzerine yazılmaz.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-20 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-20.5 — Dosya ve backend doğrulaması

```text
Gerçek sentetikPDF/PNG baytları ile Firestore+Storage demo testlerinde yetki, boyut, type, nonce, overwrite, totalquota, ready query, arşiv read-only, yarım retry veiki upload yarışı doğrula. Görsel zoom/çift dokunma/cancel/UID scope widget ve native PDF parse ayrı; gerçek telefonda PDF Dosyalar sağlayıcısı/pinch ayrı manuel kabul. Eski finans rules vepara kaynakları değişmemeli.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-20 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-20.1:** Her masrafa tek1 MiB JPEG/PNG/PDF, PDF en çok20 şifresiz sayfa; iptal/dosya okuma hatası uzakta ek oluşturmaz.
- **AC-FL-20.2:** Creator ekler/kaldırır, diğer üyeler okur, arşivreadonly; başkaev/anonim/unverified/oldnonce/overwrite ret.
- **AC-FL-20.3:** Rezervasyonlar 500/500MiB sınırında atomik; silme kotayıazaltmaz; ana expense/borç/history aynıdır.
- **AC-FL-20.4:** Ready yalnızuploadACK sonrası; pending/delete yarım hatası gerçek retry ile toparlanır; geç scope yeni UID'ye yazmaz.
- **AC-FL-20.5:** Belge kartı özetin altında, ready simge tek metadata query; görseller yalnız basınca indirilir, form ACK öncesi picker açılmaz.
- **AC-FL-20.6:** Resim pinch/pan/3x/normal/sığdır ve PDF çok sayfa kaydır/zoom gerçek telefonda çalışır; kaldır iptali hiçbir şey silmez.

## Çıktılar
- `lib/features/receipts/`
- `lib/features/expenses/presentation/`
- `ios/Runner/`
- `firebase/firestore.rules`
- `firebase/storage.rules`
- `test/receipt_module_test.dart`
- `test/receipt_visibility_test.dart`
- `test/expense_document_test.dart`
- `tool/check_receipt_rules.py`
- `tool/check_receipt_badge_rules.py`
- `tool/check_document_rules.py`
- Gerçek iOS cihaz gözlem kaydı ve platform entegrasyonu.

## Kapsam dışı
Çoklu ek, Word/Excel/ZIP, OCR/LLM, otomatik gider, genel download URL, gerçek ücret garantisi; belge viewer'ı yeni bağımsız ekran sayma.
