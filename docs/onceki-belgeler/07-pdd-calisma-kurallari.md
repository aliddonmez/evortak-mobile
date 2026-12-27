# EvOrtak — PDD çalışma ve kayıt kuralları

Sürüm: 0.6 · 20 Aralık 2026. Öğretmenin Flutter PDD örneği [incelendi](PDD-ORNEK-INCELEMESI.md); amaç/bağlam/küçük sıralı prompt/AC/kapsam dışı/çıktı düzeni benimsendi.

## Tek güncel düzen

| Katman | Yer | Anlamı |
|---|---|---|
| Ürün kararı | 01…06 belgeleri ve modules/ | Gereksinim, mimari, veri, ekran ve yetki sözleşmesi |
| Özellik geliştirme sözleşmesi | prompts/kumeler/ | EV kümesi, P-EV alt promptları, AC-EV kriterleri ve izin verilen çıktılar |
| Gerçek yürütme geçmişi | prompts/DEV-NNN-…md | Gerçekte kullanılan tam metin, kullanılan küme/belge sürümü, tarih, kapsam ve sonuç |
| Doğrulama kanıtı | dogrulama/DEV-NNN.md | Komut/ortam/tarih/beklenen/gerçek sonuç ve kalan işler |
| Gereksinim ve test bağlantısı | IZLENEBILIRLIK.md + PDD-ESLESTIRME.md | UR/K/DR → küme/P/AC → DEV → gerçek kod/test → sonuç |

Öğretmen örneğindeki “promptlar tek doğruluk kaynağı” ilkesi bizde **güncel kod üretme sözleşmesi** olarak uygulanır. Ürün kararları gereksinim belgesindedir; aynı kuralı çelişkili iki yerde yeniden tanımlamayız. Çelişki varsa önce ilgili karar ve küme birlikte güncellenir. Geçmiş DEV kaydı güncel prompta benzesin diye yeniden yazılmaz.

## Yeni geliştirme döngüsü

1. İlgili UR/K/DR, açık AK kararları ve mevcut modül okunur. Bilinmeyen yetki veya ürün davranışı varsayılmaz.
2. Küme koddan önce hazırlanır/güncellenir: amaç, bağlam ve sürüm referansları, sıralı küçük promptlar, ölçülebilir AC, kapsam dışı ve gerçek çıktı yolları. Bir alt prompt tek sınırlı iş yapar.
3. Gerçek DEV kaydı açılır. Kullanılacak alt prompt kimliği ve küme sürümü yanında ortak bağlam ve fiilen verilen tam görev metni saklanır. Sonradan değişen küme geçmiş talimatın yerine geçmez.
4. Promptlar sırayla uygulanır; her çıktı mimari, veri, hata ve yetki açısından incelenir. Gerekirse düzeltme adımı ve gerçek talimatı aynı görevde kaydedilir.
5. İlgili AC için anlamlı birim/widget/dosya/backend/manuel kontrol seçilir. Kod davranışı değiştiyse uygun analyze/test/platform kontrolleri yapılır. Belge değişiminde belge bağlantı/tutarlılık kontrolü uygulama testi yerine sunulmaz.
6. Yeni veya davranışı değişen kodda uygun sınıf/fonksiyona ilgili P kimliği, ilgili test adı veya açıklamasına AC kimliği eklenir; her satıra etiket serpiştirilmez. Eski dosyalardaki bütün kaynak/testler bu adımda etiketlenmedi; mevcut dış eşleştirme kanıtı [buradadır](PDD-ESLESTIRME.md).
7. Sonuç kaydına gerçek komut/tarih/ortam/sonuç yazılır; küme ve izlenebilirlik güncellenir. AC'lerin bir kısmı geçince bütün UR veya modül tamamlandı sayılmaz.

## Durumlar ve dürüst kayıt

**Taslak:** uygulanmadı. **Uygulandı:** kod/işlem var, kabul kanıtı zorunlu olarak tamam değil. **Kısmi:** bazı kriterler kanıtlı. **Engelli:** açık dış/teknik engel var. **Doğrulandı:** belirtilen kriter ve ortam için gerçek kanıt var. **Geriye dönük uzlaştırıldı:** mevcut kod ve geçmişten bugün çıkarılan geliştirme sözleşmesi; o metin geçmişte verilmiş prompt değildir.

Kullanıcının öğretmenden aktardığı izinle Swift referans kapsamının PDD belgeleri geriye dönük hazırlanabilir. Gerçek hazırlama tarihi ve yeniden oluşturulmuş etiketi gerekir. Bu istisna yeni özellikte koddan önce belge hazırlama kuralını kaldırmaz. Bugünkü eski Flutter kapsamı uzlaştırması da 18 Aralık 2026 tarihini taşır; eski DEV/test kayıtları korunmuştur.

Günlük konuşma, genel soru, “başlayalım/tamam” mesajları prompt dosyası değildir. Ürün kararı çıkarsa teknik kararı yaz. Promptun kullanıcı tarafından kelimesi kelimesine yazılması gerekmez; kimin hazırladığı, fiilen kullanılan metin ve tarih doğru olmalı. Boş şablon, planlı test, kaynak incelemesi veya geçmiş Swift/prototip sonucu çalışan Flutter kanıtı değildir.

Sır, parola, token, alıcı adresi, makineye özgü özel yol ve sohbet dökümü teslim kaydına girmez. Öğretmenin tam ZIP/kod kopyası özel referans alanında kalır; teslimde özgün EvOrtak uyarlaması ve inceleme vardır. Başarısız denemeler/engeller gizlenmez; commit/push/deploy veya harici mesaj bu süreç metniyle kendiliğinden yetkilendirilmez.

## Güncel belgeleme durumu

17 küme / **58 küçük prompt / 93 AC**. 12 Flutter/kalite kümesi 46 prompt/76 AC; kalan EV-09 geniş plan, EV-11 engel ve EV-12…14 Swift kaynak ekleridir. EV-12 ev/davet kaynağı artık EV-15/16'nın salt okunur karşılaştırmasıdır; “henüz hiçbir Flutter ev kodu yok” anlamına gelmez.

İlk mevcut Flutter kapsamı 18 Aralık DEV-013 ile geriye dönük uzlaştırıldı. EV-15/16 ve gerçek DEV-014…017 sözleşmeleri iş sırasında koddan önce yazıldı. DEV-018 belge denetiminde EV-16 v1.1'in geniş P-16.5'i güncel v1.2'de beş odaklı adıma ayrıldı; bu dört ek promptun geçmişte çalıştırıldığı söylenmez. Önceki sürüm özel yerel arşiv/hash ve gerçek DEV-017 metninde korunur.

84 gerçek Flutter testinin tamamı ad/satır ve 39 lib dosyası dış eşleştirmede; 93 AC için test/kaynak/manuel/plan/engel türü açık. Yeni davranışta uygun P/AC yorumu eklenir; mevcut kod sırf etiket için değiştirilmez. Üçüncü kişinin örneğinin her teknoloji tercihi veya her yazım biçimi kopyalandı iddiası yoktur.

DEV-018'de analiz/84 Flutter/114 demo rules ve canlı rules metadata kontrolü yeniden koşuldu; native build DEV-017'nin gerçek önceki kanıtıdır. Kullanıcı hesap dokuz testi kabul etti; yeni ev/ayrılma/offline manuel tekrar tamamlandı sayılmaz. [Şart denetimi](SARTLARA-UYGUNLUK.md) final teslim sınırlarını gösterir.

## DEV-019 güncellemesi

21 Aralık: yeni EV-17 v1.0 koddan önce hazırlanıp P-17.1…5 sırasıyla uygulandı; toplam 18 küme/63 prompt/99 AC. Son beş ev manuel testi kullanıcı bildirimiyle kaydedildi; yeni ortak alışveriş kabulü bekliyor. Önceki DEV sonuçları yeniden yazılmaz. Yeni kaynak/test/AC eşleştirmesi PDD-ESLESTIRME son bölümündedir.


## Her ilerlemede ders şartı kontrolü — 21 Aralık 2026

Kullanıcının önceliği notlandırılacak ödevin öğretmen şartlarına ve PDD yöntemine uygunluğudur. Bu nedenle her anlamlı adımda önce [özgün kaynakları da gösteren şart raporu](SARTLARA-UYGUNLUK.md), ilgili UR/K/DR, karar ve küçük prompt/AC kontrol edilir; iş sonunda gerçek kod/test/sonuç ve etkilenen belgelerle bağlantısı doğrulanır. Swift ve [HTML prototipi](PROTOTIP-REFERANSI.md) yardımcı referanstır; zorunlu ders şartını değiştirmez.

Kullanıcıya sonuçta kısa **Şart/PDD kontrolü: bu adım uygun / kısmi / engelli** açıklaması, kanıtı ve önemli kalan teslim koşulu bildirilir. Bu adımın uygunluğu final projenin bütünü için kabul beyanı değildir. 15 anlamlı online veri yapısı/15 çalışan ekran gibi eşikler gerçek envanterle takip edilir; taslak veya demo sayılmaz. Yeni test çalıştırılmayan belge değişiminde yalnız belge kontrolü raporlanır. Tarihsel DEV kanıtları yeniden yazılmaz; günlük süreç talimatı yeni ürün promptu sayılmaz.

## DEV-020 güncel envanter

Yeni EV-18 koddan önce beş küçük prompt ve yedi AC ile hazırlandı; toplam 19 küme/68 prompt/106 AC. Ortak adaptör/workspace çıktı yerleri ve gerçek/sunum profil adı ayrımı yürütme sırasında DEV-020'de açık takip edildi. Önceki DEV kayıtları korunur; yeni manuel kabul geçmiş kullanıcı testleriyle karıştırılmaz.


## DEV-021 güncel envanter

EV-19 koddan önce beş prompt/yedi AC ile hazırlandı: 20 küme/73 prompt/113 AC. Eski kayıtların optional aktör alanları, backend geçişleri ve kaynak/test ilişkisi güncellendi. Eski DEV metinleri yeniden yazılmadı; eski field-ret fixture'ı artık outsider assignment ret olarak güncel özelliğe uyarlandı. Yeni manuel sonuçlar bekler.

## 22 Aralık 2026 — risk temelli test kapsamı tercihi

Kullanıcı testlerin eksiksiz kalmasını, ancak her küçük özellikte tam paketin tekrarlanmamasını istedi. Her değişiklikte etkilenen katmanların gerekli testleri çalışır; veri/yetki/izolasyon kontrolleri maliyet gerekçesiyle atlanmaz. Tam regresyon önemli aşamalarda, aralıklı bütünlük kontrolünde ve geniş etkili ortak altyapı/şema/yetki değişikliklerinde kullanılır. Yakın zamanda geçen etkilenmeyen kontroller tekrarlanmaz. Doğrulama kaydı hangi kapsamın gerçekten çalıştığını ve neyin önceki kanıt olduğunu ayırır. Bu süreç tercihi yeni ürün özelliği veya test sonucu değildir.

Teste başlamadan kullanıcıya “Hedefli test” veya “Tam kapsamlı regresyon” bilgisi, ilgili alan ve kısa gerekçe bildirilir. Çalışma sırasında kapsam genişletilirse nedeni ayrıca söylenir; sonuçta gerçek kapsam belirtilir.

22 Aralık — Kullanıcı kota/süre nedeniyle sürecin daraltılmasını istedi; kalite ve öğretmen koşulları korunur. Ayrıntılı yeni sözleşme ve gerçek kanıt kendi tek kaydında tutulur; diğer güncel belgelere gereken kısa değişiklik/bağlantı işlenir. Aynı metni çok sayıda belgeye tekrar ekleme, değişmeyen testleri tekrar çalıştırma ve bağımlılık değişmeden paket güncellemesi bekleme kaldırılır. Hedefli kontrolün kapsamı kullanıcıya kısa bildirilir.

Kota/süre tercihi netleştirmesi: öğretmenin özgün şartları ve zorunlu referans/teslim alanları, kabul edilmiş proje kararları, gerekli belgeler ve riskin gerektirdiği testler tam korunur. Tekilleştirme zorunlu içeriği veya kanıtı eksiltmez; yalnız tekrarları ve etkilenmeyen işlemleri azaltır. Çatışmada gerekli kapsam uygulanır. Bu süreç değişikliği kod/test sonucu veya tüm proje kabulü değildir.

DEV-038: EV-36 v1.0 koddan önce altı prompt/on iki AC; toplu aynı alıcı sınırı v1.1 ilgili düzeltmeden önce. Güncel **37 küme/135 prompt/221 AC**, 12 UR/56 K/8 DR; iki yeni K kimliği kullanıcı/ilk sözleşmedeki koşulları ana matrise bağlar. Kanıt ve tek manuel paket [DEV-038](../dogrulama/DEV-038.md) içindedir.
