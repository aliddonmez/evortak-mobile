# FL-09 — Kişisel ve ortak alışveriş

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Ürün/miktar, alınma ve üstlenme durumlarını iki kaynakta doğru yönet.

## Bağlam
Gereksinim:UR-06; DR-04/05/06. Önkoşul:FL-00…04/07. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

ShoppingItem:id, name trim1…500 UTF16, quantity trim1…200 UTF16, purchased bool; ortak wire ayrıca optional claimedBy UID/null ve _revision. Kişisel JSON yalnız4 eski alan; eski ortak claimedBy yokken null. Yeni ürün UUID, purchased=false, claim=null; miktar varsayılan1 adet. Edit id/purchased/claim korur; eksik/stale kayıt ret. Alındı veya Yine lazım aynı id/miktar, kopya yok. Her güncel verified üye ortak ürünü alındı yapabilir; satın alınca claim temiz, yeniden açınca da null. Boş ürünü yalnız self üstlenir; release yalnız kendi claim'i, başkasını devralma veya edit ile claim silme yok. Üstlenme satın alma değildir.
E03 üstte Alışveriş ve gerçek alınacak/alınmış sayıları; Evimiz/Bana özel; Yeni ürün; Alınacaklar ve Daha önce alınanlar bölümleri. Kart ad/miktar ve ayrı Üstlenen/Ben üstleniyorum/Üstlenmeyi bırak; purchase tap ayrı. Menü Düzenle/Sil, açık onay. E04 ad+miktar+alan gösterimi, Vazgeç/Ekle/Kaydet, klavye boşluğu; hata formu kapatmaz. Ortak alan gate kişisel ürün sızdırmaz.

## Sıralı küçük promptlar

### P-FL-09.1 — Model ve saf geçişler

```text
ShoppingItem/ShoppingViewModel'e ekle/edit/sil/purchase/reopen/claim/release kurallarını koy. Kişisel ve ortak codec'ler açık ayrı; stale edit sadece isim/miktar değil purchased/claimedBy değişimini de denetlesin.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-09 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-09.2 — Ortak alışveriş adaptörü

```text
FL-07 revizyon altyapısını shopping'e bağla, backend self claim/release/actor ve purchase shape koşullarını doğrulasın.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-09 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-09.3 — E03/E04 alışveriş arayüzü

```text
FL-01 ve yukarıdaki liste/form hiyerarşisini uygula. Üstlenen ve ayrı claim/release eylemi satın alma tap alanından ayrıdır; başka kişinin claim'inde devralma yok. Alındı/Yine lazım, menü/silme onayı ve alan gate gerçek VM'ye bağlı; kişisel kayıt ortak gibi gösterilmez.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-09 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-09.4 — İki kaynak ve yarış kontrolleri

```text
İki hesap aynı boş ürünü üstlendiğinde tek kişi kalsın; eski revision edit/purchase ret, yeni server feed toparlansın. Ad/miktar boş/aşırı ret, save hata rollback, aynı id/miktarla Yine lazım, form iptali ve320/2x testleri yap.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-09 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-09.1:** Alındı→Yine lazım aynı id ve miktarı korur, tekrar ürün üretmez.
- **AC-FL-09.2:** Ali üstlenirse Saner de Ali adını görür; Saner claim'i devralamaz ama ürünü alındı yapabilir.
- **AC-FL-09.3:** İki claim veya edit yarışında tek revision kabulü, iki cihaz aynı son veri; ret açık.
- **AC-FL-09.4:** Guest/UID JSON ile ortak veriler ayrı; kişisel formuna ortak claim alanı yazılmaz.

## Çıktılar
- `lib/features/shopping/`
- `lib/app/shared_shopping_workspace.dart`
- `firebase/firestore.rules`
- `test/shared_shopping_test.dart`
- `test/shopping_participation_test.dart`
- `test/personal_flows_test.dart`
- `tool/check_shopping_rules.py`
- `tool/check_shopping_participation_rules.py`

## Kapsam dışı
Kişisel online eşitleme, ürün fiyatından otomatik gider, stok/market entegrasyonu.
