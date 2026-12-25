# EvOrtak — Prompt Driven Development yöntemi

Bu klasörün ürün sözleşmesi ve promptları geliştirmede tek doğruluk kaynağıdır. Sıra: analiz → mimari/veri/UI/yetki → ilgili küçük prompt ve AC → kod üretimi → inceleme/test → iz kaydı. Değişiklikte önce ilgili prompt sürümü ve kabul koşulu güncellenir.

## Öğretmen örneğinin dosya düzeni
Her kümede Amaç, Bağlam, Sıralı küçük promptlar, Kabul kriterleri, Çıktılar ve Kapsam dışı başlıkları bulunur. Küme bağlamı tüm küçük promptlara dahildir. P-FL-XX.n tek sorumluluk taşır; model, saf kural, veri adaptörü, VM, UI ve test adımları sıralanır. Bir sonraki bağımlılık üretilmeden kullanılmaz. Kümenin bütün promptlarını tek belirsiz “uygulamayı yap” komutuna dönüştürme.

## Adım döngüsü
1. İlgili UR/K/DR ve FL bağımlılıklarını oku; sadece ortak bağlam + o adımın kapsamı.
2. P kimliği/sürümünü kayıt altına al; sonra istenen çıktıyı üret.
3. Yeni geliştirmede kullanılan prompt/AC kimliğini kaynak ve testle ilişkilendir. Mevcut kaynakta P-EV, testlerde AC-EV/AC49 gibi özgün kimlikler korunur; güncel FL karşılığı 08 belgesindeki eşleştirmeyle gösterilir. Sırf kimlik değiştirmek için eski kod/testleri yeniden yazma.
4. Domain, widget/SDK ayrımı; kalıcılık; yetki; iptal; offline; loading/error/empty; responsive kontrolü.
5. Değişen alanda anlamlı unit/widget/backend testlerini ve flutter analyze çalıştır. Son bütünlük kapısında tam regresyon/gerçek cihaz.
6. Gerçek değişen dosyalar, test komutu, ortam, gözlenen sonuç ve kalan koşulu kaydet. Beklenen senaryo çalıştırılmış sonuç değildir.

## Kayıt şablonu

| P/sürüm | UR/K/DR | AC | Kaynak dosyası | Test ve ortam | Komut | Gözlenen sonuç | Eksik/sonraki adım |
|---|---|---|---|---|---|---|---|
| Uygulanan adım | İlgili şart | Gerçek koşul | Değişen gerçek dosya | Test adı/cihaz | Çalıştırılan komut | Gerçek çıktı | Varsa engel |

## Geliştirmede belge ve prompt bağlamı
01…06 belgeleri ürün, mimari, veri, ekran ve yetki sözleşmesini; bu belge geliştirme yöntemini; FL-00 ortak kuralları ve diğer kümeler sıralı küçük adımları tanımlar. İlgili kümenin tüm bağlamı prompta dahildir. Önceki adımda üretilen kod sonraki adımın bağlamıdır. Prompt sürümleri, ürün kararları, kaynak ve test sonuçları izlenebilir tutulur. Firebase/Apple yerel ortamı yetkili geliştirici tarafından hazırlanır; eksik ortam çalışma başarısı olarak gösterilmez.

## Kontrol ve değişiklik yönetimi
Başarısız AC'de ilgili küçük prompt/AC sürümü güncellenip dar düzeltme yapılır; geçmiş sonuç silinmez. Sır, gerçek hesap verisi veya üretim verisi test fixture'ı olmaz. Gerçek repository/backend ve fiziksel cihaz gerektiren kabulü mock widget ile kapanmış sayma. Fiyat, deploy, push ve öğretmen kabulü için varsayımsal başarı yazma.

## Sözleşme kimliği ve gerçek süreç kaydı
FL-00…21 güncel ürün sözleşmesinin konu düzenidir. Bu kimliklerin kaynakta geçmişte kullanıldığı varsayılmaz. Gerçek geliştirme girdileri `docs/prompts/DEV-*.md`, o adımın EV kümesi, kod/testteki özgün kimlikler ve `docs/dogrulama/DEV-*.md` sonuçlarıyla izlenir. 08 belgesi bu iki kimlik düzenini bağlar. Kayıtta “koddan önce” açıklaması ile bağımsız sürüm geçmişi kanıtı aynı şey değildir; aynı toplu commit içindeki prompt ve kod tek başına zaman sırasını kanıtlamaz. Sonradan dosya tarihi, geçmiş prompt veya sonuç değiştirilmez. Bundan sonraki değişiklikte ilgili sözleşme ve küçük prompt önce güncellenir.
