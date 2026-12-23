# EvOrtak — Flutter başlangıçtan PDD geliştirme rehberi

Sürüm: 2.1 · 20 Aralık 2026 · Güncel sözleşme. İlk Flutter kapsamı 18 Aralık'ta kullanıcıdan aktarılan öğretmen izniyle geriye dönük uzlaştırıldı; yeni EV-15/16 iş sırasında koddan önce yazıldı. Swift salt okunur görsel/davranış referansı ve ayrı kaynak ekidir.

## Okuma ve yeniden geliştirme sırası

| Sıra | Flutter işi | Önkoşul / küçük promptlar | Ayrıntı ve gerçek çıktı |
|---|---|---|---|
| 1 | Proje kimliği, paketler, katmanlar ve ilk kabuk | [EV-00 P-00.1…4](prompts/kumeler/00-flutter-proje-baslangici.md) | [Başlangıç modülü](modules/uygulama-baslangici.md); pubspec, platformlar, app |
| 2 | Görev/alışveriş modelleri, JSON ve alan kuralları | [EV-02 P-02.1…4](prompts/kumeler/02-gorev-domain.md) | [Veri sözlüğü](04-veri-modeli.md); HomeTask/TaskTiming/ShoppingItem |
| 3 | Repository portu, JSON save/load ve VM durumu | [EV-03 P-03.1](prompts/kumeler/03-yerel-veri.md), EV-01.1 ilk bağımlılıklar | [Kalıcılık](modules/kalicilik.md); RecordRepository/JsonFileRepository/RecordVM |
| 4 | Kişisel görev ekranı ve düzenleme | [EV-04 P-04.1…3](prompts/kumeler/04-gorev-arayuzu.md) | [Görev modülü](modules/gorevler.md); TaskVM/TaskPage/TaskEditor |
| 5 | Ürün CRUD/alındı/yine lazım | [EV-05 P-05.1…3](prompts/kumeler/05-alisveris.md) | [Alışveriş modülü](modules/alisveris.md); ShoppingVM/Page/Editor |
| 6 | Görsel/navigasyon uyumu ve hata/menü düzeltmeleri | [EV-06 P-06.1…2](prompts/kumeler/06-gorsel-uyum.md) | [UI/UX](05-ekranlar-ve-akislar.md); SwiftStyle ve kabuk |
| 7 | Ayrı Firebase iOS ortamı ve SDK başlangıcı | [EV-07 P-07.1…2](prompts/kumeler/07-firebase-ortami.md), [EV-01 P-01.2](prompts/kumeler/01-mimari.md) | [Kurulum](CALISTIRMA.md); runtime/startup; Core başarı Auth kabulü değil |
| 8 | Hesap modeli/kuralları, port/SDK, VM, geçmiş, UI | [EV-08 P-08.1…6](prompts/kumeler/08-hesap.md) | [Hesap modülü](modules/hesap.md); 6 küçük adım ve gerçek Flutter dosyaları |
| 9 | UID kaynak/Navigator izolasyonu ve regresyon | EV-03.2/3; EV-08.5/6; [EV-10](prompts/kumeler/10-test-kalite.md) | PersonalWorkspace/SessionApp; gerçek dosya ve widget kabulü |
| 10 | Ev/üyelik/ad/davet ve native link | [EV-15 P-15.1…6](prompts/kumeler/15-ev-davet-flutter.md) | [Ev modülü](modules/ev-davet.md); DEV-014/015 |
| 11 | Ad kararlılığı, deadline, owner yönetimi ve davet geçmişi | [EV-16 P-16.1…4](prompts/kumeler/16-ev-yonetimi-ve-yenileme.md) | DEV-016 |
| 12 | Kişi satırı ve sıradan üye ayrılması | EV-16 güncel P-16.5…9 | Gerçek DEV-017 v1.1; küçük adımlara ayırma DEV-018 v1.2 |

EV-01.1 ilk IoC kuralıdır; EV-01.2 SDK'dan önce uygulanmaz. EV-03.2/3 hesap kimliğini bekler; ilk faz EV-03.1'dir. Numara sırasını körlemesine tümden çalıştırmak yerine bağımlılık sırası izlenir. EV-16 v1.2, v1.1'in eski geniş P-16.5'ini aynı davranış için beş odaklı adıma ayırır; bu yeni kod üretimi veya geçmişte bu beş promptun çalıştırıldığı iddiası değildir.

## Her geliştirilen özellikteki sözleşme

Amaç/kapsam → UR/K/DR → model/alan/tür/null/ilişki → repository/SDK API → ekran/navigasyon → validasyon/hata/iptal/loading/empty → yetki/kaynak sınırı → küçük P-EV → ölçülebilir AC-EV → gerçek kod → türü açık test/kaynak/manuel/native kanıt.

Güncel **17 küme / 58 prompt / 93 AC / 39 lib / 84 Flutter testi**, ayrıca **114 demo Firestore kontrolü**. Her kaynak ve test gerçek ad/satırıyla [eşleştirmede](PDD-ESLESTIRME.md); [51 K matrisi](KABUL-MATRISI.md) ve [şart raporu](SARTLARA-UYGUNLUK.md) bütün ürün kabulünün sınırlarını gösterir. Generated Firebase seçenekleri teslim dışında; temiz checkout hazırlığı CALISTIRMA içindedir.

## Mevcut ve gelecek kapsam

**Mevcut Flutter:** kişisel görev/alışveriş ve JSON, saf tekrar/aktör/dönüşüm; Swift tarzı kabuk; Core/Auth iOS; guest/UID ayrımı; ev/üyelik/ad/davet; owner kapatma/çıkarma/geçmiş ve sıradan üye ayrılması. Belgeleri mevcut davranış için somuttur; canlı yeni ev/ayrılma/offline tekrar kabulü ayrı bekliyor.

**Canlı ortam:** ev/davet Firestore Frankfurt Standard ücretsiz kota, billing kapalı ve yayımlanan rules yerelle aynı. Görev/ürünler hâlâ yerel JSON; ortak listeler/remote kişisel veri CRUD eklenmedi.

**Kaynak eki/gelecek:** EV-12 ev/davet Swift karşılaştırması; EV-13 ortak Firestore liste/revizyon aktarımı ve EV-14 hatırlatma henüz uygulanmamış. EV-09 geniş backend planı, EV-11 engelli mail markasıdır. Finans, ödeme, ek, push, borçla ayrılma, yönetici devri ve salt-okunur arşiv gelecektir. UR-11 ayrılma/devir/arşiv, UR-12 offline/eşitlemedir. 15 anlamlı online yapı ve 15 farklı ekran şartı henüz tamam değildir.

## Tarihsel sayımlar — güncel sayı yerine kullanılmaz

| Aşama | Küme / prompt / AC | Flutter testi | Anlam |
|---|---|---|---|
| DEV-013 | 15 / 43 / 73 | Önceki 52 | Başlangıçtan belge uzlaştırması |
| DEV-014 | 16 / 49 / 83 | 71 | Ev/davet implementasyonu |
| DEV-016 | 17 / 53 / 90 | 80 | Yönetim/yenileme |
| DEV-017 | 17 / 54 / 93 | 84 | Satır/ayrılma |
| DEV-018 | 17 / 58 / 93 | 84 yeniden geçti | Belge ayrıştırması ve denetim; kod değişmedi |

Gerçek DEV-001…017 metin/sonuçları korunur; geriye tarih veya uydurma passed eklenmez. Güncel sözleşme geçmiş yürütme metninin yerine geçmez. [Belge dizini](README.md) · [Mimari](03-teknik-mimari.md) · [Veri](04-veri-modeli.md) · [Ekran](05-ekranlar-ve-akislar.md) · [Yetki](06-yetkilendirme.md) · [Son denetim](dogrulama/DEV-018.md).
