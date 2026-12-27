# EvOrtak — Güncel geliştirme sırası

23 Aralık 2026 · DEV-038. Tek güncel ayrıntılı kapsam [KALAN-PLAN](KALAN-PLAN.md) içindedir. Gerçek envanter **10 yapı / 13 ekran**, hedef 15/15. Görev ayrıntısı/geçmiş ve bildirim merkezi/hesap tercihleri uygulandı; [son kanıt](../dogrulama/DEV-038.md). Önceki kaybolma bulgusu ayrı açık kalır.

1. [Bildirim modülü tek manuel paketinin](../dogrulama/BILDIRIM-MERKEZI-MANUEL-TESTLER.md) sonucunu al; sonraki modülü başlatma.
2. Karşılıklı yönetici devri.
3. Bağımsız aylık fatura şablonu, ardından güvenli sürüm geçişiyle ödeme ve düzeltme kayıtları.
4. Son üyeye salt okunur ev arşivi.
5. Gerçek 15+15/UR/K/DR kabulü, geniş final testleri, PDD/rapor/sunum ve yetkili GitHub teslimi.

Her faz koddan önce küçük PDD/AC, riskine uygun hedefli test ve gereken native/veri koruma ile ilerler. Kart/Blaze açılmaz, fiş bekler. Önceki koşullu iki cihaz/OS bekleyenleri kendiliğinden kapanmaz; Swift/HTML yardımcı salt okunur referanstır. Aşağıdaki eski planlar kendi tarihlerinin kaydıdır.

## Önceki plan sürümünün tarihsel notları

Sürüm: 0.3 · 20 Aralık 2026. Flutter'a geçmiş kodun belgeleri [başlangıçtan geliştirme rehberinde](GERIYE-DONUK-TAMAMLAMA.md) tamamdır. Aktarım planı bunların yerine geçmez.

| Kapsam | Flutter gerçek durumu | Belge/prompt | Kalan uygulama/kabul |
|---|---|---|---|
| Temel/kişisel | Görev/ürün CRUD, JSON kalıcılık, tekrar/geri alma var | EV-00…06; 03/04/05 ve modüller | Görsel eşlik ve doğrudan assertion olmayan sınırlar |
| SDK | Ayrı Flutter Core/Auth iOS başlangıcı var | EV-07/01; DEV-006…008 | Android Firebase ve uygulama veri backend'i yok |
| Hesap | Auth adaptörü, form/VM, adres geçmişi ve yerel UID izolasyonu var | EV-08/03; DEV-009 | Dokuz test 20 Aralık kullanıcı bildirimiyle geçti |
| Ev/davet | Ev/üyelik/ad/davet/yönetim/ayrılma kodu/rules hazır | EV-15/16; EV-09 geniş plan / EV-12 kaynak eki | Frankfurt ücretsiz kurulum/yayın tamam; iki hesap gerçek kabulü bekliyor |
| Ortak görev/ürün | Yalnız saf görev domain kuralları var; ortak UI/Firestore yok | EV-02, EV-13 kaynak eki | Revizyon, iki hesap, doğrudan yetkisiz istek ve çakışma |
| Hatırlatma | Yerel iOS izin/plan ve kullanıcı kabulü tamam | EV-28/DEV-030 | Uzaktan push/fatura/bulut tercihleri ayrı bekler |
| Yeni ürün | Masraf eşit/özel pay önizlemesi var; gider/ödeme backend henüz yok | EV-29/DEV-031, UR-07…12 | Kalıcı gider/pay/ödeme, ek ve gelişmiş yönetim |

## Referanstan kesinleşmiş kararlar

Tek aktif ev, yönetici daveti/en fazla 7 gün, ortak liste mevcut erişimleri, görünen ad, sıra ve revizyon kararları [KD-01…14](../modules/KARAR-KAYDI.md) içindedir. Bunlar tekrar bilinmeyen sayılmaz. Swift kaynakları/canlı ortamı değiştirilmez; ayrı Flutter backend'i üzerinde yeni kabul gerekir. Swift tarihsel testleri Flutter sonucuna dönüştürülmez.

## Sonraki çalışma sırası

1. Hesap dokuz test kabulü tamamlandı; bulgu çıkarsa ayrı DEV düzeltmesi aç.
2. EV-15 ev/davet implementasyonu yerelde doğrulandı. DEV-015 ile Frankfurt ücretsiz kurulum/yayın tamamlandı; iki hesapla gerçek ev/davet kabulünü yap.
3. Ortak CRUD, sahiplik, transaction/revision/offline ve iki hesap kabulünü uygula. Mevcut guest verisini otomatik taşıma.
4. Yeni finans/ek/bildirim/ayrılma tasarımlarını koddan önce hazırla; gerçekleşen ekran ve backend veri yapısı envanterini güncelle.

## Ders hedefi ve sınır

18 veri adayı bağımsız iş gerekçeleriyle 04 belgesinde listelidir; henüz 15 fiziksel online yapı değildir. Mevcut Flutter ekran/durumları 05 belgesinde sayım türüyle ayrılmıştır; 15 çalışan ekran tamamlanmadı. Yerel JSON veya enum/VM/bileşenler koleksiyon/ekran sayısını doldurmak için kullanılmaz.

Eski DEV sonuçları kendi aşamasının kanıtıdır. Son uygulama [DEV-017](../dogrulama/DEV-017.md); güncel [DEV-018](../dogrulama/DEV-018.md) 84 Flutter / 114 demo kontrolünü yeniden doğruladı. Üretim ev/davet kuralları DEV-015 ile yayımlandı; gerçek iki hesap kabulü bekliyor.

20 Aralık / DEV-016: kullanıcı ad titremesi/offline retry bulguları düzeltildi; owner ev kapatma/üye çıkarma ve pasif davet geçmişi kaldırma eklendi. 80 Flutter / 89 demo rules kontrolü ve normal iOS geçti; Flutter rules yayımlandı. Sonraki adım aşağıdaki yeni yönetim/yenileme manuel kabulüdür; ortak liste eşitlemesi hâlâ sonraki dilimdir.

20 Aralık / DEV-017: owner için çıkarma eylemi kişiyle aynı satıra taşındı; sıradan üyeye onaylı Evden ayrıl eklendi. Yönetici devri henüz yok; owner sahipsiz ev bırakamaz. 84 Flutter / 114 demo rules kontrolü, normal iOS ve yalnız Flutter rules yayını tamam; gerçek kullanıcı ayrılma kabulü bekliyor.

DEV-018 sonraki sıra: yeni ev/ayrılma/offline canlı tekrar kabulü → ortak görev/ürün fiziksel veri/sorgu/revizyon tasarımı → ayrıntılı ekran/veri envanterini 15+15 hedefine doğru genişletme. UR-11 finanslı ayrılma/devir/arşiv ile UR-12 kuyruk/eşitleme karıştırılmaz. Git/final paket ayrı teslim adımıdır.

## DEV-019 güncel adım — 21 Aralık

Son beş ev testi kullanıcı bildirimiyle geçti; diğer koşullu/eski adımlar otomatik kabul edilmez. Ortak CRUD adımının ilk sınırlı dilimi **ortak alışveriş** olarak uygulandı: ayrı ev yolu, revision, offline batch/metadata, UID/home yaşam döngüsü. Manuel kabul [burada](../dogrulama/ORTAK-ALISVERIS-MANUEL-TESTLER.md): 1–7 ve 9 kullanıcı bildirimiyle geçti; gerçek iki cihazlı 8. yarış testi bekliyor. Bundan sonraki ürün dilimi ortak görevler/atama/tekrar paketidir; görev sekmesi halen kişiseldir. UR-06 üstlenen kişi K-06-03 ve finans/push kapsamı tamamlanmış sayılmaz.


## Ek referans — başlangıç prototipi

Gelecek görev/finans/ek/bildirim/devir/arşiv modüllerinde [HTML prototip değerlendirmesi](PROTOTIP-REFERANSI.md) kullanılır. Bu kaynak incelemesi mevcut geliştirme sırasını veya Flutter'ın gerçek tamamlanma durumunu değiştirmez.

## DEV-020 sonraki durum

Ortak görev ilk dilimi tek seferlik CRUD/tarih/tamamlama/geri alma ve gerçek yapan ile uygulandı; [manuel kabulde](../dogrulama/ORTAK-GOREV-MANUEL-TESTLER.md) 1–8 geçti, 9 gerçek iki cihaz yarışı bekliyor. Ardından sorumlu/üstlenme, ortak günlük/haftalık tekrar/dönüşüm ve yerel hatırlatma gelir. Kişisel tekrar mevcut kalır. Alışverişle ortak teknik lifecycle/revision kullanılır; veri yolları ve kaynak modelleri ayrıdır. 15+15 ve finans kapsamı halen açık.


## DEV-021 sonraki durum

Sorumlu seçimi ve self claim/release uygulandı; [yeni manuel kabul](../dogrulama/GOREV-ATAMA-MANUEL-TESTLER.md) bekler. Temel görev 1–8 ve alışveriş 1–7/9 önceki kullanıcı kabulüdür; yeni aktör akışının kabulü sayılmaz. Eski gerçek yarış bekleyenleri kapanmadı. Sonraki dilim ortak tekrar/dönüşüm, ardından alışveriş üstlenen kişi ve yerel hatırlatmadır. 15+15/finans/final teslim açık kalır.

## DEV-022 — güncel durak
Yeni özellikten önce atama 9 offline toparlanma hatası düzeltildi; [kanıt](../dogrulama/DEV-022.md). Sonraki küçük adım aynı A hesabında internet kapat/aç + retry, server onayı kalkınca B'de A claim'ini görme kabulüdür. Bundan sonra önceki ürün sırası (ortak tekrar/dönüşüm, sonraki modüller) korunur. Gerçek iki cihaz yarış kabulü ayrıca bekler.


22 Aralık 2026 — Kullanıcı DEV-022 sonrası “oldu, devam edelim” bildirdi: atama **9 tekrar kabulü geçti**. Bu bildirim diğer bildirilmemiş/iki cihaz koşullu testleri kapatmaz. Sonraki dilim ortak günlük/haftalık tekrar, ardından dönüşümlü sıradır.

## DEV-023 — ortak tekrar güncellemesi
Ortak günlük/haftalık tekrar açık kullanıcı onayıyla yayımlandı; normal imzalı sürüm güncellendi. Yeni manuel tekrar kabulü → ardından dönüşümlü kişi sırası. Kişisel/Swift verisi korunur. Mevcut çalışan sürüm DEV-023'tür. [Gerçek durum](../dogrulama/DEV-023.md).

## DEV-024 — otomatik bağlantı
Ortak tekrar 1–7 kullanıcı bildirimiyle geçti; 8 gerçek iki cihaz yarışı bekliyor. İstenen otomatik reconnect iyileştirmesi DEV-024 kapsamında uygulandı ve sürüm güncellendi; yeni manuel radyo kabulünden sonra dönüşümlü kişi sırası önceki ürün planıyla devam eder. [Gerçek sonuç](../dogrulama/DEV-024.md).

## DEV-025 — dönüşümlü görev
DEV-024 otomatik internet geri gelişi kullanıcı kabulü geçti. Dönüşümlü sıra kodu/hedefli kanıt hazır; açık onayla canlı rules yayını ve normal güncelleme tamam → manuel sıra kabulü. Ardından alışveriş üstlenen kişi, yerel hatırlatma ve finans dilimleri önceki planla sürer. Gerçek yarış bekleyenleri kapanmadı. [Gerçek sonuç](../dogrulama/DEV-025.md).

## DEV-026 — ayrılan üye uyarısı
Kullanıcının ayrılmış üyeyi görevde/sırada açıkça görme talebi uyarı+düzeltme eylemi olarak eklendi. Sıra sessiz atlanmaz; yeni manuel ayrılma/repair kabulü ayrı. Ana ürün sırası alışveriş üstlenen kişi ve sonraki modüller olarak korunur. [Gerçek sonuç](../dogrulama/DEV-026.md).

## DEV-027 — hesap ad soyad
Kullanıcı isteğiyle Hesabım ad soyad dilimi eklendi; yeni manuel profil save/reopen/hesap ayrılığı ayrı bekler. Ana sıradaki alışveriş üstlenen kişi/hatırlatma/finans planı korunur. [Gerçek sonuç](../dogrulama/DEV-027.md).

## DEV-028 — alışveriş üstlenme
Alışveriş üstlenen kişi dilimi uygulandı; yeni manuel kabul ayrı bekler. Sonraki ürün adımı yerel hatırlatma, ardından finans tasarımı/uygulamasıdır. Eski bekleyenler kapanmış sayılmaz. [Gerçek sonuç](../dogrulama/DEV-028.md).

## DEV-029 — K-05-05 toplu görev düzeltme
Yeni kullanıcı koşulu için domain planı→VM scope/üyelik/stale kontrolü→mevcut revision/batch ile tek save uygulanır. Önizleme/Uygula açıktır; geçmiş/kişisel/sağlam görevler silinmez/değişmez. Sıra filtrelenir, yetersiz sıra kapanır ve ayrılan sorumlu güncel kişiye atanır. Hedefli kanıt ve yeni manuel kabul ayrıdır; rules/şema/rol ve altı online yol aynı, 15+15/final açık. [Güncel sözleşme ve sonuç](../dogrulama/DEV-029.md).


## DEV-030 — Yerel görev hatırlatmaları
İlk iOS dilimi uygulandı: varsayılan kapalı hesap+cihaz tercihi, izin ve alıcı/tarih planı. Gerçek OS kabulü bekler; uzaktan push/fatura/bulut tercihleri açık. [Sonuç ve manuel deneme](../dogrulama/DEV-030.md). Sonraki ana modül gider/paylaşım; önce bu küçük kabul yapılır.


## DEV-031 — Güncel durak
Hatırlatma kullanıcı testleri geçti; onaylı katılımcı sırasıyla masraf paylaştırma önizlemesi uygulandı. [Gerçek durum](../dogrulama/DEV-031.md). Sonraki dilim gerçek gider/payların atomik kaydı, sahiplik ve finanslı ayrılma kapısı; sonra ödeme bildirim/onayı. Bu ilk ekran borç veya kalıcı gider yaratmaz. K-07-03/04/06 ve AK-04/06/08/09 kalan kararları açık.


## DEV-032 — Gezinme güncellemesi
Kullanıcı isteğiyle Masraflar Alışveriş yanında ana sekme; mevcut EV-29 hesaplaması buradan veya Evim'den açılır. [Sonuç](../dogrulama/DEV-032.md). Sıradaki kalıcı gider/pay/ödeme tasarımı aynı; demo borç eklenmedi.


## DEV-033 — Güncel durak
Fiş hariç Masraflar tamamlandı: gider/pay/fatura/ödeme/karşılıklı geri alma/aylık taslak/yerel alarm ve borçlu ayrılma koruması. [Gerçek test ve yayın](../dogrulama/DEV-033.md), [yeni tek manuel paket](../dogrulama/MASRAFLAR-MANUEL-TESTLER.md). Fiş kullanıcı kararıyla ertelendi; kart/Blaze açılmadı. Sonraki adım manuel finans kabulü; ardından kalan final gereksinimlerinin gerçek ürün ve teslim boşlukları (15+15, arşiv/devir ve kalan UR-09) planlanacak. Önceki gerçek iki cihaz kabul bekleyenleri kapanmış sayılmaz.

## DEV-035 sonrası kabul ve sıradaki modül
Kullanıcı masraf testleri, hata uyarısı tekrarı ve alarm planlama/kaldırmanın geçtiğini bildirdi; [gerçek manuel durum](../dogrulama/MASRAFLAR-MANUEL-TESTLER.md). Koşullu iki cihaz 13 ve gerçek saatte OS gösterimi açık tutuldu. Sıradaki kod kapsamı KALAN-PLAN Faz 1 görev ayrıntısı ve gerçekleşme geçmişidir; bu kabul kaydı yeni modülü başlatmış veya bitirmiş sayılmaz.

## DEV-036 — Faz 1 modülü uygulandı, manuel sonuç bekleniyor
Görev ayrıntısı/gerçekleşme geçmişi ekran+backend+yetki+test+belgeleri tamamlandı; [gerçek kanıt](../dogrulama/DEV-036.md), [tek manuel paket](../dogrulama/GOREV-AYRINTISI-GECMIS-MANUEL-TESTLER.md). Mevcut 8/12. Kullanıcı sonucunu bekle; bildirim modülünü henüz başlatma. Önceki koşullu manuel/OS testlerini otomatik kapatma.

DEV-038: bildirim merkezi/hesap tercihleri uygulandı; güncel gerçek envanter 10/13, sıradaki devir modülü ancak yeni kullanıcı talebi/kabul sonrası. [Tek kanıt](../dogrulama/DEV-038.md), [güncel kalan plan](KALAN-PLAN.md).
