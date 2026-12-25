# EvOrtak — Ders ve örnek uyumu

Esas ders kaynağı [kullanıcının sağladığı özgün duyuru](referanslar/ders-duyurusu.txt); biçim kaynağı flutter_pdp.zip içindeki Öğrenci Otomasyonu promptlarıdır. ZIP'in README ve 11 küme dosyası okunarak yöntem ve başlıklar karşılaştırılır. Örnekte 32 küçük prompt / 35 kabul koşulu bulunur; EvOrtak kendi iş kapsamına göre 22 küme /92 prompt /98 AC kullanır.

## Duyuru → teslim belgesi

| Duyuru beklentisi | EvOrtak karşılığı |
|---|---|
| Konu/analiz ve fonksiyonel ihtiyaç | 01 ve02; UR-01…12,56 K |
| Flutter/Dart, remote backend | 03, FL-00; Firebase Auth/Firestore/Storage |
| En az15 anlamlı yapı ve alan/ilişki/CRUD | 04; D01…16; teknik proof/cache dahil değil |
| En az15 ekran, UX, durumlar ve responsive | 05; E01…15, FL-01 ve modül UI'ları |
| Auth/Authorization/çoklu rol | 06; merkezi owner/üye, doğrudan backend ret |
| Modül amacı/kapsamı, veri, iş kuralı, API, validasyon, test | İlgili FL kümesinin altı başlığı ve ayrıntılı bağlamı |
| Önce doküman/prompt sonra kod | 07; her küçük P/AC sürüm döngüsü |
| Hangi prompt→hangi çıktı→hangi test | 08;92 P ve98 AC ayrı satırlar |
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
