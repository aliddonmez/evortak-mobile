# Gider fişi — DEV-047

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../prompts/Rules/general_rules.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.
Tek teknik sözleşme: [EV-45](../prompts/Modules/Expenses/authz.md#ev-45). Kullanıcı yalnız fişi seçti; görev fotoğrafı, OCR/LLM, otomatik masraf oluşturma yok.

Masraf ayrıntısındaki Fiş kartı: creator tek JPEG/PNG≤1MiB ekler, aktif üyeler görüntüler; yalnız creator açık onayla kaldırır. Ev arşivindeki giderin fişi yalnız gerçek arşiv sahibi tarafından okunur. İptal, boş/eski veri, yarım yükleme ve bağlantı hatası görünür. Para tutarı, ödeme onayı veya finans geçmişi değiştirilmez.

Storage Iowa (`us-central1`) Standard eşdeğeri REGIONAL API sınıfıyla doğrulandı; mevcut Firestore Frankfurt kalır. Proje genelinde toplam500 rezervasyon/500MiB ihtiyatlı bütçe; silme ve yarım işlemler harcanmış hakkı geri getirmez. Google aylık kotası veya sert fatura limiti değildir. Authenticated SDK, tek mevcut görselin oturum belleği; getDownloadURL/public paylaşım akışı yok. Firebase'in servis indirme tokenı ve önceden indirilmiş kopyaları uzaktan geri alma garantisi yoktur.

[Gerçek kontrol/canlı kanıt](../dogrulama/DEV-047.md) · [Canlı kurulum](../teslim-belgeleri/09-dogrulama-ve-calistirma.md) · [Tek manuel paket](../dogrulama/FIS-MANUEL-TESTLER.md). Canlı billing/bucket/rules tamamlandı; gerçek fiş manuel kabulü beklenir. Sonraki modül/push yetkili değildir.


## DEV-048 — Fiş görünürlüğü
[EV-46](../prompts/Modules/Expenses/base.md#ev-46) görünürlük güncellemesi: fiş tutarın altında, kaldır menüde; yeni giderde varsayılan-kapalı ACK sonrası seçici. Liste işareti gerçek ready metadata sorgusundan;500 sınır ve tek abonelik, otomatik dosya indirme yok. [Gerçek sonuç](../dogrulama/DEV-048.md). EV-45 veri/para/kota yaşam döngüsü aynı; DEV-047 manuel kabul geçti, yeni4 kontrol bekler.


## DEV-049 — Masraf belgesi ve inceleme
Kullanıcı eki Belge (fiş/fatura/JPEG/PNG/PDF) yaptı. Eski teknik dosya/yol adları uyumluluk için kaldı. [Güncel EV-47](../prompts/Modules/Expenses/base.md#ev-47) ve [DEV-049](../dogrulama/DEV-049.md) esas: tek≤1MiB/PDF20sayfa, Fotoğraflar/Dosyalar, yerel iOS PDFKit, tam ekran dokunmatik inceleme.16/15 aynı; yeni4 kabul bekler. EV-45/46 önceki dilim sözleşmeleridir; para/yetki/kota yaşam döngüsü sürer.


## DEV-050 — Belge kaldırma görünümü
Belge kaldırma onayı alttan CupertinoActionSheet, kırmızı destructive eylem ve ayrı Vazgeç ile diğer silme görünümleriyle eşlendi. Veri/yetki/para aynı. [DEV-050 hedefli kanıt](../dogrulama/DEV-050.md).

DEV-050 v1.1 / AC48.5: köşeli kaldır menüsü yuvarlatıldı; mevcut2 hedefli kontrol geçti.49/186/328;16/15 aynı. [Kanıt](../dogrulama/DEV-050.md).
