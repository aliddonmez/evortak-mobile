# EV-29 — Masraf paylaştırma önizlemesi

22 Aralık 2026 · v1.0 · Koddan önce, asistan. UR-07/K-07-01/02/05 hesaplama alt kapsamı, DR-06. Öğretmen küçük prompt/AC ve MVVM korunur. Swift envanterinde finans uygulaması yok; HTML prototipinin tam kuruş/eşit-özel pay yaklaşımı ürün referansıdır. AK-08 artan kuruş kararı kullanıcıya soruldu ve gösterilen katılımcı sırasına göre dağıtım açıkça onaylandı. Ödeme/borç yetkisi varsayılmaz.

### P-EV-29.1 — Kesin para ve saf paylaşım
TRY kuruşu int olarak sakla; double ile parse/hesaplama yapma. Virgül veya nokta ile en fazla iki ondalık, dış boşluk trim; binlik ayırıcı/işaret/üs/NaN/sonsuz veya üçüncü ondalık reddedilsin, sessiz yuvarlama olmasın. Teknik güvenli tamsayı sınırı 2^53−1 kuruş; işlem sırasında taşmayı kontrol et. Toplam >0, katılımcılar tekil/dolu. Eşitte bölüm+kalan ilk gösterilen katılımcılara birer kuruş; özelde sıfır pay mümkün, negatif/eksik/fazla/ilgisiz pay ret. Çıktı immutable; aynı girdi aynı sonuç ve toplam tam. AC-EV-29.1/2/3.

### P-EV-29.2 — Gerçek üyelerle çalışan önizleme
Evim'den ayrı Masraf paylaşımı sayfası aç. Mevcut ev sırasındaki gerçek üyeler ilk açılışta seçili; seçim daralınca kalanların ekrandaki sırası korunur. Toplam, eşit/özel, katılımcı seçimi, özel pay alanları ve Hesapla. Önizleme her kişinin payı, toplam ve katılımcı sırasına göre kalan kuruş açıklaması verir. Alan değişimi eski sonucu temizler. Yeni katılan kişi açık forma kendiliğinden eklenmez; çıkarılan kişi seçilemez. Üyelik/sıra/ad değişimi sonucu geçersiz kılar. Ev/UID kaybında eski sonuç ve kişiler gizlenir; mevcut navigator UID sınırı korunur. İptal/geri hiçbir kayıt/borç oluşturmaz. UI iş kuralını tekrar hesaplamaz. AC-EV-29.4/5.

### P-EV-29.3 — Hedefli kanıt, dürüst sınır
Saf para/dağılım, VM üyelik/invalidasyon, widget gerçek giriş/özel toplam ret/geri/320-2x ve ilgili Evim giriş testi. Analiz+önbellekli normal imzalı iOS/veri koruma; değişmeyen tüm uygulama/backend suite tekrar yok. Source→test/gerçek manuel sınırını tek DEV sonuçta tut. AC-EV-29.6.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-29.1 | Para girişi tam kuruş, bozuk/belirsiz/taşan girdi ret; sessiz yuvarlama yok |
| AC-EV-29.2 | 100 TL Ali/Saner/Mert sırasında 33,34/33,33/33,33; sıra/kalan/toplam ve küçük kuruşlar doğru |
| AC-EV-29.3 | 900 TL için 500/200/200 geçer; eksik/fazla/negatif/ilgisiz pay ret, sıfır pay geçerli |
| AC-EV-29.4 | Gerçek ev üyeleri ve gösterilen sıra; katılma/ayrılma/scope değişimi eski sonucu taşımaz |
| AC-EV-29.5 | Alan değişimi sonucu temizler, hata formu korur; geri/iptal yazmaz; 320/2x kullanılabilir |
| AC-EV-29.6 | Hedefli otomatik/native/veri ve manuel kabul ayrı; finans/ödev bitmiş sayılmaz |

Bu dilim hesaplama önizlemesidir; gider/borç/ödeme kalıcı kaydı oluşturmaz. Bu sınır sayfada açık görünür. Yeni repository/Firestore koleksiyonu ve rules yayını gerekmiyor. Sonraki dilimde gerçek gider+payların atomik backend, sahiplik/idempotency ve finanslı ayrılma kapıları birlikte tasarlanacak; fatura/aylık tekrar, ödeme bildirimi/onayı, düzeltme/silme AK-04/06/08/09 kalan kararları açık. Önizleme K-07-03/04/06 veya 15 online yapı şartını karşılamaz. [Gerçek görev](../DEV-031-masraf-paylastirma.md), [sonuç](../../dogrulama/DEV-031.md).
