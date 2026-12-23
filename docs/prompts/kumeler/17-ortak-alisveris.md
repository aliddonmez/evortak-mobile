# EV-17 — Ortak alışveriş

21 Aralık 2026 · v1.0 · Koddan önce hazırlanmış yeni Flutter sözleşmesi.
UR-04/06/12; KD-01/05/11/12; EV-13 salt okunur Swift referansı.

## Amaç / bağlam
Evimiz alışverişini güncel doğrulanmış ev üyeleri arasında paylaş. Bana özel JSON ve eski guest/UID kayıtlarını aynen koru. Yeni ortak ürünler yalnız seçili evde doğar; otomatik göç yok. Görev/atama/dönüşüm ayrı sonraki dilimdir.

## Sıralı küçük promptlar — fiilen uygulanacak metin

### P-EV-17.1 — Paket ve revision
ShoppingItem için SDK bağımsız ortak paket oluştur: benzersiz güvenli ID, temiz 1–500 ad/1–200 miktar, bool purchased; state schemaVersion=1/revision>=1. Her değişiklik state revision+1 ve yalnız değişen belgelerin _revision alanını aynı pakette günceller; silme aynı state geçişine bağlıdır. Bozuk snapshot boş başarıya dönüşmez. AC-EV-17.1/2.

### P-EV-17.2 — Firestore adaptörü ve yetki
households/{home}/shopping/{id}, rezerv _state; gerçek zamanlı tek koleksiyon snapshot'ı metadata ile tutarlı okunur. Batch online/offline sıraya girebilir; stale revision paketinin tamamı rules tarafından reddedilir, otomatik eski veriyi yeniden yazma yok. Verified current member şartı her read/write için backend'dedir; şema/alan tipleri/revision/state silme reddi doğrulanır. Context UID ve yalnız Flutter projesine bağlıdır. AC-EV-17.2/3/4.

### P-EV-17.3 — ViewModel ve kaynak yaşam döngüsü
RecordRepository canlı feed uzantısı ile cache/pending/ack/error ayrımını VM'ye taşı. Yerel repository davranışını koru. UID/home/verification değişince eski model ve listener bırakılır, geç sonuçlar yeni alanı etkilemez. Kuyruk sunucuda onaylandı diye gösterilmez; bekleyen pakette ikinci yazı engellenir. Red halinde otomatik retry yok; güncel feed ve anlaşılır hata. AC-EV-17.3/5.

### P-EV-17.4 — Mevcut alışveriş görünümü
Swift görünümünü koruyarak Bana özel/Evimiz gerçek model seçsin. Guest/doğrulanmamış/evsiz/loading/error için açık kapı ve yenileme; kişisel alana dönüş erişilebilir. Ortak editor alanı Evimiz, ürün ekle/düzenle/alındı/yine lazım/sil onayı var. Cache ve bekleyen onay görünür; alan değişiminde açık editor başka eve yazamaz. AC-EV-17.5/6.

### P-EV-17.5 — Kanıt ve kabul
Saf paket, canlı VM ack/ret/cache/late-dispose ve workspace UID/home değişimi, widget kişisel/ortak seçimi; demo rules tüm izin/ret/yarım paket/stale revision/iki hesap yarışı kontrolü. Analyze/full suite, normal imzalı iOS build; gerçek kişisel kayıtlar korunur. Yayın için yalnız yetkili Flutter backend kullanılır; gerçek hesap/ev silme testi yapılmaz. Sonuçlara çalıştırılmayan adımı geçti yazma. AC-EV-17.1…6.

## Ölçülebilir kabul

| AC | Sonuç |
|---|---|
| AC-EV-17.1 | Yeni/düzenleme/toggle/silme aynı ID ve diğer kayıtları korur; hatalı/çift ID/bozuk paket reddedilir |
| AC-EV-17.2 | State+1 / item revision ve atomiklik zorunlu; eksik state, eski revision, bilinmeyen alan ve state delete ret |
| AC-EV-17.3 | Cache, pending ve server ack ayrıdır; red görünür ve ikinci kör yazı yok |
| AC-EV-17.4 | İki güncel üye CRUD yapar; yabancı/unverified/ayrılan/kapalı ev ve kişisel yol erişimi ret |
| AC-EV-17.5 | UID/home değişimi eski ortak listeyi temizler; kişisel JSON paylaşılmaz/değişmez; geç cevap görünümü geri getirmez |
| AC-EV-17.6 | Mevcut tasarımda Evimiz CRUD, onay iptali, gate/retry ve durum metni işlevsel; canlı iki hesap kabulü ayrıca kaydedilir |

## Çıktılar / kapsam dışı
lib/features/shopping/domain/shared_shopping.dart; shopping/data adaptörü; core repository/VM feed; app shared workspace/bağlantı; shopping UI ve SwiftStyle RecordEditorHeader için geriye uyumlu cancelLabel (pending=Kapat); firebase/firestore.rules; test/shared_shopping_test.dart ve demo harness; güncel modül/veri/yetki/eşleştirme/sonuç.
Görev paylaşımı, sorumlu/üstlenme, push, finans, Android Firebase, kişisel bulut eşitleme ve Swift değişikliği kapsam dışıdır. Offline yeni ev oluşturma yok. Cache authorization yerine geçmez; offline gönderinin sonucu sunucuda belli olur.
