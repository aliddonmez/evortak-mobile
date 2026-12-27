# EvOrtak — Alışveriş

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · 21 Aralık 2026 · Mevcut koddan geriye dönük tamamlanmış modül sözleşmesi. UR-06; EV-05.

## Amaç, model ve validasyon

ShoppingItem: id:String, name:String, quantity:String, purchased:bool. name trim sonrası 1–500, quantity trim sonrası 1–200 UTF-16 birimidir. Miktar serbest metindir; sayısal birim dönüşümü veya toplam hesabı mevcut değildir. Formun varsayılan miktarı “1 adet”; kayıt sırasında hem alan hem ViewModel doğrulaması vardır.

## Akış sözleşmesi

| İşlem | Giriş / önkoşul | Çıktı | Hata / iptal |
|---|---|---|---|
| Listele | Seçili kişisel kaynak yüklenmiş | purchased=false Alınacaklar; true Daha önce alınanlar | Boş gruplar uygun boş durum; okuma hatasında yeniden dene |
| Ekle | Geçerli name/quantity | Yeni UUID, purchased=false; save sonrası liste | Boş/uzun giriş hata; iptal dosyaya yazmaz |
| Düzenle | id mevcut | id ve purchased korunur; ad/miktar değişir | Silinmiş ürün hatası; save hatasında değer/form korunur |
| Alındı | id mevcut | Aynı id/name/quantity; purchased=true | Yazma hatasında eski durum |
| Geri al / Yine lazım | id mevcut | Aynı kayıt purchased=false; eski miktar korunur | Yeni kopya oluşturulmaz |
| Sil | UI onayı | Yalnız seçili id kaldırılır | Vazgeç etkisiz; save hatası başarı sayılmaz |

Kayıtlar aynı anda ikinci değişikliğe kapalıdır. Ortak sekme kişisel ürünleri göstermez; EV-17 ile ortak backend bağlandı. Doğrulanmış güncel ev üyesi ortak ekleme yapabilir. Hesap değişince açık editör önceki kaydı yeni hesaba yazamaz. 320 piksel ve klavye açıldığında kompakt formun genişlemesi widget testindedir.

## Katman, çıktılar ve kabul

[ShoppingViewModel](../../lib/features/shopping/application/shopping_view_model.dart), [ShoppingPage](../../lib/features/shopping/presentation/shopping_page.dart), [ShoppingItem](../../lib/features/shopping/domain/shopping_item.dart). JSON erişimi repository'dedir. AC-EV-05.1…5 ve [mevcut test envanteri](../onceki-belgeler/PDD-ESLESTIRME.md); DEV-001…005 ve kişisel manuel kabul tarihsel kanıttır. Ortak üstlenen kişi alanı Flutter modelinde yoktur; K-06-03 tamamlanmış değildir. Swift'teki ortak alışveriş ayrı [referans modülünde](../onceki-belgeler/yardimci-referanslar/ortak-veri-referansi.md) açıklanır.


[Veri modeli](../onceki-belgeler/04-veri-modeli.md) · [Yetki](../onceki-belgeler/06-yetkilendirme.md) · [Kabul matrisi](../onceki-belgeler/KABUL-MATRISI.md) · [Belge kapsamı](../onceki-belgeler/GERIYE-DONUK-TAMAMLAMA.md)

## EV-17 — ortak alışveriş sözleşmesi

Kişisel alan eski JSON repository'sinde kalır. Evimiz, SharedShoppingWorkspace tarafından UID+home bazlı ayrı ShoppingViewModel/FirestoreShoppingRepository kullanır. Oturum/ev değişince eski model/listener kapanır ve navigator eski editörü bırakır. Başka hesaba/ev yoluna yazı yeniden hedeflenmez. Evsiz/guest/unverified durumda ortak yazma açılmaz; retry ve kişisel alana dönüş vardır.

`households/{home}/shopping/{id}` ürünleri ve aynı koleksiyondaki `_state` tek snapshot ile okunur. State `schemaVersion=1,revision>=1`, boş yeni koleksiyon rev=0 kabul edilir. Her değişiklikte state+1 ve yalnız değişen ürünlerin `_revision` değeri aynı batch'tedir. Diğer ürünler yazılmaz; delete de state artışına bağlıdır. Sunucu stale revision paketini tamamen reddeder; otomatik kör retry yoktur. İki farklı ürünü değiştiren eşzamanlı paketler de aynı koleksiyon sürümünde çakışabilir.

Firestore mobil yerel kuyruğu kullanılır. `hasPendingWrites` sunucu onayı değildir; UI bekliyor metni ve ikinci yazı kilidi gösterir. Editör bekleyen yazıda Kapat ile kapanabilir: bu düğme zaten kuyruğa alınmış paketi iptal etmez; yalnız formu kapatır. Apple SDK'nın kalıcı kuyruğunun uygulama kapat-aç ve gerçek iki hesap davranışı manuel kabulde ayrıca bekler. Cache boşluğu üyelik yetkisi değildir. Erişim hatası okunamayan kaydı boş listeye dönüştürmez; yazma kapanır ve kişisel alana dönüş erişilebilir.

[EV-17 sözleşmesi](../prompts/17-ortak-alisveris.md), [gerçek sonuç](../dogrulama/DEV-019.md), [manuel testler](../dogrulama/ORTAK-ALISVERIS-MANUEL-TESTLER.md). Ortak görev, alışveriş üstlenen kişi ve kişisel bulut göçü bu dilimde yoktur.


## DEV-020 altyapı notu

EV-17'de kabul edilen shopping yolu/alanları ve kullanıcı davranışı korunur. FirestoreShoppingRepository şimdi household/data'daki ortak FirestoreRecordRepository'ye ince codec wrapper'ıdır; SharedShoppingWorkspace ortak app lifecycle'ına typed wrapper'dır. Bu yeniden kullanım tasks verisini shopping'e taşımaz. İlk await öncesi revision sabitlemesi ve sync feed stale kayıt rebase riskini kapatır. Yeni görev regresyonunda eski alışveriş testleri yeniden koşulur; önceki kullanıcı kabulü yeni kodun tüm cihaz kabulü diye genişletilmez.

## DEV-028 — alışverişi üstlenen kişi
Optional claimedBy, self claim/release, edit koruma ve purchase/reset claim temizliği eklendi. Kişisel JSON değişmez, eski shared wire null okunur. UI adları güncel üyelerden, yetki backend'den gelir. [EV-26](../prompts/26-alisveris-ustlenme.md), [hedefli sonuç/yayın ve manuel sınır](../dogrulama/DEV-028.md).
