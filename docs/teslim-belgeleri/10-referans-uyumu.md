# EvOrtak — Ders ve örnek uyumu

> Güncel teslim eki · Bu belgedeki yönlendirme ve açıklamalar sonradan düzenlendi. Özgün geliştirme girdileri [DEV dizininde](../prompts/kayitlar/README.md) korunur.

Esas ders kaynağı [kullanıcının sağladığı özgün duyuru](referanslar/ders-duyurusu.txt); biçim kaynağı flutter_pdp.zip içindeki Öğrenci Otomasyonu promptlarıdır. ZIP'in README ve 11 küme dosyası okunarak yöntem ve başlıklar karşılaştırılır. Örnekte 32 küçük prompt / 35 kabul koşulu bulunur; EvOrtak kendi iş kapsamına göre 50 özgün küme / 188 prompt / 333 AC kullanır.

Aktif okuma ve yeniden üretim için yalnızca [teslim belgelerini (01–12)](README.md), [ortak bağlamı](../prompts/BAGLAM.md) ve [EV-00…49 promptlarını](../prompts/README.md) kullan.

## Duyuru → teslim belgesi

| Duyuru beklentisi | EvOrtak karşılığı |
|---|---|
| Konu/analiz ve fonksiyonel ihtiyaç | 01 ve 02; UR-01…12, 56 K |
| Flutter/Dart, remote backend | 03, EV-07, EV-08, EV-15 ve EV-45 ile Firebase Auth/Firestore/Storage |
| En az 15 anlamlı yapı ve alan/ilişki/CRUD | 04; D01…16; teknik proof/cache dahil değil |
| En az 15 ekran, UX, durumlar ve responsive | 05; E01…15, EV-06 ve modül UI'ları |
| Auth/Authorization/çoklu rol | 06; merkezi owner/üye, doğrudan backend ret |
| Modül amacı/kapsamı, veri, iş kuralı, API, validasyon, test | İlgili EV kümesinin altı başlığı ve ayrıntılı bağlamı |
| Önce gereksinim ve prompt sonra kod | 07 ve özgün DEV kayıtları. Başlangıcın düzenlenmiş sürümleri tarihsel sıra kanıtı oluşturmaz |
| Hangi prompt→hangi çıktı→hangi test | 08, 188 P ve 333 AC ayrı satırlar |
| Gerçek mobil çalışma ve test | 09; cihaz/emülatör/backend kapıları |
| Aynı belgelerle tutarlı üretim | 01…07 analiz/tasarım belgeleri; ortak bağlam + sıralı küçük adımlar |

## Örnek yöntemine sadakat
Amaç → önceki çıktılara bağlı bağlam → tek sorumluluklu sıralı küçük P → ölçülebilir AC → çıktı dosyası/test → kapsam dışı. Analiz ve kabul koşulları kod üretiminden önce okunur. Örneğin okul domain'i, haricî paketsiz bellekte depo ve Material3 tercihi dersin bütün uygulamalarına zorunlu şart değildir; duyuru Firebase/remote veri ve proje ihtiyacına uygun mimariye izin verir. EvOrtak MVVM+Repository, ChangeNotifier ve kendi UI sözleşmesini tutarlı kullanır.

## Kaynak bütünlüğü
- Sağlanan duyuru SHA256: `b1245699841910a29b60f096f700b282516a4b9068d38f446fa018f7980ed373`.
- Sağlanan flutter_pdp.zip SHA256: `676b00f82d0189aa3ac9ebf469e38f027ddba02528ef0aab548b944fb7d23ed3`.

Öğretmenin örnek arşivi yöntem referansıdır; uygulamanın normal teslim kaynağı değildir. Kaynaklar biçim ve ders şartını belirler; üretilmiş uygulamanın test sonucu veya başarı yüzdesi sayılmaz.

## Kaynak/test/süreç karşılaştırması
Güncel sözleşmenin uygulama ve eski gerçek kayıtlarla karşılaştırma sonucu [12-pdd-denetimi.md](12-pdd-denetimi.md) içindedir. İçerik eşleşmesi ile geçmişte koddan önce yazılmış olmanın kanıtı ayrı değerlendirilir.

Tek ana bankanın README dosyası örnekteki yöntem ve prompt–kaynak–test tablosunu taşır. Özgün kayıtların kompakt başlıklı olanlarında eksik şablon alanları açık bir teslim düzenleme ekiyle görünür kılınmıştır; ekler geçmişte kullanılmış metin diye sunulmaz.

## Güncel değerlendirme eki

[Duyuru](referanslar/ders-duyurusu.txt#L208) gereksinimlerin önce belirlenmesini, kodun incelenip test edilmesini ve etkilerin izlenmesini ister. Dosya ağacı örnektir. Örnek projedeki tek ana dizin, küçük adımlar ve ölçülebilir koşullar korunur. [08](08-izlenebilirlik.md) kontrol türünü, [12](12-pdd-denetimi.md) açık kabulleri gösterir. Başlık veya bağlantı sayısı tek başına süreç kanıtı oluşturmaz.


## Güncel kullanım / okuma eki · Örneğin sınırları

| Öğretmenin örnek projesine özgü tercihler | Dersin zorunlu şartları ve EvOrtak kararları |
|---|---|
| Bellek içi örnek depo | Ders çevrimiçi backend ister. EvOrtak ortak veriler için Firestore, belgeler için Storage kullanır. |
| Material 3 ve indigo | Ders kullanılabilir, responsive ekranlar ister. EvOrtak sistem teması ve Cupertino bileşenleri kullanır. |
| Ek paketsiz örnek | Ders Flutter ve Dart ister. EvOrtak bağımlılıklarını kilit dosyasıyla yönetir, MVVM ve Repository uygular. |
| Öğrenci otomasyonunun modül dağılımı | Ders en az 15 anlamlı yapı ve 15 ekran, kimlik doğrulama, rol denetimi ve izlenebilir PDD ister. Örneğin modül sayısı kota değildir. |

[Ders duyurusu](referanslar/ders-duyurusu.txt#L181) ve [EvOrtak mimarisi](03-teknik-mimari.md) birlikte değerlendirilir.
