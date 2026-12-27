# EvOrtak — Belge giriş noktası

**Normal teslim:** [Teslim belgeleri rehberi](../teslim-belgeleri/README.md) ve [teslim içeriği](../teslim-belgeleri/11-teslim-icerigi.md).

Aşağıdaki mevcut belge ve aşama kayıtları korunmuştur. Gerçek prompt/sonuç kayıtlarının tarihçesi olarak kullanılabilir; normal teslimin ana analiz/PDD okuma sırası yukarıdaki rehberdedir. Deneme dosyaları normal teslim seçimine dahil değildir.

---

# EvOrtak — Flutter PDD belge rehberi

**Son kullanıcı kabulleri:** Gerçek iPhone görev alarmı/iptal ve görsel/PDF geçti; fatura alarmı ertesi gün Türkiye10.00 bekler. Eski görev kaybolması tekrar etmedi; aktif tekrar eden hata diye sunulmaz. Son genel kontrol/teslim ve onaylı GitHub gönderimi ayrıca tamamlanacak.

**DEV-051 güncel:** İki cihaz tekrar görevinde ret sonrası liste kapanması hedefli düzeltildi; [PDD/kaynak/60 test ve tek manuel tekrar](../dogrulama/DEV-051.md).50/188/333;16/15 aynı. Kullanıcı üçüncü tekrar görev yarışını geçti bildirdi; yaklaşık1sn geçici ekran sonrası otomatik toparlanıyor. Kullanıcı4–6 ile finans/devir iki cihaz paketlerini de geçti bildirdi. Diğer OS/PDF/koşullu kabuller ve push ayrı bekler.

**DEV-050 v1.2 güncel:** Belge kaldırma menüsü tek yüzey, ince simge ve normal metinle sadeleştirildi. [2 hedefli kontrol, görsel inceleme, analiz/native kanıtı](../dogrulama/DEV-050.md).49 küme/186P/328AC;16/15 aynı. Kullanıcı son menü görünümünü kabul etti; DEV-047…050 belge/UI kod-test-belge paketinin GitHub gönderimini açıkça onayladı. Diğer bekleyen kabuller ayrı tutulur.


**DEV-049 güncel:** Masraf eki artık Belge: JPEG/PNG/PDF, Fotoğraflar/Dosyalar seçimi; tam ekran görsel pinch/çift dokunma/sığdır ve iOS PDFKit yerel okuma. [49 Flutter/120 demo backend/8 native parser/analiz/iOS/canlı kanıt](../dogrulama/DEV-049.md); [tek4 manuel kontrol](../dogrulama/BELGE-MANUEL-TESTLER.md) bekler.48 küme/184P/323AC;16 yapı/15 ekran, para/yetki/1MiB/500 bütçe aynı. Onaysız push/sonraki faz yok.


**DEV-048 güncel:** Fiş başlık/tutar altında belirgin; yeni giderde isteğe bağlı kayıt sonrası seçici ve listede hazır fiş işareti. [38 Flutter/108 demo backend/analiz/native/canlı kanıt](../dogrulama/DEV-048.md); [yalnız4 yeni manuel kontrol](../dogrulama/FIS-UI-MANUEL-TESTLER.md) bekler. DEV-047 işlev kabulü kullanıcı bildirimiyle geçti.47 küme/180P/313AC;16 yapı/15 ekran aynı. Push ve sonraki faz ayrı onay bekler.


**DEV-047 güncel:** [Fiş kod/PDD/test ve canlı kanıt](../dogrulama/DEV-047.md) hazır; Iowa Storage+Firestore rules yayında, manuel fiş kabulü bekler.46/176/305;16 anlamlı veri yapısı/15 ekran, öğretmen final kabulü değildir. Önceki UI40f513d kullanıcı onayıyla gönderildi; fiş pushu ayrıca onaylanır.


**DEV-046 güncel:** Kullanıcının ödeme geçmişi filtresi ve görev/masraf ayrıntısı UI geri bildirimi uygulandı. [Gerçek56 test/analiz/native kanıtı](../dogrulama/DEV-046.md), [üç kısa görsel kontrol](../dogrulama/FILTRE-AYRINTI-UI-MANUEL-TESTLER.md).45/172/295;15 yapı/15 ekran aynı. Önceki UI fac20d7 ile kullanıcı onayıyla gönderildi. DEV-046 son görünümü kullanıcı tarafından kabul edildi ve UI kod/test/PDD paketinin GitHub gönderimine açık onay verildi. Final faz ve eski koşullu açıklar ayrıca bekler.

20 Aralık 2026 · Güncel teslim belgeleri `docs/` altında. [Başlangıçtan geliştirme rehberi](GERIYE-DONUK-TAMAMLAMA.md) ilk okuma noktasıdır; Swift görsel/davranış referansı ve ayrı kaynak eki olarak korunur.

| Sıra | Belge | Kapsam |
|---|---|---|
| 1 | [Proje özeti](01-proje-ozeti.md) | Ürün ve gerçek Flutter kapsamı |
| 2 | [Gereksinimler](02-gereksinimler.md) | 12 UR / 56 K / 8 DR |
| 3 | [Mimari](03-teknik-mimari.md) | MVVM + Repository; kişisel ve ev kapsamları |
| 4 | [Veri](04-veri-modeli.md) | Yerel JSON, Auth ve ev/davet Firestore şeması |
| 5 | [Ekranlar](05-ekranlar-ve-akislar.md) | Alan, eylem, navigasyon, hata ve iptal |
| 6 | [Erişim](06-yetkilendirme.md) | Auth ve ev/davet backend kuralları |
| 7 | [PDD kuralları](07-pdd-calisma-kurallari.md) | Küçük prompt, sürüm ve gerçek kanıt |
| 8 | [Prompt kümeleri](../prompts/kayitlar/KUME-DIZINI-onceki.md) | 45 küme / 172 prompt / 295 AC |
| 9 | [Kod/test eşleştirmesi](PDD-ESLESTIRME.md) | Eski kapsam + EV-15 kaynak ve test bağlantıları |
| 10 | [Kabul matrisi](KABUL-MATRISI.md) | Ürün koşulları ve kabul sınırları |
| 11 | [İlk şart denetimi](SARTLARA-UYGUNLUK.md) | Öğretmen örneği ve proje kuralları |
| 12 | [Gerçek görevler](../prompts/kayitlar/DIZIN-onceki.md) | DEV-001…021; geçmiş korunur |
| 13 | [Kurulum ve deneme](CALISTIRMA.md) | Hazırlık, emulator ve canlı kabul |

## Mevcut modüller

[Başlangıç](../modules/uygulama-baslangici.md) · [Görevler](../modules/gorevler.md) · [Alışveriş](../modules/alisveris.md) · [Kalıcılık](../modules/kalicilik.md) · [Hesap](../modules/hesap.md) · [Ev/davet](../modules/ev-davet.md).

Son uygulama [DEV-017](../dogrulama/DEV-017.md): kişi adı/eylem aynı satırda; sıradan üyeye kendi satırında Evden ayrıl eklendi. Yönetici ayrılamaz, mevcut Evi sil seçeneği korunur. 84 Flutter testi / 114 demo rules kontrolü ve analiz geçti; normal iOS güncellemesi ve Flutter rules yayını tamam. Kişisel veriler korundu; son beş hedefli test 21 Aralık kullanıcı bildirimiyle geçti. Diğer eski koşullu testler topluca geçti sayılmaz. Önceki ad titremesi/timeout/yönetim düzeltmeleri DEV-016 tarihçesindedir.

Güncel [DEV-018 denetimi](../dogrulama/DEV-018.md): kaynak davranışı değişmeden 84 Flutter ve 114 demo kontrolü yeniden geçti; güncel karar/kabul/faz/teslim notları uzlaştırıldı. Ayrılma UR-11'e bağlandı; geniş son prompt güncel v1.2'de küçültüldü. [Şart raporu](SARTLARA-UYGUNLUK.md) belge uyumunu ve tamamlanmamış final 15+15/merkezi veri/Git işlerini ayrı gösterir.

Dokuz hesap testi kullanıcı bildirimiyle geçti: [manuel sonuç](../dogrulama/HESAP-MANUEL-SONUCLAR.md). EV-15 sözleşmesi koddan önce yazıldı; ev oluşturma, üyeler/kendi adı, yönetici daveti, önizleme/açık kabul/iptal ve native link/kopyala/paylaş uygulandı. [DEV-014](../dogrulama/DEV-014.md): 71 Flutter testi, 52 demo Firestore kontrolü, temiz analiz ve normal iOS doğrulaması. Test türleri canlı üretim kabulü yerine geçmez.

Canlı `evortak-flutter` Firestore Frankfurt (`europe-west3`) Standard ücretsiz kota ile oluşturuldu ve kurallar yayımlandı; ücretli faturalandırma kapalı. [DEV-015 doğrulaması](../dogrulama/DEV-015.md). Ev/davet son hedefli kabulü kullanıcı bildiriminde; bütün eski 49 adımın kabulü ayrı. Hesaplı kişisel görev/ürünler hâlâ UID yerel JSON'da. DEV-019 ile ortak alışveriş bağlandı; ortak görevler sonraki dilimdir. 15 online yapı/15 çalışan ekran hedefi tamamlanmadı. Mail marka ayarı DEV-010 Firebase engelinde; destek yanıtı doğrulanmadı.

## Kaynak ve gelecek kapsam

[Swift ev/davet kaynak eki](yardimci-referanslar/ev-davet-referansi.md) tarihsel referanstır; çalışan Flutter karşılığı EV-15'tir. [Ortak veri](yardimci-referanslar/ortak-veri-referansi.md) ve [hatırlatma](yardimci-referanslar/hatirlatma-referansi.md) Swift kaynak ekleridir; yerel Flutter hatırlatma ilk dilimi DEV-030 ile uygulanmıştır. [Plan](AKTARIM-PLANI.md), [kararlar](../modules/KARAR-KAYDI.md), [örnek incelemesi](PDD-ORNEK-INCELEMESI.md), [AGENTS](../../AGENTS.md) ve [teslim rehberi](../../TESLIM-REHBERI.md) birlikte okunur. Eski gerçek DEV kayıtları yeniden yazılmaz.

## DEV-019 — güncel ortak alışveriş

[EV-17](../prompts/17-ortak-alisveris.md) koddan önce yazıldı; Evimiz alışveriş CRUD/alındı/yine lazım gerçek zamanlı Firestore kaynağına bağlandı. Kişisel listeler taşınmaz. Revision çakışması atomik reddedilir; cache/bekleyen/sunucu onayı ayrıdır. [Manuel ortak alışveriş kabulünde](../dogrulama/ORTAK-ALISVERIS-MANUEL-TESTLER.md) 1–7 ve 9 kullanıcı bildirimiyle geçti; iki açık cihazlı 8. test bekliyor. Güncel gerçek kontrol ve yayın/build durumu [DEV-019](../dogrulama/DEV-019.md) içindedir; önceki DEV sayıları kendi aşamalarının kanıtıdır.


[HTML prototip referansı](PROTOTIP-REFERANSI.md): kullanıcı tarafından yeniden sağlanan başlangıç prototipinin ekran/akış değerlendirmesi. Finans, ödeme, fotoğraf ve ev yönetimi tasarımında mevcut kurallar çerçevesinde başvurulur; uygulama/test kanıtı değildir.

## DEV-020 — güncel ortak görev temeli

[EV-18](../prompts/18-ortak-gorev-temeli.md) ile Evimiz tek seferlik görev ekle/düzenle/sil/tamamla/geri al bağlandı. Gerçek yapan UID ve sunucu zamanı korunur; sahte profil adı reddedilir. Kişisel tekrar ve alışveriş değişmez. [Gerçek kontroller](../dogrulama/DEV-020.md); [Cihaz testlerinde](../dogrulama/ORTAK-GOREV-MANUEL-TESTLER.md) 1–8 kullanıcı bildirimiyle geçti; 9 gerçek iki cihaz yarışı bekliyor. Sonraki kapsam atama/üstlenme ve ortak tekrar/dönüşümdür. Güncel **19 küme/68 prompt/106 AC**. Alışveriş kullanıcı 1–7/9 kabulü korunur, 8 gerçek yarış bekler.


## DEV-021 — güncel görev atama ve üstlenme

Ortak göreve nullable sorumlu, Ben üstleniyorum / yalnız kendi claim'inde Üstlenmeyi bırak eklendi. Planlanan/üstlenen/yapan ayrı; complete claim'i temizler ve assignment'ı korur, undo assignment'ı korur. Eski task belgeleri optional alanlarla okunur; kişisel kayıt/alışveriş korunur. [Yeni açıklamalı testler](../dogrulama/GOREV-ATAMA-MANUEL-TESTLER.md) henüz bekliyor; [gerçek kanıt](../dogrulama/DEV-021.md). Güncel 20 küme/73 prompt/113 AC. Sonraki ürün adımı ortak günlük/haftalık tekrar ve dönüşümlü sıradır.

## DEV-022 — en güncel offline düzeltme
Atama 9'da kullanıcı hata bildirdi: ağ dönünce çizgi kalıyor, yenileme etkisiz, B'de claim yok. Bekleyen yazı artık açık onay durumunda gösterilir; pull refresh / Bağlantıyı yeniden dene mevcut SDK kuyruğunu toparlar. iOS ağ geri gelişi güncel pending modelleri yeniden bağlamayı dener; bağlantı sinyali başarı değildir. [Kanıt](../dogrulama/DEV-022.md) ve [9. testi yeniden deneme](../dogrulama/GOREV-ATAMA-MANUEL-TESTLER.md) ayrı. Güncel **21 küme/77 prompt/119 AC**; 15+15 ve final Git teslimi açık.

## DEV-023 — en güncel durum
Atama offline 9 tekrar kabulü kullanıcı bildirimiyle geçti. Ortak Her gün/Her hafta ve tek sonraki kayıt/atomik undo-delete uygulandı; dönüşümlü sıra sonraki dilim. [130 Flutter/259 demo ve normal native kanıt](../dogrulama/DEV-023.md). **Açık kullanıcı onayıyla canlı rules yayımlandı; sürüm güncellendi, kayıtlar korundu.** [Yeni manuel liste](../dogrulama/ORTAK-TEKRAR-MANUEL-TESTLER.md) artık uygulanabilir. Güncel 22/81/126; 15+15/final teslim açık.

## DEV-024 — en güncel otomatik bağlantı
Ortak tekrar **1–7 kullanıcı bildirimiyle geçti, 8 gerçek iki cihaz yarışı bekliyor**. Manuel bağlantı ihtiyacı için güncel pending modeller otomatik takip edilir; online/resumed hızlandırır, ACK/ret/idle/background/dispose durdurur. [Kanıt ve yeni tek odaklı deneme](../dogrulama/DEV-024.md). Güncel 23/84/131; dönüşümlü sıra sonraki ürün dilimi, 15+15/final açık.

## DEV-025 — güncel dönüşümlü sıra
Otomatik ağ geri gelişi kullanıcı kabulü geçti. Dönüşümlü günlük/haftalık sıra kodu hazır: başka yapan olsa da planlanan sıra bir ilerler; claim/erteleme ilerletmez. [66 hedefli Flutter / 41 görev backend kontrolü ve native kanıt](../dogrulama/DEV-025.md); **açık onayla kurallar yayımlandı, sürüm güncellendi ve kişisel kayıtlar korundu.** [Yeni manuel testler](../dogrulama/DONUSUMLU-GOREV-MANUEL-TESTLER.md) şimdi uygulanabilir. 24/88/138, 15+15/final açık.

## DEV-026 — güncel ayrılan üye uyarısı
Açık görevde ayrılan sorumlu veya gelecekteki sıra üyesi için uyarı ve mevcut formda düzeltme düğmesi eklendi. Kişi sessiz atlanmaz; tek aktif üyeyle sıra kapatılabilir. [25 hedefli kontrol / normal iOS güncellemesi / kişisel veri korunumu](../dogrulama/DEV-026.md). Yeni manuel kabul bekliyor. Güncel 25/91/143; rules/şema ve ekran/yapı sayısı değişmedi.

## DEV-027 — güncel Hesabım ad soyad
Mevcut signed-in hesapta kalıcı ad-soyad ekleme/düzenleme ve doğru hesabın adını gösterme eklendi. Firebase Auth displayName kullanılır; ev görünen adları kendiliğinden değişmez. [30 hedefli kontrol/native ve manuel durum](../dogrulama/DEV-027.md). Güncel 26/94/148; yeni kullanıcı K-01-05 ile 12 UR/52 K/8 DR, bağımsız ekran/Firestore yol sayısı aynı.

## DEV-028 — güncel alışverişi üstlenen kişi
Ortak üründe self claim/release ve diğer üyelerde doğru ad etiketi; edit koruma, purchase/reset claim temizliği eklendi. [30 hedefli Flutter/34 shopping-only demo ve tamamlanan normal yayın/güncelleme](../dogrulama/DEV-028.md), [yeni manuel liste](../dogrulama/ALISVERIS-USTLENME-MANUEL-TESTLER.md). Önceki bildirilmemiş kabuller varsayılmaz. 27/97/153; 15+15/final açık.

## DEV-029 — toplu görev düzeltme
Ayrılan üyelerin açık görevleri önizleme/Uygula ile tek atomik pakette düzeltilir; geçmiş/kişisel/sağlam kayıtlar korunur. [Hedefli kanıt, kurulum ve kısa manuel test](../dogrulama/DEV-029.md). 28/100/159; yeni kullanıcı K-05-05 eklendi, 15+15/final açık.

[DEV-030](../dogrulama/DEV-030.md): hesap/cihaz görev hatırlatma tercihi, iOS izin/zamanlama/iptal ve scope koruması. Hedefli kanıt ve gerçek OS manuel kabulü ayrı.

[DEV-031](../dogrulama/DEV-031.md): hatırlatma kullanıcı kabulü geçti. Masraf paylaştırma önizlemesi ve kullanıcı onaylı kuruş sırası uygulandı; kalıcı gider/borç sonraki dilim. [Modül](../modules/masraf-paylastirma.md).

[DEV-032](../dogrulama/DEV-032.md): HTML referansıyla Alışveriş yanında Masraflar sekmesi; mevcut hesaplama buradan açılır. Kalıcı gider/ödeme sonraki dilim.

[DEV-033](../dogrulama/DEV-033.md): fiş hariç kalıcı gider/fatura/ödeme modülü uygulandı; kullanıcı politikaları onaylı, Spark/kartsız devam. Son kanıt ve tek manuel kabul paketi kayıtta.

[DEV-035](../dogrulama/DEV-035.md): borç nedeniyle ayrılma/çıkarma/silme reddinde görünür hata uyarısı. Masraf 6 küçük tekrar bekler; 12 Bugün→zil üzerinden açıklandı, 13 bekliyor. Yeni modüle geçilmedi.

DEV-035 sonrası kullanıcı test kabulü: masraf hata uyarısı ve fatura alarmı planlama/kaldırma geçti. Gerçek iki cihaz 13 ve gerçek saatte OS gösterimi ayrı açık. Sıradaki modül görev ayrıntısı/gerçekleşme geçmişi; [güncel kabul kaydı](../dogrulama/MASRAFLAR-MANUEL-TESTLER.md).

[DEV-037](../dogrulama/DEV-037.md): gerçek Dart batch ile sıralı görev 1000 ifade hatası yeniden üretildi ve rules dispatch düzeltildi; 21 hedefli Flutter/396 backend geçti. Kullanıcının ayrı kaybolma bulgusu açıklanamadı, manuel kabul açık; sonraki modül yok. Güncel PDD 36/129/209, envanter 8/12.

[DEV-038](../dogrulama/DEV-038.md): alıcıya özel gerçek uygulama içi bildirim merkezi, hesaba bağlı kalıcı görünürlük tercihleri, okundu/gizle/restore ve yetkili kaynak linkleri. Yerel görev/fatura alarmı/OS ayrı, push/Blaze yok. 10 yapı/13 ekran; [tek manuel paket](../dogrulama/BILDIRIM-MERKEZI-MANUEL-TESTLER.md) beklenir.
