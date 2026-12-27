# EvOrtak — Prompt Driven Development yöntemi

Analiz/tasarım sözleşmesi bu klasörde; tek ana prompt bankası [docs/prompts/](../prompts/README.md) altındadır. Sıra: analiz → mimari/veri/UI/yetki → ilgili küçük prompt ve AC → kod üretimi → inceleme/test → iz kaydı. Değişiklikte önce ilgili prompt sürümü ve kabul koşulu güncellenir.

## Öğretmen örneğinin dosya düzeni
Her kümede Amaç, Bağlam, Sıralı küçük promptlar, Kabul kriterleri, Çıktılar ve Kapsam dışı başlıkları bulunur. Küme bağlamı tüm küçük promptlara dahildir. P-EV-XX.n tek sorumluluk taşır; model, saf kural, veri adaptörü, VM, UI ve test adımları sıralanır. Bir sonraki bağımlılık üretilmeden kullanılmaz. Kümenin bütün promptlarını tek belirsiz “uygulamayı yap” komutuna dönüştürme.

## Adım döngüsü
1. İlgili UR/K/DR ve EV bağımlılıklarını oku; sadece ortak bağlam + o adımın kapsamı.
2. P kimliği/sürümünü kayıt altına al; sonra istenen çıktıyı üret.
3. Yeni geliştirmede kullanılan prompt/AC kimliğini kaynak ve testle ilişkilendir. Mevcut kaynakta P-EV, testlerde AC-EV/AC49 gibi özgün kimlikler korunur; güncel küme karşılığı 08 belgesindeki eşleştirmeyle gösterilir. Sırf kimlik değiştirmek için eski kod/testleri yeniden yazma.
4. Domain, widget/SDK ayrımı; kalıcılık; yetki; iptal; offline; loading/error/empty; responsive kontrolü.
5. Değişen alanda anlamlı unit/widget/backend testlerini ve flutter analyze çalıştır. Son bütünlük kapısında tam regresyon/gerçek cihaz.
6. Gerçek değişen dosyalar, test komutu, ortam, gözlenen sonuç ve kalan koşulu kaydet. Beklenen senaryo çalıştırılmış sonuç değildir.

## Kayıt şablonu

| P/sürüm | UR/K/DR | AC | Kaynak dosyası | Test ve ortam | Komut | Gözlenen sonuç | Eksik/sonraki adım |
|---|---|---|---|---|---|---|---|
| Uygulanan adım | İlgili şart | Gerçek koşul | Değişen gerçek dosya | Test adı/cihaz | Çalıştırılan komut | Gerçek çıktı | Varsa engel |

## Geliştirmede belge ve prompt bağlamı
01…06 belgeleri ürün, mimari, veri, ekran ve yetki sözleşmesini; bu belge geliştirme yöntemini; ana bankanın BAGLAM belgesi ve EV kümeleri sıralı küçük adımları tanımlar. İlgili kümenin tüm bağlamı prompta dahildir. Önceki adımda üretilen kod sonraki adımın bağlamıdır. Prompt sürümleri, ürün kararları, kaynak ve test sonuçları izlenebilir tutulur. Firebase/Apple yerel ortamı yetkili geliştirici tarafından hazırlanır; eksik ortam çalışma başarısı olarak gösterilmez.

## Kontrol ve değişiklik yönetimi
Başarısız AC'de ilgili küçük prompt/AC sürümü güncellenip dar düzeltme yapılır; geçmiş sonuç silinmez. Sır, gerçek hesap verisi veya üretim verisi test fixture'ı olmaz. Gerçek repository/backend ve fiziksel cihaz gerektiren kabulü mock widget ile kapanmış sayma. Fiyat, deploy, push ve öğretmen kabulü için varsayımsal başarı yazma.

## Özgün kimlik ve gerçek süreç kaydı
Kaynak ve testlerde kullanılan P-EV/AC kimlikleri ana bankada korunur. Gerçek teknik girdiler bankanın `kayitlar/DEV-*.md` dosyaları, ilgili EV sürümü ve doğrulama sonuçlarıyla izlenir. Sonradan birleştirilmiş FL dosyaları arşivdedir; güncel ikinci bir prompt seti değildir. Oradaki gerekli açıklamalar BAGLAM'a alınmıştır. Başlangıç sözleşmelerindeki sonradan uzlaştırılma notu, yardımcı referans ve koddan önce hazırlanmış değişiklik kaydı kendi niteliğiyle korunur. Aynı toplu committe prompt/kod bulunması tek başına zaman sırası kanıtı değildir; eski tarih/sonuç değiştirilemez.

## Sonradan eklenen süreç ayrımı

[17 Aralık DEV-001](../prompts/kayitlar/DEV-001-flutter-ilk-aktarim.md) ilk teknik girdiyi, [ilk sonuç](../dogrulama/DEV-001.md) başarısız deneme ve düzeltmeyi içerir. [EV-00](../prompts/00-flutter-proje-baslangici.md) 18 Aralık'taki düzenlemedir. [DEV-013](../prompts/kayitlar/DEV-013-flutter-pdd-tam-denetim.md) bu ayrımı açıklar. EV-16 içindeki sonraki ayrıştırmayı ayrı yürütme sayma.

Yeni değişiklikte önce gereksinimi ve sürümü, sonra küçük P ve olumlu/olumsuz AC metnini kaydet. Çalıştırılan metni DEV girdisine bağla. Ardından çıktıyı incele ve sonucu kaydet. Test başarısızsa ilk sonucu tut, düzeltme öncesi prompt değişikliğini ayrı belirt. Aynı gün veya aynı commit kaydı tek başına işlem sırasını göstermez.

Örneğin [EV-49](../prompts/49-eszamanli-liste-toparlanma.md) Git'te 02b1cf1 ile, ilgili kod ve test 62e7c10 ile yer alır. [DEV-051](../dogrulama/DEV-051.md) geçici okuma hatasının toparlanması ve yazı reddinin görünür kalması için gözlenen sonucu gösterir. Bu örneği diğer adımların tarih sırasına genelleme.
