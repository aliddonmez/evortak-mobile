# EvOrtak — HTML referanslı kalan geliştirme planı

**Son kullanıcı kabulleri:** Gerçek iPhone görev alarmı/iptal ve görsel/PDF geçti; fatura alarmı ertesi gün Türkiye10.00 bekler. Eski görev kaybolması tekrar etmedi; aktif tekrar eden hata diye sunulmaz. Son genel kontrol/teslim ve onaylı GitHub gönderimi ayrıca tamamlanacak.

**DEV-051 güncel:** İki cihaz tekrar görevinde ret sonrası liste kapanması hedefli düzeltildi; [PDD/kaynak/60 test ve tek manuel tekrar](../dogrulama/DEV-051.md).50/188/333;16/15 aynı. Kullanıcı üçüncü tekrar görev yarışını geçti bildirdi; yaklaşık1sn geçici ekran sonrası otomatik toparlanıyor. Kullanıcı4–6 ile finans/devir iki cihaz paketlerini de geçti bildirdi. Diğer OS/PDF/koşullu kabuller ve push ayrı bekler.

**DEV-050 v1.2 güncel:** Belge kaldırma menüsü tek yüzey, ince simge ve normal metinle sadeleştirildi. [2 hedefli kontrol, görsel inceleme, analiz/native kanıtı](../dogrulama/DEV-050.md).49 küme/186P/328AC;16/15 aynı. Kullanıcı son menü görünümünü kabul etti; DEV-047…050 belge/UI kod-test-belge paketinin GitHub gönderimini açıkça onayladı. Diğer bekleyen kabuller ayrı tutulur.


**DEV-049 güncel:** Masraf eki artık Belge: JPEG/PNG/PDF, Fotoğraflar/Dosyalar seçimi; tam ekran görsel pinch/çift dokunma/sığdır ve iOS PDFKit yerel okuma. [49 Flutter/120 demo backend/8 native parser/analiz/iOS/canlı kanıt](../dogrulama/DEV-049.md); [tek4 manuel kontrol](../dogrulama/BELGE-MANUEL-TESTLER.md) bekler.48 küme/184P/323AC;16 yapı/15 ekran, para/yetki/1MiB/500 bütçe aynı. Onaysız push/sonraki faz yok.


**DEV-048 güncel:** Fiş başlık/tutar altında belirgin; yeni giderde isteğe bağlı kayıt sonrası seçici ve listede hazır fiş işareti. [38 Flutter/108 demo backend/analiz/native/canlı kanıt](../dogrulama/DEV-048.md); [yalnız4 yeni manuel kontrol](../dogrulama/FIS-UI-MANUEL-TESTLER.md) bekler. DEV-047 işlev kabulü kullanıcı bildirimiyle geçti.47 küme/180P/313AC;16 yapı/15 ekran aynı. Push ve sonraki faz ayrı onay bekler.


**DEV-047 güncel:** Kullanıcı Blaze/Iowa deposunu kurdu; [fiş kanıtı](../dogrulama/DEV-047.md): test edilmiş iki rules yayında, konum/IAM/anonim ret doğrulandı.16 yapı/15 ekran; fiş manuel kabulü bekler. Sonraki final fazı/push başlatılmaz.


22 Aralık 2026 · v1.0 / DEV-034 · Kullanıcı bu sırayla devam edilmesini istedi. [DR-01…08](02-gereksinimler.md), [öğretmenin PDD yöntemi](PDD-ORNEK-INCELEMESI.md), [HTML kaynak değerlendirmesi](PROTOTIP-REFERANSI.md) esas alınır. Swift salt okunur görsel/davranış referansıdır.

**DEV-046 güncel:** Kullanıcının ödeme geçmişi filtresi ve görev/masraf ayrıntısı UI geri bildirimi uygulandı. [Gerçek56 test/analiz/native kanıtı](../dogrulama/DEV-046.md), [üç kısa görsel kontrol](../dogrulama/FILTRE-AYRINTI-UI-MANUEL-TESTLER.md).45/172/295;15 yapı/15 ekran aynı. Önceki UI fac20d7 ile kullanıcı onayıyla gönderildi. DEV-046 son görünümü kullanıcı tarafından kabul edildi ve UI kod/test/PDD paketinin GitHub gönderimine açık onay verildi. Final faz ve eski koşullu açıklar ayrıca bekler.

## Sayım kuralı ve ürün sınırı

Bir veri hedefi ancak kalıcı backend yolu, bağımsız iş kimliği/ilişkisi/yaşam döngüsü, gerçek okuma-yazma akışı ve backend yetki kanıtıyla uygulanmış envantere girer. Aynı olayın kopyası, UID klasörü, Auth alanı, enum, aggregate/cache ve `financeChecks`/`_state` sayılmaz. Ekran kendi kullanıcı amacı, erişilebilir navigasyonu ve çalışan veri/işlem/hata durumlarıyla sayılır; onay penceresi ve ekle/düzenle varyantı ayrı sayılmaz.

Prototipteki 24 gezinme başlığı bu sayıları kendiliğinden sağlamaz. Kullanıcının kart bağlamama kararı sürer: mevcut Spark/Firestore ve yerel iOS bildirimleri kullanılır; bu plan ücretli Functions, zamanlayıcı, Storage veya harici ücretli servis gerektirmez. Fiş/görev fotoğrafı aktarımı bekler; UR-09 nihai ürün açığıdır, öğretmenin şartından silinmedi ve 15+15 hedefine ulaşmak için sayılmadı.

## Hedef veri envanteri — 15 tekil iş yapısı

Yollar tasarım hedefidir; D08…D11 ve D13…D15 uygulandı; D12 henüz uygulanmadı. Gelecek alanların tam tür/null/sınır/indeks ve geçiş kuralları ilgili modül kodundan önce ayrıntılı PDD'de kesinleştirilir.

| ID | Yapı / gerçek veya hedef yol | İş gerekçesi / durum |
|---|---|---|
| D01 | Ev — `households/{home}` | Ortak alan, yönetici ve aktif kişiler; mevcut |
| D02 | Aktif üyelik — `users/{uid}/membership/current` | Kullanıcının tek güncel evi; mevcut |
| D03 | Ev üyesi profili — `households/{home}/members/{uid}` | Ev içinde görünen ad/kimlik; mevcut |
| D04 | Davet — `invitations/{id}` | Süreli, iptal edilebilir, tek kullanımlık katılma; mevcut |
| D05 | Görev — `households/{home}/tasks/{id}` | Planlanan/açık veya tamamlanmış iş ve sıradaki gerçekleşme; mevcut |
| D06 | Alışveriş ürünü — `households/{home}/shopping/{id}` | Ürün, miktar, alındı ve üstlenme; mevcut |
| D07 | Gider — `households/{home}/expenses/{id}` | Tutar, kişi/pay snapshot'ı, borç ve fatura dönemi; mevcut |
| D08 | Görev gerçekleşme geçmişi — `households/{home}/taskCompletions/{event}` | Bir görevin tamamlanma/geri alma geçmişini, gerçek yapanı ve eski başlık/sorumlu snapshot'ını görev değişse/silinse de korur; mevcut — DEV-036 |
| D09 | Bildirim tercihi — `users/{uid}/notificationPreferences/current` | Hesaba bağlı uygulama içi olay tercihleri cihazlar arasında kalır; OS izni ve cihaz alarm anahtarıyla aynı kayıt değildir; mevcut — DEV-038 |
| D10 | Uygulama içi bildirim — `users/{uid}/notifications/{id}` | Belirli alıcıya yöneltilen, okunabilen/gizlenebilen olay; borç/onay veya transfer kaydının kendisi değildir; mevcut — DEV-038 |
| D11 | Yönetici devir talebi — `households/{home}/adminTransfers/{id}` | Eski yönetici teklif eder; hedef kabul/ret verir; rol kabulde atomik değişir; mevcut — DEV-040 |
| D12 | Ev arşivi — `householdArchives/{home}` | Kapanmış evin keşfi, kapanış nedeni/zamanı ve ayrı salt-okunur erişim hakkı; aktif üyelikten farklı yaşam döngüsü; uygulandı, canlı kurallar yayımlandı — DEV-043 |
| D13 | Ödeme bildirimi — `households/{home}/expenses/{expense}/financePayments/{id}` | Borçlu–alacaklı tutarı ve bekleyen/onay/ret/geri çekme; ev genelinde taraf/durum/geçmiş sorgusu; mevcut — DEV-041 |
| D14 | Ödeme düzeltme talebi — `households/{home}/expenses/{expense}/paymentCorrections/{id}` | Bir onaylı ödemeye birden çok tarihsel karşılıklı düzeltme isteği/kararı; tek ödeme status alanıyla karıştırılmaz; mevcut — DEV-041 |
| D15 | Aylık fatura şablonu — `households/{home}/billTemplates/{id}` | Seri, asıl vade günü, ödeyen ve etkinlik; ayın gerçek tutarı/borcu giderde, şablonda otomatik tahakkuk yok; mevcut — DEV-041 |

DEV-041 ile D13/D14 gerçek canonical yaşam döngülerine ayrıldı. V1 giderlerde eski gömülü ledger geçişe kadar tek kaynaktır; V2 giderde payments boş, yalnız doğrulanmış toplamlar ve paymentIDs bağlantıları vardır. Immutable V1 arşivi ikinci değiştirilebilir para kaynağı değildir. D15 dönem giderinden bağımsız düzenlenip durdurulur; yeni ay boş tutarlıdır. İç içe D13/D14 yolu eski kimlikleri çakışmasız aynen korur; ev/taraf/durum sorguları collection-group + homeID ile gerçek kaynağı kullanır. [Tek geçiş sözleşmesi](../modules/finans-v2.md).

## Yeni veri yapılarının işlem, yetki ve kabul sözleşmesi

| Yapı | Ana alanlar ve ilişki | İşlem / yetki / test kapısı |
|---|---|---|
| D08 | eventID, taskID, actorUID/ad snapshot, plannedUID, başlık snapshot, completedAt, undoAt/undoBy, kaynak revision | Güncel görev tamamlama/geri alma ile aynı atomik pakette oluştur/güncelle; üyeler detaydan okur. Serbest tarih/yapan değiştirme ve fiziksel geçmiş silme yok. Aynı tamamlamadan tek olay; undo'dan sonraki yeni tamamlama yeni olay. Mevcut eski kayıtta bulunmayan olaylar uydurulmaz. Çift cihaz, undo, görev silme, sıra ve üyelik kaybı testleri. |
| D09 | UID, inAppEnabled, taskChanges, payments, invitations, revision/updatedAt | Yalnız hesabın sahibi okur/değiştirir; UID değişiminde sızıntı yok. Yerel iOS izni veya mevcut alarm tercihi uzaktan açık hale getirilmez. Oturum yeniden açma/ikinci cihaz/varsayılan/eski tercih koruma testi. |
| D10 | id, recipientUID, homeID, eventID/type, actorUID, nesne referansı, kısa güvenli metin, createdAt/readAt/hiddenAt | Olay yetkili kaynak geçişine bağlı ve deterministik kimlikle tek üretilir; gönderen rastgele alıcı/metin ekleyemez. Yalnız alıcı okur/okundu veya gizli yapar; konuya gitmede güncel üyelik tekrar kontrol edilir. Ret/geri çekme/iptalde eski mesaj geçerli mali durum gibi gösterilmez. Üye kaybı, alıcı/ilgili kişi, tekrar ve offline testsiz yayın yok. |
| D11 | id, homeID, fromUID, toUID, targetMembershipKey, status, createdAt/decidedAt/decidedBy, revision | Yalnız güncel yönetici, kendisi dışındaki aktif üyeye teklif eder/iptal eder. Yalnız hedef kabul/reddeder. Kabul talep+home.ownerID'yi birlikte günceller; eski yönetici üye kalır. Paralel teklifler/iptal/kapanma/ayrılan hedef/stale karar/dış ev test edilir. Devretmek borcu veya üyeliği kendiliğinden silmez. |
| D12 | archiveID/homeID, ev adı snapshot, archivedBy/At, authorizedReaderUID, kaynak şema/revision ve geçmiş referansları | UR-11'in son üye akışı: açık finans yokken açık onayla arşivle; ev kapanışı+aktif üyelik bitişi+arşiv hakkı birlikte. İlk kapsam yalnız son kapatan üyeye read-only; normal ayrılmış eski üyelere genel erişim açılmaz. Kaynak geçmiş fiziksel taşınıp silinmez. Eski kapatılmış evlere otomatik yeni erişim verilmez. İptal/borç/başka UID/arşive yazı/oturum değişimi testi. |
| D13 | homeID, expenseID, payment (eski 8 alan ve aynı payment.id), correctionID, sourceRevision | Canonical alt belge gerçek ödeme lifecycle kaynağıdır; ev/taraf/durum collection-group sorgusu. Tarihsel olaylar giderin korunmuş history'sinde, yeni bağımsız sunucu tarihi uydurulmaz. Gider aggregate/guard ile atomik; gerçek göç/yarış/yetki testli — DEV-041. |
| D14 | id/homeID/expenseID/paymentID, requester/counterparty, status/revision, createdAt/decidedAt, decisionOp, sourceRevision, legacy | Her istek ayrı korunur; yalnız karşı taraf karar verir, canonical correctionID stale kararı engeller. Eski istemci olay zamanı açık etiketli; para/guard/correction atomik — DEV-041. |
| D15 | id, creator, payer, title, category, anchor, active, revision, lastOp, lastYear/lastMonth, sourceID | Creator düzenler/durdurur; geçmiş gider/borç değişmez. Açık eylemle deterministic boş taslak; anchor/ay sonu/ayrılan payer/tekrar testli — DEV-041. |

Finans geçmişi/audit için CRUD'un silme kolu fiziksel silme olmak zorunda değildir; iş kuralına göre ret/geri çekme/karşılıklı düzeltme/durdurma kullanılır ve neden belgelenir. Bildirimler transfer/finans yetkisini vermez. Her tablo için indeksler yalnız kullanılan sorguya göre hazırlanır; sorgu yetki testi yapılmadan açılmaz.

## Hedef ekran envanteri — 15 farklı kullanıcı amacı

| ID | Ekran türü | Durum / navigasyon ve işlev |
|---|---|---|
| E01 | Bugün / görev listesi | Mevcut |
| E02 | Görev ekleme–düzenleme | Mevcut; iki varyant tek sayım |
| E03 | Alışveriş | Mevcut |
| E04 | Ürün ekleme–düzenleme | Mevcut; iki varyant tek sayım |
| E05 | Hesabım | Mevcut; giriş/kayıt/oturumlu durumları tek sayım |
| E06 | Evim / üye ve davet yönetimi | Mevcut |
| E07 | Hatırlatma ayarları | Mevcut bağımsız Scaffold/ayar amacı; yeni tercih alanları bu ekranı ikinci kez saydırmaz |
| E08 | Masraf paylaşım hesaplayıcısı | Mevcut; geçici hesaplama, gider listesi değildir |
| E09 | Masraflar listesi | Mevcut |
| E10 | Masraf ekleme–düzenleme | Mevcut |
| E11 | Masraf detayı / ödeme ve geçmiş | Mevcut; alt kart/dialoglar yeni ekran sayılmaz |
| E12 | Görev ayrıntısı ve gerçekleşme geçmişi | Mevcut — DEV-036: görev listesinden ayrı route; sorumlu/üstlenen/yapan, tekrar/sıra, tamamla/undo ve sunucudan gerçek geçmiş |
| E13 | Bildirim merkezi | Mevcut — DEV-038: mevcut zili ortadan kaldırmadan açık Bildirimler girişi; alıcıya ait liste/okundu/gizle/nesneye git, doğru erişim kaybı durumu |
| E14 | Yönetici devri | Mevcut — DEV-040: Evim'den ayrı route; yönetici hedef ve teklifi, hedef gelen istek ve kabul/ret durumunu görür. Rol varyantları tek ekran |
| E15 | Ev arşivleri | DEV-043 uygulandı, canlı kurallar yayımlandı: Hesabım → Ev arşivleri; erişimli ev seçimi ve salt okunur geçmiş; boş/yetkisiz/hata ve geri. Liste/detay düzeni bu hedefte bir ekran sayılır |

Yeni navigasyon alt çubuğa zorunlu yeni sekmeler eklemez; Bugün/Alışveriş/Masraflar/Hesabım korunur. Her yeni ekran loading/error/empty/bulunamadı/iptal, UID-ev sınırı, 320 genişlik/2x metin ve erişilebilir eylemlerle doğrulanır. Demo etkileşim veya yalnız taslak sayfa tamamlandı sayılmaz.

## Uygulama sırası ve bitiş kapıları

| Faz | Sınırlı çıktı / ön koşul | Tamamlanınca hedef envanter (yalnız bütün kanıtı geçerse) |
|---|---|---|
| 0 | DEV-033 masraf manuel kabulü; bulgu varsa ayrı hedefli düzeltme. Kod yeniden yazılmaz. Yeni modül tasarımı hazırlanabilir; finans şema geçişi bu kabulden önce başlamaz | 7 / 11 |
| 1 | Görev ayrıntısı + D08 gerçek gerçekleşme geçmişi; mevcut tamamlama/undo/sıra/kayıt koruma | 8 / 12 |
| 2 | D09 hesap tercihleri + D10 uygulama içi bildirim + E13; önce mevcut olaylar için sunucuda doğrulanabilir alıcı/tekrar sözleşmesi | 10 / 13 |
| 3 | D11 + E14 karşılıklı yönetici devri; aktif üyelik/finans kuralları korunur | 11 / 14 |
| 4 | D15 ayrı fatura şablonu ve mevcut form/detaydan gerçek yönetimi; eski dönem kimlikleri/alarmlar korunur | 12 / 14 |
| 5 | D13/D14 bağımsız mali kayıtlar ve mevcut detayda ev/taraf/durum geçmişi; aşağıdaki güvenli V1→V2 geçiş kapısı zorunlu | 14 / 14 |
| 6 | D12 + E15 son üyeye salt okunur ev arşivi; aktif üyelik ile arşiv hakkı ayrımı | 15 / 15 |
| 7 | Final: gerçek kaynak/yol/ekran envanteri, kalan UR/K/DR ve fiş ertelemesi, geniş regresyon, gerçek çok hesap/OS kabulü, PDD/rapor/sunum ve GitHub teslim paketi | Kabul kanıtıyla ≥15 / ≥15 |

Bu tablo tahmini süre/yüzde veya tamamlandı listesi değildir. Karşılanmayan kabul kriteri fazı kapatmaz. Geçerli bir hedef bağımsız iş gerekçesi sağlayamazsa boş koleksiyonla doldurulmaz; aynı prototip/kapsam içinde plan revize edilip öğretmen sayımına uygun gerçek alternatif seçilir. İzin verilmeden commit/push/mesaj veya ücretli hizmet açılmaz.

## Şema geçişi ve ücretsiz ortam kapısı

Faz 4/5 mevcut çalışan finansı etkiler. Ayrıntılı sürümlü tasarımda eski gider/payment/reversal/series verisi okunmalı; yeni canonical kayda geçişle aynı borç iki kez sayılmamalı. Aggregate yalnız doğrulanmış projeksiyon olmalı; iki değiştirilebilir para kaynağı oluşturulmamalı. Büyük geçmiş küçük partilerle aktarılacaksa yarıda kesinti, yeniden başlatma, doğrulanmış tamamlanma ve güvenli aktivasyon tasarlanmalı; istemcinin “tamamlandı” iddiasına tek başına güvenilmemeli. Kaynak eski kayıtlar silinmez. Eski istemci finans guard'ını atlayamamalı; işlem eski şema/UID/ev değişimiyle karışmamalı.

Firestore belge boyutu, işlem yazı sayısı, rules belge erişimi ve 1000 ifade bütçesi tasarımda ölçülür. 12 katılımcı sınırı, 12 eski→12 farklı kişi, büyük ödeme geçmişi, partial commit/yarış ve idempotency doğrudan demo testleri olmadan üretim geçişi yapılmaz. Bu modülün sonunda yeni geniş finans ve etkilenen ev/görev/alışveriş regresyonu gerekir. Mevcut DEV-033'ün 69/352 sonuçları yeni şemayı doğrulamaz.

Bildirimler ilk dilimde uygulama içidir; yerel zamanlı görev/fatura alarmı mevcut düzende kalır. App kapalıyken uzaktan push teslim garantisi verilmez. İlgili kaynağın gerçek ve yetkili olayına bağlı üretim Spark üzerinde rules ile kanıtlanamazsa bildirim fazı tamamlandı sayılmaz; izinsiz Functions/Blaze açılmadan sözleşme revize edilir. Çok üyeli olaylarda alıcı fan-out maliyeti ve tekrar tekilliği ayrıca test edilir.

## Her modülün PDD ve test kapısı

1. Bu plan + ilgili UR/K/DR + HTML'nin ilgili akışı + mevcut kararlar karşılaştırılır. Sadece gerçekten eksik ürün kararı varsa ilgili aşamada kısa soru sorulur.
2. Küçük EV/P/AC sözleşmesi **koddan önce**: alan/tür/null/sınır/ilişki, sorgu/indeks, rol ve işlem matrisi, offline, göç, ekran/hata/iptal ve çıktı yolları. Bu yol haritası o ayrıntılı modül sözleşmesinin yerine geçmez.
3. MVVM+Repository/domain ayrımıyla sınırlı implementasyon; gerçek DEV talimatı ve kaynak–test izi kaydı.
4. Önce hedefli domain/VM/repository/widget ve doğrudan backend izin/ret/yarış/UID/veri koruma testleri. Kullanıcıya kapsam söylenir. Finans göçü/ortak yetki değişimi ve finalde geniş regresyon; etkilenmeyen son geçer testler rutin olarak tekrar edilmez.
5. Gereken iOS build/Keychain/kaldırmadan güncelleme ve kişisel kayıt koruma. Manuel senaryolar Ali yönetici, Saner/Mert üye bağlamıyla kısa, koşulları açık hazırlanır. Yapılmayan cihaz/OS testi bekler.
6. Gerçek envanter yalnız kanıtı olan yapılar/ekranlarla güncellenir; modül sonu Şart/PDD durumu bildirilir. Belgede planlanan nesne/ekran yeni “mevcut” sayısına eklenmez.

Faz 1 kod/test/yayın tamamlandı; **DEV-036 tek manuel kabulü bekleniyor**. Sonraki bildirim modülü başlatılmadı. Masraf manuel kabulü ayrıca açık; DEV-034 plan turu yalnız belgeydi; DEV-036 uygulama kanıtı kendi sonucundadır. [EV-32](../prompts/32-prototip-kalan-plan.md) · [gerçek DEV-034 kontrolü](../dogrulama/DEV-034.md).

DEV-036 güncel kanıtı: [modül sonucu](../dogrulama/DEV-036.md), [tek manuel paket](../dogrulama/GOREV-AYRINTISI-GECMIS-MANUEL-TESTLER.md). Faz sayıları önceki hedef basamaklarını gösterir; mevcut 8/12, yeni kanıtla güncellendi.

DEV-037 kullanıcı bulgusu: sıralı tamamlama kurallarındaki değerlendirme sınırı düzeltildi/yayımlandı. Ayrı aktif görev kaybolması nedeni henüz doğrulanamadı; **Faz 1 kabulü açık**, sonraki faz başlamaz. [Gerçek kanıt](../dogrulama/DEV-037.md); 8/12 değişmedi.

DEV-038: Kullanıcı yeni modülü açıkça yetkilendirdi. Bildirim merkezi/hesap tercihleri kod/test/yayın/sürüm kanıtı [DEV-038](../dogrulama/DEV-038.md) içindedir; 10/13. Bildirim manuel kabulü beklenir; eski kaybolma nedeninin açık olması ayrıca korunur, o bulgu kapatılmadı. Sonraki yönetici devri modülü başlatılmaz.

DEV-039: Kullanıcı bildirim testlerini geçti bildirdi. Ad yanında küçük düzenleme, yinelenen başlığın kaldırılması ve Bugün zilinden rozetli merkeze erişim UI düzeltmesidir. [Kanıt](../dogrulama/DEV-039.md); 10/13, backend aynı. Sonraki modül başlamadı.

DEV-040 güncel: Faz 3 ekran/backend/yayın/test/veri koruma tamamlandı; kullanıcı manuel sonucu beklenir. [Kanıt](../dogrulama/DEV-040.md); 11/14. Sonraki Faz 4 başlatılmadı. Önceki tarihli “başlamaz/bekliyor” satırları tarihsel aşama kayıtlarıdır; bu üst güncel durum esas alınır.

DEV-040 kullanıcı kabul güncellemesi: Kullanıcı bildirimi: manuel paketin 1–8 adımları geçti; iki cihazda eşzamanlı kabul/iptal testi bekliyor. Bu bildirim asistanın yeni cihaz testi değildir. Otomatik yarış testlerinin sonucu değişmedi. Sonraki modül başlatılmadı. Sıradaki plan Faz 4 bağımsız fatura şablonlarıdır; bu tur başlanmadı.

DEV-041 güncel: Faz 4–5 tek kullanıcı göreviyle tamamlandı; gerçek 14/14 ve manuel kabul beklenir. Teknik financeLegacy/financeMigrations kayıtları D12 sosyal ev arşivi diye sayılmaz. Sonraki D12/E15 başlamadı. Tarihli eski sayılar/durumlar kendi aşama kayıtlarıdır. [Gerçek sonuç](../dogrulama/DEV-041.md).

DEV-042: finans kullanıcı kabulü geçti; iki cihaz/gerçek OS bekler. Kullanıcı isteğiyle yalnız finans/bildirim UI sadeleştirildi; [kanıt](../dogrulama/DEV-042.md). 14/14 aynı; görsel geri bildirim bekler, sonraki modül yok.

DEV-042 kullanıcı sonucu: sade UI kabul edildi, son finans/UI GitHub ara sürümü açıkça yetkilendirildi. İki cihaz ve gerçek OS bildirimi bekler; sonraki modül başlamadı.

DEV-043: Son-üye arşivi kaynakları taşımadan son kapatana salt okunur hak verir; otomatik arşiv backfill/reopen/export yok. Kod/test hazır; ilk incelemenin istediği açık kullanıcı onayı alındı ve canlı rules yayını tamamlandı. Manuel sonuç ve push ayrı; final aşama başlatılmadı. Eski tarihli plan notları kendi aşamasının kaydıdır.
