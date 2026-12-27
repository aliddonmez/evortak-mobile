# EvOrtak — Teknik prompt kayıtları

18 Aralık 2026. Güncel giriş: [Flutter başlangıçtan rehberi](../../onceki-belgeler/GERIYE-DONUK-TAMAMLAMA.md); ilk küme EV-00. İki farklı amaç aynı yerde birbirine karıştırılmaz:

- [kumeler/](KUME-DIZINI-onceki.md): güncel özellik sözleşmeleri, sıralı P-EV alt promptları, ölçülebilir AC-EV kriterleri ve çıktı yolları. Mevcut kapsam 18 Aralık'ta geriye dönük uzlaştırıldı; eski gerçek yürütme metni yerine geçmez.
- Bu dizindeki DEV kayıtları: gerçekte kullanılan teknik talimat, bağlam, sonuç ve eksikler. Eski DEV-001…010 metinleri bu uyarlamada değiştirilmedi.

Yeni görev önce ilgili küme ve gereksinimlerle hazırlanır, sonra kullanılan tam metin ve sürüm DEV kaydına sabitlenir. [Görev şablonu](SABLON.md), [küme şablonu](../SABLON.md), [PDD kuralları](../../onceki-belgeler/07-pdd-calisma-kurallari.md) ve [kod/test eşleştirmesi](../../onceki-belgeler/PDD-ESLESTIRME.md) birlikte kullanılır. Günlük konuşma kayıtları burada tutulmaz.

| Görev | Konu | Gerçek sonuç |
|---|---|---|
| [DEV-001](DEV-001-flutter-ilk-aktarim.md) | İlk kişisel görev/alışveriş | [İlk 22 test ve iOS](../../dogrulama/DEV-001.md) |
| [DEV-002](DEV-002-swift-arayuz-uyumu.md) | Swift arayüz düzeni | [23 test](../../dogrulama/DEV-002.md) |
| [DEV-003](DEV-003-gorev-uyari-akisi.md) | Manuel görev bulguları | [28 test](../../dogrulama/DEV-003.md) |
| [DEV-004](DEV-004-canli-swift-karsilastirma.md) | Canlı Swift karşılaştırması/form | [Sonuç ve farklar](../../dogrulama/DEV-004.md) |
| [DEV-005](DEV-005-kayit-islem-menusu.md) | Kayıt işlem menüsü | [29 test ve canlı menü](../../dogrulama/DEV-005.md) |
| [DEV-006](DEV-006-firebase-ios-yapilandirma.md) | Ayrı Firebase Apple yapılandırması | [Yerel hazırlık](../../dogrulama/DEV-006.md) |
| [DEV-007](DEV-007-flutterfire-kurulum.md) | Paket/CLI kurulumu | [Hazırlık sonucu](../../dogrulama/DEV-007.md) |
| [DEV-008](DEV-008-firebase-baslangic.md) | Core başlangıcı/fallback | [32 test, disk engeli sonrası çalışma](../../dogrulama/DEV-008.md) |
| [DEV-009](DEV-009-hesap-aktarimi.md) | Auth ve yerel UID izolasyonu | [52 test; canlı kabul kısmi](../../dogrulama/DEV-009.md) |
| [DEV-010](DEV-010-hesap-eposta-markasi.md) | E-posta markası | Firebase şablon düzenleme engeli; ayar değişmedi |
| [DEV-011](DEV-011-ogretmen-pdd-uyarlamasi.md) | Öğretmen örneği inceleme/PDD uyarlaması | [Belge kontrolü](../../dogrulama/DEV-011.md); uygulama kodu değişmedi |

[DEV-012](DEV-012-geriye-donuk-belgeleri-tamamlama.md): Eski Flutter/Swift kapsamının geriye dönük ayrıntılı belgeleri tamamlandı; [kontrol](../../dogrulama/DEV-012.md). Güncel kümeler 14 / alt prompt 32 / AC 51. Eski gerçek görevler korunur.

[DEV-013](DEV-013-flutter-pdd-tam-denetim.md): bütün belgeler ilk şart/örnek/proje kurallarıyla denetlendi; Flutter başlangıçtan tam geliştirilebilir sözleşmelere uzlaştırıldı. Güncel 15 küme/43 prompt/73 AC ve tekil kanıtlar; [doğrulama](../../dogrulama/DEV-013.md). Önceki satırların sayıları kendi aşamalarının tarihsel özetidir.

[DEV-014](DEV-014-ev-davet-aktarimi.md): dokuz hesap testi kullanıcı kabulü; ev/davet Flutter implementasyonu, koddan önce EV-15 sözleşmesi. [Gerçek doğrulama](../../dogrulama/DEV-014.md): 71 Flutter testi ve 52 demo rules kontrolü; canlı kurulum/yayın/kabul ayrı. Güncel toplam 16 küme / 49 prompt / 83 AC.


[DEV-015](DEV-015-firestore-frankfurt-yayini.md): kullanıcı onayıyla Frankfurt ücretsiz default Firestore kurulum ve ev/davet rules yayını; [gerçek sonuç](../../dogrulama/DEV-015.md). Billing kapalı, ücretsiz kota etkin, yayın kaynağı aynı, kimliksiz okuma 403. Canlı iki hesap kabulü bekliyor.

[DEV-016](DEV-016-ev-yonetimi-duzeltmeleri.md): kullanıcı ad titremesi/offline retry bulguları; owner ev kapatma/üye çıkarma/pasif davet geçmişi yönetimi. [80 Flutter / 89 rules kontrolü ve native/yayın sonucu](../../dogrulama/DEV-016.md). Güncel 17 küme / 53 prompt / 90 AC; kullanıcı tekrar kabulü bekliyor.

[DEV-017](DEV-017-uye-satiri-ve-ayrilma.md): kişi adının yanında çıkarma ve sıradan üyenin gönüllü ayrılması; [84 Flutter / 114 demo kontrolü, normal iOS ve yayın sonucu](../../dogrulama/DEV-017.md). Yönetici devri/sahipsiz ev yok; kişisel veri korundu. Güncel 17 küme / 54 prompt / 93 AC.


[DEV-018](DEV-018-detayli-sart-ve-pdd-denetimi.md): özgün şart/örnek/kod/kanıt ayrıntılı denetimi ve belge tutarsızlıklarının giderilmesi; [gerçek sonuç](../../dogrulama/DEV-018.md). Güncel 17 küme/58 küçük prompt/93 AC, 39 lib/84 test ve 114 demo kontrolü; uygulama davranışı/eski DEV kayıtları değişmedi.

[DEV-019](DEV-019-ortak-alisveris.md): son hedefli ev kabulü ve yeni ortak alışveriş dilimi; [sonuç](../../dogrulama/DEV-019.md). EV-17 v1.0 koddan önce; 18 küme/63 prompt/99 AC. Kişisel JSON korunur; ortak görev/finans sonraki dilimdir.


[DEV-020](DEV-020-ortak-gorev-temeli.md): tek seferlik ortak görev CRUD/gerçek yapan/geri alma; ortak revision ve workspace altyapısını alışverişle yeniden kullanma. Koddan önce EV-18 v1.0; [gerçek sonuç](../../dogrulama/DEV-020.md), [manuel liste](../../dogrulama/ORTAK-GOREV-MANUEL-TESTLER.md). 19 küme/68 prompt/106 AC.


[DEV-021](DEV-021-gorev-atama-ustlenme.md): görev sorumlusu, self claim/release, gerçek yapan ve eski belge okuma; [gerçek sonuç](../../dogrulama/DEV-021.md). EV-19 v1.0 koddan önce; 20 küme/73 prompt/113 AC.

[DEV-022](DEV-022-offline-kuyruk-toparlanma.md): manuel atama 9 hatası, pending yazıda etkisiz yenilemenin düzeltilmesi, sınırlı toparlama ve iOS ağ geri gelişi. [Gerçek sonuç](../../dogrulama/DEV-022.md); 21 küme/77 prompt/119 AC. Kullanıcı yeniden kabulü ayrı bekler.

[DEV-023](DEV-023-ortak-gorev-tekrari.md): ortak günlük/haftalık tek successor, reciprocal zincir ve atomik undo/delete; [gerçek sonuç](../../dogrulama/DEV-023.md). 130 Flutter/259 demo, native doğrulandı; açık kullanıcı onayıyla canlı yayın/güncelleme tamamlandı. 22/81/126.

[DEV-024](DEV-024-otomatik-yeniden-baglanti.md): ortak tekrar kullanıcı 1–7 geçti/8 bekliyor kaydı; internet geri gelince mevcut kuyruğun otomatik ve sınırlı aralıklarla toparlanması. [Gerçek sonuç](../../dogrulama/DEV-024.md), 23/84/131; yeni otomatik radyo kabulü ayrı bekler.

[DEV-025](DEV-025-donusumlu-gorev-sirasi.md): planlanan sıra/gerçek yapan ayrımı, aktif order ve atomik successor/undo; [hedefli kanıt](../../dogrulama/DEV-025.md). Tam uygulama regresyonu açılmadı; canlı yayın/güncelleme açık onayla tamam, yeni manuel kabul ayrı. 24/88/138.

[DEV-026](DEV-026-ayrilan-uye-gorev-uyarisi.md): ayrılan sorumlu/sıra üyesi için canlı uyarı ve mevcut editöre doğrudan düzeltme; [hedefli sonuç](../../dogrulama/DEV-026.md). 25/91/143, yeni production yayını yok.

[DEV-027](DEV-027-hesap-ad-soyad.md): Hesabım profil adı, güvenli mevcut UID Auth update ve form; [hedefli sonuç](../../dogrulama/DEV-027.md). 26/94/148. Rules yayını yok, yeni manuel profil kabulü ayrı.

[DEV-028](DEV-028-alisveris-ustlenme.md): UR-06/K-06-03 self claim/release, isim etiketi ve güvenli purchase/reset; [30 hedefli Flutter/34 shopping-only demo ve yayın durumu](../../dogrulama/DEV-028.md). 27/97/153; yeni manuel kabul ayrı.

[DEV-029](DEV-029-ayrilan-uye-toplu-gorev-duzenleme.md): önizleme/Uygula toplu açık görev düzeltme; [38 hedefli Flutter/18 bulk-only demo ve native/manuel durumu](../../dogrulama/DEV-029.md). Rules yayını yok; 28/100/159.


[DEV-030](DEV-030-gorev-hatirlatmalari.md): yerel iOS görev hatırlatmaları; [hedefli kanıt/native ve manuel sınır](../../dogrulama/DEV-030.md). 29/103/165; rules yayını yok.


[DEV-031](DEV-031-masraf-paylastirma.md): onaylı kuruş sırası, eşit/özel masraf önizlemesi; [28 hedefli kontrol ve native/manuel sınır](../../dogrulama/DEV-031.md). 30/106/171.


[DEV-032](DEV-032-masraflar-sekmesi.md): HTML referansından Masraflar sekmesi; [11 hedefli kontrol](../../dogrulama/DEV-032.md). 31/108/175.


[DEV-033](DEV-033-masraflar-tam-modul.md): tam modül görevi; [EV-31 ve gerçek bekleyenler](../../dogrulama/DEV-033.md). 32/114/187; fiş hariç modülün son gerçek kanıtı DEV-033 sonucundadır.

[DEV-034](DEV-034-prototip-kalan-plan.md) kalan planı güncelledi; [DEV-035](DEV-035-finans-ayrilma-hata-bildirimi.md) finans ret uyarısını tamamladı. [DEV-036](DEV-036-gorev-ayrintisi-gecmis.md) görev ayrıntısı ve gerçek geçmiş modülünü uyguladı; [sonuç ve manuel bekleyenler](../../dogrulama/DEV-036.md). Güncel 35/126/205; gerçek 8/12, sonraki modül yok.

[DEV-037](DEV-037-gorev-gercek-istek-duzeltmesi.md), [EV-35](../35-gorev-gercek-istek-duzeltmesi.md): koddan önce 3 prompt/4 AC; gerçek batch/rules sınır düzeltmesi. Güncel **36/129/209**; [kanıt ve açık kaybolma](../../dogrulama/DEV-037.md).

[DEV-038](DEV-038-bildirim-merkezi.md), [EV-36 v1.1](../36-bildirim-merkezi.md): 6 prompt/12 AC; alıcıya özel atomik uygulama içi olay, hesap görünürlük tercihi ve yetkili link. Güncel **37/135/221**, gerçek 10/13; [sonuç/manuel bekleyenler](../../dogrulama/DEV-038.md).

[DEV-039](DEV-039-hesap-bildirim-ui.md), [EV-37](../37-hesap-bildirim-ui.md): kullanıcının üç UI iyileştirmesi; 3 prompt/5 AC. Güncel **38/138/226**; 10/13 değişmedi. [Gerçek hedefli sonuç](../../dogrulama/DEV-039.md).

DEV-040: [EV-38 v1.1](../38-karsilikli-yonetici-devri.md), altı prompt/on iki AC koddan önce; karşılıklı atomik devir, eski davet dönemi ve gerçek E14. Güncel **39 küme/144 prompt/238 AC; 11/14**. [Gerçek kanıt](../../dogrulama/DEV-040.md); manuel kabul bekliyor.

DEV-041: [EV-39 v1.2](../39-finans-v2.md), koddan önce 7 prompt/18 AC. Canonical finans/göç/şablon ve gerçek sınır testleri; güncel **40 küme/151 prompt/256 AC**, 14/14. [Gerçek sonuç](../../dogrulama/DEV-041.md), kullanıcı kabulü bekler.

DEV-042: [EV-40](../40-finans-bildirim-ui.md) koddan önce 4 prompt/5 AC; güncel 41/155/261. [Hedefli UI sonucu](../../dogrulama/DEV-042.md).

DEV-043: [EV-41 v1.1](../41-ev-arsivi.md), koddan önce 5 prompt/10 AC; güncel **42/160/271**. [Gerçek testler ve açık onaylı canlı yayın](../../dogrulama/DEV-043.md); manuel sonra beklenir.

DEV-044: [EV-42](../42-genel-ui-deneyimi.md) koddan önce5 prompt/10 AC; genel UI ve gezinme. Güncel43/165/281;15/15 aynı. [Gerçek sonuç](../../dogrulama/DEV-044.md).

DEV-045: [EV-43](../43-evim-hesabim-duzeni.md), koddan önce3P/6AC;44/168/287, teknik15/15 aynı. [Sonuç](../../dogrulama/DEV-045.md).

DEV-046: [EV-44](../44-filtre-ayrinti-ui.md) koddan önce4P/8AC; güncel45/172/295,15/15 aynı. [Gerçek sonuç](../../dogrulama/DEV-046.md).
