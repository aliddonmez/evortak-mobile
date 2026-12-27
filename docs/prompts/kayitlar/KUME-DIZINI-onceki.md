# EvOrtak — Flutter özellik prompt sözleşmeleri

Sürüm: 1.7 · 21 Aralık 2026 · Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı biçimi uygulanır. EV-00…14 önceki kapsamın geriye dönük sözleşmeleridir; EV-15/16/17 koddan önce hazırlanmış yeni Flutter sözleşmeleridir. Gerçek yürütme geçmişi üst dizindeki DEV kayıtlarında kalır.

**Başlangıçtan takip edilecek sıra:** [Flutter geliştirme rehberi](../../teslim-belgeleri/07-pdd-calisma-kurallari.md). İlk faz EV-00 ile başlar; SDK/hesap sonraki fazdır. Birbirine bağımlı promptları bu sırayla kullan.

## Ortak bağlam

- Flutter/Dart; mevcut sade MVVM + Repository ve ChangeNotifier düzeni korunur. Türkçe arayüz, anlaşılır kod kimlikleri kullanılır.
- Gereksinim/ürün kararlarında `docs/teslim-belgeleri/02-gereksinimler.md`, mimaride `docs/teslim-belgeleri/03-teknik-mimari.md`, veri/yetkide 04/06 belgeleri esas alınır. Taslak yetki bir izin değildir. Belge çelişkisi önce çözülür.
- View sunum; ViewModel koordinasyon; saf domain iş kuralları; repository veri erişimi içindir. Somut bağımlılıklar başlangıçta bağlanır.
- Swift salt okunur görsel/davranış referansıdır. Ayrı Flutter Firebase ortamı kullanılır. Öğretmen örneğinin Material3/indigo, bellek içi depo ve paketsizlik tercihleri EvOrtak’a aktarılmaz.
- Veri korunur; guest/hesap/ev ayrılır. Hata başarı sayılmaz. Sırlar/parola/token belgelenmez. Eşzamanlı ortak geçişler backend yetki ve atomiklik gerektirir.
- Her alt prompt tek sınırlı iş yapar; izin verilen dosyalar Çıktılar bölümüdür. Başka dosya gerekirse önce sözleşme gerekçesi güncellenir. Kodlama ve test adımları ayrı yürütülür; depo komutları/harici servis işlemleri kendiliğinden yetkilendirilmiş sayılmaz.
- Yeni davranış önce gereksinim + ölçülebilir AC + alt prompt; sonra gerçek DEV görev metni/sürüm; ardından kod incelemesi ve gerçek test kanıtı. Hazırlanan metin uygulandı sayılmaz.


## Güncel kümeler ve durumları

| Küme | Konu | Alt promptlar | AC sayısı | Kapsam |
|---|---|---|---|---|
| EV-00 | [Flutter projesini başlangıçtan kurma](../00-flutter-proje-baslangici.md) | P-EV-00.1…4 | 4 | Mevcut Flutter sözleşmesi |
| EV-01 | [Mimari ve başlangıç](../01-mimari.md) | P-EV-01.1…2 | 3 | Mevcut Flutter sözleşmesi |
| EV-02 | [Görev modeli, tekrar ve dönüşüm](../02-gorev-domain.md) | P-EV-02.1…4 | 10 | Mevcut Flutter sözleşmesi |
| EV-03 | [Yerel kalıcılık ve kaynak izolasyonu](../03-yerel-veri.md) | P-EV-03.1…3 | 7 | Mevcut Flutter sözleşmesi |
| EV-04 | [Kişisel görev ekranı ve editörü](../04-gorev-arayuzu.md) | P-EV-04.1…3 | 6 | Mevcut Flutter sözleşmesi |
| EV-05 | [Kişisel alışveriş](../05-alisveris.md) | P-EV-05.1…3 | 5 | Mevcut Flutter sözleşmesi |
| EV-06 | [Swift görünümü ve navigasyon](../06-gorsel-uyum.md) | P-EV-06.1…2 | 4 | Mevcut Flutter sözleşmesi |
| EV-07 | [Ayrı Firebase ortamı ve iOS çalışma zamanı](../07-firebase-ortami.md) | P-EV-07.1…2 | 4 | Mevcut Flutter sözleşmesi |
| EV-08 | [Hesap, doğrulama ve oturum](../08-hesap.md) | P-EV-08.1…6 | 10 | Mevcut Flutter sözleşmesi |
| EV-09 | [Ev, davet ve online veri tasarımı](../09-ev-backend.md) | P-EV-09.1…2 | 3 | Geniş backend planı; ev/davet uygulaması EV-15 |
| EV-10 | [Test, kanıt ve izlenebilirlik](../10-test-kalite.md) | P-EV-10.1…2 | 3 | Mevcut Flutter sözleşmesi |
| EV-11 | [E-posta marka düzenlemesi](../11-eposta-markasi.md) | P-EV-11.1…2 | 2 | Konsol engeli; uygulanmadı |
| EV-12 | [Swift ev/davet referansını yeniden oluşturma](../12-swift-ev-davet.md) | P-EV-12.1…3 | 4 | Swift kaynak eki; Flutter karşılığı EV-15 |
| EV-13 | [Swift ortak veri ve sıra referansını yeniden oluşturma](../13-swift-ortak-veri.md) | P-EV-13.1…3 | 5 | Taşınmamış Swift kaynak eki |
| EV-14 | [Swift yerel hatırlatma referansını yeniden oluşturma](../14-swift-hatirlatma.md) | P-EV-14.1…2 | 3 | Taşınmamış Swift kaynak eki |
| EV-15 | [Flutter ev ve davet](../15-ev-davet-flutter.md) | P-EV-15.1…6 | 10 | Uygulama + yerel test; DEV-015 yayın tamam; iki hesap kabulü bekliyor |
| EV-16 | [Ev yönetimi ve kararlı yenileme](../16-ev-yonetimi-ve-yenileme.md) | P-EV-16.1…9 | 10 | Düzeltme/yönetim, yayınlandı; manuel tekrar bekliyor |

Toplam **17 küme, 58 alt prompt, 93 AC**. Bunların 12 kümesi / 46 promptu / 76 AC'si mevcut Flutter geliştirme ve kalite kapsamıdır; kalanlar açık plan/engel/Swift referansıdır. Bu sayılar ekran/koleksiyon sayısı değildir. 51 K senaryosu ayrı ürün kabul kimlikleridir; AC ile bire bir aynı sayı olmak zorunda değildir.

[Her kriterin gerçek kod/test bağlantısı](../../teslim-belgeleri/08-izlenebilirlik.md) · [Ürün kabul matrisi](../../teslim-belgeleri/12-pdd-denetimi.md) · [Şartların incelemesi](../../teslim-belgeleri/12-pdd-denetimi.md) · [Küme şablonu](../SABLON.md) · [Gerçek görev şablonu](SABLON.md)

## Sürüm ve kullanım

18 Aralık v1.0/1.1: ilk geriye dönük uzlaştırma ve Swift ekleri. v1.2 / DEV-013: Flutter başlangıç fazı, somut küçük adımlar, tekil AC kanıtları ve güncel durum ayrımı tamamlandı. Eski gerçek DEV kayıtları yeniden yazılmadı. AC-EV-04.4'ün görev klavye kanıtı, ürün klavye testiyle karıştırılmayacak şekilde kapsamı açıklandı; yeni kriterler sona eklendi.

20 Aralık v1.3 / DEV-014: dokuz hesap testi kullanıcı kabulü ve koddan önce yazılan EV-15 ev/davet dilimi eklendi; yeni gerçek sonuçlar DEV-014 kaydındadır.


20 Aralık v1.4 / DEV-016: kullanıcı bulgularıyla EV-16 yönetim/yenileme fazı koddan önce yazıldı; 17 küme / 53 prompt / 90 AC. [Gerçek sonuç](../../dogrulama/DEV-016.md).

20 Aralık v1.5 / DEV-017: EV-16 v1.1 ile kişi yanında eylem ve sıradan üyenin açık onaylı gönüllü ayrılması eklendi; yeni P-EV-16.5 ve AC-EV-16.8…10. Yönetici devri ayrı kapsamdır.

20 Aralık v1.6 / DEV-018: EV-16 v1.2 ile eski çok sorumluluklu P-16.5 aynı işin beş küçük adımına ayrıldı. Toplam 58 prompt/93 AC; dört yeni prompt yeni uygulama/test veya geçmiş yürütme değildir. Eski v1.1 üretim etiketi/DEV-017 korunur.

## EV-17 eklenmesi

[Ortak alışveriş](../17-ortak-alisveris.md), v1.0: P-EV-17.1…5, AC-EV-17.1…6. Yeni geliştirme koddan önce; [DEV-019](DEV-019-ortak-alisveris.md). Güncel toplam **18 küme / 63 küçük prompt / 99 AC**. Önceki bölümdeki 17/58/93 sayıları DEV-018 anına aittir; EV-17 bu aşamaya beş prompt/altı kriter ekler.


## EV-18 — ortak görev temeli

[EV-18](../18-ortak-gorev-temeli.md) v1.0, P-18.1…5 / AC-18.1…7 koddan önce hazırlanıp [DEV-020](DEV-020-ortak-gorev-temeli.md) kapsamında uygulandı. Güncel toplam **19 küme / 68 küçük prompt / 106 AC**. Önceki toplamlar kendi aşamalarına aittir. Görev atama/üstlenme/dönüşüm ve hatırlatma sonraki dilimlerdir.


## EV-19 — atama ve üstlenme

[EV-19](../19-gorev-atama-ustlenme.md) v1.0, beş küçük prompt / yedi AC, koddan önce hazırlandı; [DEV-021](DEV-021-gorev-atama-ustlenme.md). Güncel toplam **20 küme / 73 prompt / 113 AC**. Eski toplamlar kendi aşamalarının kaydıdır.

## EV-20 — offline toparlanma
[EV-20](../20-offline-kuyruk-toparlanma.md) v1.0, dört küçük prompt / altı AC, koddan önce [DEV-022](DEV-022-offline-kuyruk-toparlanma.md) için yazıldı. Güncel **21 küme / 77 prompt / 119 AC**. Önceki toplamlar tarihsel aşamalardır.

## EV-21 — ortak günlük/haftalık tekrar
[EV-21](../21-ortak-gorev-tekrari.md) v1.0 dört prompt/yedi AC koddan önce [DEV-023](DEV-023-ortak-gorev-tekrari.md) için yazıldı. Güncel **22 küme/81 prompt/126 AC**. Canlı yayın açık kullanıcı onayıyla tamamlandı; yeni manuel kabul bekliyor; eski sayılar tarihsel aşamadır.

## EV-22 — otomatik yeniden bağlantı
[EV-22](../22-otomatik-yeniden-baglanti.md) v1.0 üç prompt/beş AC koddan önce [DEV-024](DEV-024-otomatik-yeniden-baglanti.md) için hazırlandı. Güncel **23 küme/84 prompt/131 AC**; eski toplamlar kendi aşamasının kaydıdır.

## EV-23 — dönüşümlü görev sırası
[EV-23](../23-donusumlu-gorev-sirasi.md) dört prompt/yedi AC koddan önce [DEV-025](DEV-025-donusumlu-gorev-sirasi.md) için hazırlandı. Güncel **24 küme/88 prompt/138 AC**; yayın açık onayla tamamlandı, yeni manuel kabul ayrı bekler.

## EV-24 — ayrılan üye görev uyarısı
[EV-24](../24-ayrilan-uye-gorev-uyarisi.md) üç prompt/beş AC koddan önce [DEV-026](DEV-026-ayrilan-uye-gorev-uyarisi.md) için hazırlandı. Güncel **25 küme/91 prompt/143 AC**; backend şeması/izni değişmedi.

## EV-25 — hesap ad soyad
[EV-25](../25-hesap-ad-soyad.md) üç prompt/beş AC koddan önce [DEV-027](DEV-027-hesap-ad-soyad.md) için yazıldı. Güncel **26 küme/94 prompt/148 AC**; eski toplamlar kendi aşamalarının kaydıdır.

## EV-26 — alışveriş üstlenme
[EV-26](../26-alisveris-ustlenme.md) üç prompt/beş AC koddan önce [DEV-028](DEV-028-alisveris-ustlenme.md) için yazıldı. Güncel **27 küme/97 prompt/153 AC**.

[EV-27](../27-ayrilan-uye-toplu-gorev-duzenleme.md): üç prompt/altı AC koddan önce [DEV-029](DEV-029-ayrilan-uye-toplu-gorev-duzenleme.md). Güncel **28 küme/100 prompt/159 AC**.


[EV-28](../28-gorev-hatirlatmalari.md): üç prompt/altı AC koddan önce [DEV-030](DEV-030-gorev-hatirlatmalari.md). Güncel **29 küme/103 prompt/165 AC**.


[EV-29](../29-masraf-paylastirma.md): üç prompt/altı AC [DEV-031](DEV-031-masraf-paylastirma.md) kodundan önce. Güncel **30 küme/106 prompt/171 AC**.


[EV-30](../30-masraflar-sekmesi.md): iki prompt/dört AC [DEV-032](DEV-032-masraflar-sekmesi.md) kodundan önce. Güncel **31 küme/108 prompt/175 AC**.


[EV-31](../31-masraflar-tam-modul.md): altı prompt/12 AC [DEV-033](DEV-033-masraflar-tam-modul.md) kodundan önce. Güncel **32 küme/114 prompt/187 AC**; tüm AC uygulandı demek değildir.

[EV-32](../32-prototip-kalan-plan.md): kalan plan için 3 prompt/4 AC. [EV-33](../33-finans-ayrilma-hata-bildirimi.md): ret uyarısı için 3 prompt/4 AC. [EV-34 v1.1](../34-gorev-ayrintisi-gecmis.md): görev ayrıntısı/geçmiş için 6 prompt/10 AC, state-marker bütçe sözleşmesi ilgili koddan önce. Güncel **35 küme/126 prompt/205 AC**; [DEV-036 gerçek kanıtı](../../dogrulama/DEV-036.md).

## EV-35 — kullanıcı bulgusu / gerçek istek
[EV-35](../35-gorev-gercek-istek-duzeltmesi.md), v1.0; P-EV-35.1…3 / AC-EV-35.1…4, düzeltmeden önce. Güncel **36 küme / 129 prompt / 209 AC**. [DEV-037](DEV-037-gorev-gercek-istek-duzeltmesi.md) ve [gerçek sonuç](../../dogrulama/DEV-037.md); manuel kabul/kaybolma açık.

## EV-36 — bildirim merkezi
[EV-36 v1.1](../36-bildirim-merkezi.md), P-EV-36.1…6 / AC-EV-36.1…12; v1.0 koddan önce, v1.1 toplu alıcı sınırından önce. [DEV-038](DEV-038-bildirim-merkezi.md), [kanıt](../../dogrulama/DEV-038.md). Güncel **37 küme/135 prompt/221 AC**; manuel kabul bekler.

## EV-37 — hesap/bildirim UI
[EV-37](../37-hesap-bildirim-ui.md) v1.0 koddan önce 3 prompt/5 AC; [DEV-039](DEV-039-hesap-bildirim-ui.md). Güncel **38 küme/138 prompt/226 AC**; backend/şema sayısı değişmedi.

DEV-040: [EV-38 v1.1](../38-karsilikli-yonetici-devri.md), altı prompt/on iki AC koddan önce; karşılıklı atomik devir, eski davet dönemi ve gerçek E14. Güncel **39 küme/144 prompt/238 AC; 11/14**. [Gerçek kanıt](../../dogrulama/DEV-040.md); manuel kabul bekliyor.

DEV-041: [EV-39 v1.2](../39-finans-v2.md), koddan önce 7 prompt/18 AC. Canonical finans/göç/şablon ve gerçek sınır testleri; güncel **40 küme/151 prompt/256 AC**, 14/14. [Gerçek sonuç](../../dogrulama/DEV-041.md), kullanıcı kabulü bekler.

DEV-042: [EV-40](../40-finans-bildirim-ui.md), koddan önce 4 prompt/5 AC; güncel 41 küme/155 prompt/261 AC. [Kanıt](../../dogrulama/DEV-042.md).

DEV-043: [EV-41 v1.1](../41-ev-arsivi.md), koddan önce 5 prompt/10 AC; güncel **42/160/271**. [Gerçek testler ve açık onaylı canlı yayın](../../dogrulama/DEV-043.md); manuel sonra beklenir.

DEV-044: [EV-42](../42-genel-ui-deneyimi.md) koddan önce5 prompt/10 AC; genel UI ve gezinme. Güncel43/165/281;15/15 aynı. [Gerçek sonuç](../../dogrulama/DEV-044.md).

DEV-045: [EV-43](../43-evim-hesabim-duzeni.md), koddan önce3P/6AC;44/168/287, teknik15/15 aynı. [Sonuç](../../dogrulama/DEV-045.md).

DEV-046: [EV-44](../44-filtre-ayrinti-ui.md) koddan önce4P/8AC; güncel45/172/295,15/15 aynı. [Gerçek sonuç](../../dogrulama/DEV-046.md).


## DEV-047 — Gider fişi
[EV-45](../45-gider-fisi.md) koddan önce4P/10AC; toplam46 küme/176P/305AC. [Gerçek kanıt](../../dogrulama/DEV-047.md); fiş yerel kod/demo hazır, canlı kurulum tamam; manuel kabul bekler. Yeni modal ekran ve teknik quota koleksiyon sayısına eklenmez.


## DEV-048 — Fiş görünürlüğü
[EV-46](../46-fis-gorunurlugu.md) koddan önce4P/8AC; toplam47 küme/180P/313AC. [Gerçek UI/sorgu/native/canlı kanıt](../../dogrulama/DEV-048.md).16 yapı/15 ekran; yeni görsel kabul bekler.


## DEV-049 — Masraf belgesi ve inceleme
[EV-47](../47-masraf-belgesi.md) koddan önce4P/10AC; toplam48 küme/184P/323AC. [Belge/PDF/zoom gerçek kanıtı](../../dogrulama/DEV-049.md);16 yapı/15 ekran aynı, manuel kabul bekler.


## DEV-050 — Belge kaldırma görünümü
[EV-48](../48-belge-kaldirma-ui.md) koddan önce2P/4AC; toplam49 küme/186P/327AC. [Tek kaldırma UI kontrolü/native kanıt](../../dogrulama/DEV-050.md);16/15 aynı, yeni görsel kabul bekler.

DEV-050 v1.1 / AC48.5: köşeli kaldır menüsü yuvarlatıldı; mevcut2 hedefli kontrol geçti.49/186/328;16/15 aynı. [Kanıt](../../dogrulama/DEV-050.md).

## EV-49 — İki cihaz çakışmasından toparlanma
[EV-49](../49-eszamanli-liste-toparlanma.md) koddan önce2P/5AC;50/188/333. [Sonuç](../../dogrulama/DEV-051.md).
