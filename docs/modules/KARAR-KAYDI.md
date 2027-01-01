# EvOrtak — Karar kaydı

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../prompts/Rules/general_rules.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

20 Aralık 2026 · Kaynak ve DEV-014…017 ile güncel sözleşme durumu. Burada “referansta kesin” olmak, Flutter'da uygulanmış olmak değildir. Yeni varsayımsal iş kuralı eklenmedi.

| Karar | Kesinleşmiş mevcut/reference davranış | Kaynak | Flutter durumu |
|---|---|---|---|
| KD-01 / AK-01 | guest kalıcı ve ayrı; giriş otomatik aktarım/paylaşım izni değildir | PersonalWorkspace; Swift HouseholdCollectionRepository | Yerel UID ayrımı var |
| KD-02 / AK-02 | E-posta/parola; kayıtta en az 6 görünen karakter, eşleşme; parola dönüştürülmez; sıfırlama genel yanıt | AccountRules, AccountViewModel | Var; Apple giriş kapsam dışı |
| KD-03 / AK-03 kısmi | Tek aktif ev; ev adı 2–60 UTF-16 birimi; kurucu yönetici | Swift Household / FirestoreHouseholdRepository / rules | Flutter kod/rules var; canlı tekrar bekliyor |
| KD-04 / AK-03 kısmi | Daveti yönetici üretir/iptal eder; en fazla 7 gün; tek kullanım; 64 küçük hex kimlik; preview tüketmez | Swift HouseholdInvitation / DavetAkisi / rules | Flutter evortak scheme/iOS binding ve rules var; native manuel kabul bekliyor |
| KD-05 / AK-04 kısmi | Doğrulanmış güncel ev üyeleri ortak görev/alışveriş CRUD yapar; kişisel veriye üyelik yetki vermez | Swift rules, OrtakAlisveris, OrtakGorevler | Backend aktarımı bekliyor |
| KD-06 / AK-04 kısmi | Her üye yalnız kendi 1–40 karakter görünen adını yazar; e-posta ev profiline kopyalanmaz | Swift FirestoreHouseholdMembers / rules | Flutter ad profili/read-write var |
| KD-07 / AK-05 | Sonraki tamamlanmışsa geri alma reddedilir. Açık sonraki kayıt kaldırılır; açık tekrarda bilinçli düzenlenen başlık/tarih/tekrar korunur | TaskRules; DEV-003; Swift dönüşüm notu | Yerel/saf kural var |
| KD-08 / AK-05 kısmi | Görev silme sonraki kaydı kendiliğinden silmez; silinen sonraki kaydı işaret eden önceki bağlantı ve tekrar temizlenir | Flutter TaskRules.delete | Yerel var; ortak silme ayrı paket gerektirir |
| KD-09 / AK-06 kısmi | Günlük/haftalık tekrar takvim hesabıyla, planlanan tarihten ve tamamlamadan sonraki ilk uygun tarihe; atlama birden çok açık görev üretmez | Flutter nextDate; Swift TaskSchedule | Yerel var; cihazlar arası saat dilimi politikası açık |
| KD-10 / AK-06 kısmi | Dönüşüm 2–50 farklı aktif üye; sıradaki ID assignedTo ile eşleşir; başkası yapsa da planlanan sıra ilerler | TaskRules.nextTurn; Swift TaskRotation / rules | Saf kural var; ortak ekran/backend yok |
| KD-11 / AK-07 kısmi | Görev ve alışveriş ayrı revizyonlu koleksiyon paketleri; eski revision yazısı bütünüyle reddedilir; farklı iki kayıt da çakışabilir | Swift FirestoreCollectionStore / ilgili Firebase notları | Flutter bulut aktarımı yok |
| KD-12 / AK-07 kısmi | Davet/ev oluşturma ve görünen ad güncellemesi online transaction; sıradan ortak liste işlemleri Firestore offline kuyruğu | Swift repository'ler | Ev/davet/ad Flutter online transaction; ortak liste kuyruğu henüz yok |
| KD-13 / AK-11 kısmi | Yerel hatırlatma var; uzaktan üstlenme bildirimi/FCM, uygulama kapalıyken diğer cihaz değişikliğine tepki yok | Swift TaskReminderPlan / GorevAtama | Flutter hatırlatma yok |
| KD-14 / AK-13 | Ayrı Flutter Firebase Core/Auth ortamı; ilk doğrulama iOS. Swift canlı ortamı değiştirilmez | DEV-006…009 | Core/Auth ve ev/davet Firestore Frankfurt yayında; ortak listeler yerel |

## Gerçekten açık kalan kararlar

AK-03'te ürünün toplam ev kapasitesi; AK-04'te yeni finans/ayrılma yönetim yetkileri; AK-06'da ortak zaman dilimi ve aylık fatura; AK-07'de gelecekteki ek/kuyruk politikası; AK-08/09 para ve ödeme geçiş ayrıntıları; AK-10 kota/dosya sınırları; AK-11 uzaktan bildirim; AK-12 kapanış/arşiv; AK-14 final tarihi. Bunların mevcut Swift'te tamamlandığına kanıt yoktur. 02 belgesinin açık karar tablosu bu kayıtla birlikte okunur; kaynakta bulunan kararlar tekrar kullanıcıya sorulmaz.


## Yeni Flutter kararları — EV-16/17

KD-15: owner ev silmesi fiziksel purge değil deletedAt kapatma işaretidir; aktif yetki/davetler kapanır, owner current atomik silinir, diğer pasif current kendi server yüklemesinde temizlenir. Bu salt-okunur finans arşivi değildir.

KD-16: owner diğer üyeyi üç belge atomik geçişle çıkarır; sıradan üye de yalnız kendisini aynı geçişle çıkarabilir. Owner gönüllü ayrılamaz; devir henüz yok. Kişisel JSON/Auth korunur. Bu UR-11/K-11-03 alt kapsamıdır; borç/devir/arşiv kapıları finans fazında ayrıca gerekir.

KD-17: ad aynı ev yenilenirken korunur; istek UI bekleme sınırı 15 saniyedir, timeout backend iptali garantisi değildir. Metadata-only olaylar profil sorgusu döngüsü yaratmaz. Bu UR-12'nin ortak kuyruk/eşitlemesinin tamamı değildir.

KD-18 / DEV-019: Ortak veri aktarımının ilk çalışan dilimi alışveriştir. Swift'in koleksiyon revision ve native offline batch yaklaşımı korunur; cache/pending/ack ayrılır. Bir kaynakta bekleyen paket varken ikinci yazı açılmaz. Açık formdan ayrılmak zaten kuyruğa alınmış paketin iptali değildir. İptal düğmesi pending durumda “Kapat” olarak sunulur. Diğer kişisel kayıtlar otomatik paylaşılmaz. Ortak görevler/atama/dönüşüm daha sonra aynı yetki/atomiklik ilkeleriyle ele alınır.


KD-19 / 21 Aralık: Kullanıcı başlangıç HTML prototipini ek tasarım/akış referansı olarak yeniden sağladı. [Değerlendirme](../teslim-belgeleri/05-ekranlar-ve-akislar.md) kaynak kimliğini, mevcut kararlarla uyumu, demo sınırlarını ve açık politika ayrıntılarını kaydeder. Önceki kararlar veya AK kayıtları bu kaynakla kendiliğinden değiştirilmez; ilgili modülde önce bilinen kararlar ve prototip aranır. Bu belge incelemesi yeni ürün özelliği değildir.

KD-20 / 21 Aralık: Kullanıcı projenin öğretmen tarafından notlandırılacak bir ders ödevi olduğunu ve her ilerlemede öğretmen şartları/PDD örneğiyle uyumun kendisine hatırlatmadan kontrol edilip bildirilmesini öncelik olarak belirtti. Kalıcı süreç AGENTS ve 07-PDD kurallarına işlendi. Yardımcı Swift/HTML referansları bu şartların önüne geçmez. Bu kayıt yeni ürün özelliği veya tam proje denetimi sonucu değildir.

KD-21 / DEV-021: Swift'teki sorumlu/üstlenen/yapan ayrımı Flutter'da uygulanır. Yeni sorumlu aktif üyeden seçilir; eski üye referansı değişmeden saklandığında yalnız geçmiş/sunumdur, erişim sağlamaz. Claim yalnız self ve boş göreve, release yalnız kendi claim'ine; inaktif eski claim'i devralma yeni davranışı eklenmez. Mevcut güncel üye gerçek completion ile claim'i temizleyebilir; assignment korunur. Eski forma gelen yeni task değişikliği kullanıcı onayı olmadan ezilmez; form yeniden açılır. Ortak tekrar/dönüşüm ayrı dilimdir.

## 22 Aralık 2026 — DEV-022 pending ve yeniden bağlantı
Bekleyen SDK yazısı iptal/başarı/ret sayılamaz. UI'daki 15 s yalnız beklemeyi sınırlar; aynı kuyruk korunur ve ikinci mutation engellenir. Pending load artık no-op değildir. Recovery disable/enable aynı DB için tekildir, enable finally çağrılır. NWPathMonitor yalnız yol ipucudur; server erişimi/ACK kanıtı değildir. Geç ACK/ret ve UID/dispose izolasyonu korunur. Swift, rules ve billing değiştirilmez; [kanıt](../dogrulama/DEV-022.md).

## DEV-023 — ortak tekrar güncellemesi
Günlük/haftalık önce, dönüşümlü üye sırası sonraki dilim olarak küçültüldü. Reciprocal previousTaskId yalnız shared wire; tek batch zincir tutarlılığı backend'de doğrulanır. Backend tam yerel takvim algoritması hesaplıyor denmez; ileri tarih/aynı repetition/actor/revision karşılıklı bağ doğrulanır. Ortak saat dilimi AK-06 ayrı açık kalır. İlk canlı yayın otomatik onayda engellendi; kullanıcı özel yayın/güncelleme onayını açıkça verdikten sonra tamamlandı. [Gerçek durum](../dogrulama/DEV-023.md).

## DEV-024 — otomatik bağlantı
Native ağ olayı tek toparlama tetikleyicisi değildir. Güncel kuyruk uygulama aktifken 5/10/15 s sınırlı aralıkla takip edilir; online/resumed hızlandırır, ACK/ret/idle/background/scope/dispose durdurur. Otomatik deneme ön plan spinner değildir; manuel düğme alternatif kalır. Yeni yazı/SDK paketi/rules/billing değişmez. [Gerçek sonuç](../dogrulama/DEV-024.md).

## DEV-025 — dönüşümlü görev
KD-10 sırası Flutter ortak göreve uygulanır: 2–50 farklı aktif üye, atanmış kişi order[index], completion bir ilerletir ve sarar; actual actor sırayı yeniden yazmaz. İnaktif üye otomatik atlanmaz, açık sırayı kullanıcı düzeltir. Undo asıl planlanan sıra/index bilgisini döndürür; child başlık/tarih/repeat tercihleri korunur, repeat kapanmışsa sıra da temizlenir. Yeni canlı yayın ayrı onaya sunulur. [Gerçek sonuç](../dogrulama/DEV-025.md).

## DEV-026 — ayrılan üye uyarısı
Açık ortak görevde assignedTo veya herhangi bir rotation üyesi evden ayrılmışsa beklemeden uyarı+mevcut forma düzeltme eylemi gösterilir. Kullanıcı açıkça sırayı kapatırsa formdaki ayrılmış sorumlu da temizlenir; aktif sorumlu korunur. Kaydet öncesi hiçbir kayıt değişmez; otomatik sıra atlama/yeni backend yetkisi eklenmez. [Gerçek sonuç](../dogrulama/DEV-026.md).

## DEV-027 — hesap ad soyad
Hesap sahibini ayırt etmek için tek Ad soyad alanı Firebase Auth displayName içinde optional saklanır, trim+1–80 grapheme/kontrol karakteri validasyonu vardır. Ev profil adları/aktör geçmişi otomatik senkronlanmaz. İsim rol/kimlik kanıtı değildir; UID sınırı ve current-user profile update esastır. [Gerçek sonuç](../dogrulama/DEV-027.md).

## DEV-028 — alışveriş üstlenme
K-06-03 için self shopping claim uygulanır. Purchase actual-person geçmişi eklemez; başka güncel üye ürünü alındı yapabilir ve claim temizlenir. Üstlenen evden ayrıldıysa devralma yeni izni yok; mevcut purchase yetkisiyle sonuçlandırılır. Eski form güncel üstlenme bilgisini sessiz ezmez. [Gerçek sonuç](../dogrulama/DEV-028.md).

## DEV-029 — K-05-05 toplu görev düzeltme
Yeni kullanıcı koşulu için domain planı→VM scope/üyelik/stale kontrolü→mevcut revision/batch ile tek save uygulanır. Önizleme/Uygula açıktır; geçmiş/kişisel/sağlam görevler silinmez/değişmez. Sıra filtrelenir, yetersiz sıra kapanır ve ayrılan sorumlu güncel kişiye atanır. Hedefli kanıt ve yeni manuel kabul ayrıdır; rules/şema/rol ve altı online yol aynı, 15+15/final açık. [Güncel sözleşme ve sonuç](../dogrulama/DEV-029.md).


## DEV-031 — AK-08 kuruş dağıtımı, kısmi karar
Kullanıcı gösterilen katılımcı sırasına göre bölümden kalan kuruşun baştan birer kuruş dağıtılmasını onayladı. İlk form evin memberIDs sırasını gösterir; seçim bu sıranın alt dizisidir. Örneğin Ali→Saner→Mert, 100 TL = 33,34+33,33+33,33 TL. Özel payda toplam birebir tutmalı. Bu onay başka üyeye borç yazma/başkası adına ödeme/düzeltme/silme yetkisi kararı değildir. Finansın ilk dilimi yalnız önizleme; kalıcı kayıt ve borçla ayrılma/ödeme geçişleri sonraki dilimdir.


## DEV-032 — Masraflar sekmesi
Kullanıcı talebiyle Alışveriş yanına Masraflar eklendi; Hesabım korundu. HTML finans kartları tasarım referansı; demo bakiye/ödeme yetkisi üretim davranışı değildir. [Kapsam](../dogrulama/DEV-032.md).


## DEV-033 — Tam finans için açık kullanıcı onayı
Kullanıcı ilk iki politika önerisini onayladı: yalnız oluşturana düzenle/iptal, bekleyen işlem kilidi, onaylı ödemeyi önce karşılıklı geri alma, yönetici istisnası yok; borç/alacak/bekleyen durumda ayrılma/çıkarma/ev kapatma ret; Türkiye takvimi/ay sonu ve tutarsız yeni dönem. Üçüncü karar: kart bağlanmayacak, Spark korunacak, canlı fiş yükleme şimdilik ertelendi. Diğer Masraflar kapsamı tamamlanacak, ardından tek manuel kabul ve modül sonu geniş test. Bu onay Storage/Blaze veya ücretli hizmet açma izni değildir.

## DEV-034 — HTML tabanlı kalan planı benimseme
Kullanıcı, verilen HTML prototipinin uyumlu akışlarıyla kalan geliştirme planının güncellenmesini ve bundan sonra bu sırayla ilerlenmesini istedi; hocanın 15 anlamlı veri yapısı/15 farklı çalışan ekran ve PDD/test şartları öncelikli. [Tek güncel kalan plan](../teslim-belgeleri/12-pdd-denetimi.md) 7 mevcut+8 hedef yapı ve 11 mevcut+4 hedef ekranı ayrı gösterir. Planlanan nesneler uygulandı sayılmaz. D13/D14/D15 geçişi ve veri koruma kendi modül sözleşmesi/test kapısına bağlıdır. Kart/Blaze yok, fiş yükleme ertelenmiş halde kalır. Yeni ödeme/borç politikası veya canlı yetki değişikliği bu planla uygulanmadı.

## DEV-038 / AK-11 ilk dilim
Yeni modül kullanıcı tarafından açıkça istendi. Uygulama içi merkez, hesap kategorilerinin görünürlük filtresi, korunmuş olaylar, özel alıcı/tekil kaynak ve güncel link yetkisi [EV-36 v1.1](../prompts/Modules/Notifications/base.md#ev-36) ile uygulandı. İzin/yerel alarm cihazdadır; hesap tercihi uzaktan açmaz; push iddiası/ücretli servis yok. Toplu onarım aynı tür/alıcıyı ilk gerçek kaynağa bağlı tek bildirimde birleştirir. Eski kaybolma bulgusu bu kararla kapanmaz.

## DEV-040 — Karşılıklı yönetici devri
Kullanıcı bu modülü tamamlama yetkisi verdi. Kabul öncesi roller aynı; kabulde eski yönetici üye kalır/borçlar korunur. Aynı evde tek pending, hedef üyelik nesli ve yönetim dönemiyle stale/geri dönüş koruması. Yeni yönetim eski aktif davetleri canlandırmaz. Finans şeması/OS/ücretli servis değişmez. [Tek teknik sözleşme](yonetici-devri.md); [gerçek sonuç](../dogrulama/DEV-040.md). Sonraki modüle ancak manuel sonuçtan sonra geçilir.

## DEV-041 — Kalan finansın tek modül olarak tamamlanması
Kullanıcı şablon+ödeme+karşılıklı düzeltmeyi birlikte yetkilendirdi. D13/D14 canonical alt koleksiyon seçimi eski gider/ödeme/op kimliklerini aynen ve çakışmadan korur; gerçek home/party/status group sorgusu vardır. V2 aktif gider gömülü ödeme kopyası tutmaz; arşiv değişmez, para kaynağı değildir. Copying abort/resume mümkündür, active eski snapshot'a geri döndürülmez. Eski gider düğmesi aynı sonraki ayda idempotent, bağımsız şablon kartı açıkça ilerler. Para/kuruş/onay/ayrılma kararı aynı; ücretsiz ortam, fiş ve sonraki arşiv ertelemesi sürer. [Tek sözleşme](finans-v2.md), [kanıt](../dogrulama/DEV-041.md). Sonunda manuel sonuç ve ayrıca GitHub push onayı beklenir; otomatik commit/push yok.

DEV-043: Kullanıcı dar kapsamlı son-üye arşivini yetkilendirdi. Hak yalnız son kapatana, kaynaklar taşınmaz/silinmez; eski closed backfill/reopen/export yok. Arşivle üçlü atomik paket, yalnız read genişlemesi. İlk otomatik inceleme somut yayın onayı istedi ve o aşamada dağıtım yapılmadı. Kullanıcı ardından “evet etkinlestir” dedi; yalnız Firestore rules yayını başarıyla tamamlandı, gerçek ev/finans kayıtları değiştirilmedi. [Hazır sözleşme](ev-arsivi.md), [test/yayın durumu](../dogrulama/DEV-043.md).

DEV-044: Kullanıcı genel UI için HTML Evim/Bugün’den esinlenme ve sade kullanıcı deneyimi istedi. Ortak açık/koyu stil, mevcut Evim’in alt menü erişimi ve gerçek kapsam özetleri onaylı iş kapsamıdır; “birebir HTML” değildir. Para/üyelik/şema/ücretsiz ortam/OS izin kararları değişmedi. [UI özeti ve sonuç](../dogrulama/DEV-044.md).

DEV-045: Evim özet/üyeler; yönetim/ad ayarları ile owner davet ayrıntıları ayrı alt görünümler. Hesabım profil ve tercih/ev geçmişi ayrımı, çıkış en altta. Kullanıcı HTML referansını bu düzende özellikle istedi; iş kuralları/15-15 sayımı değişmedi. [Kanıt](../dogrulama/DEV-045.md).

DEV-046: Kullanıcı ödeme geçmişi açılır menülerinin görünümünü ve görev/masraf ayrıntılarının okunaklılığını istedi. Gerçek filtre değerleri aynı; seçenekler alt panelde, önemli tutar/durum ve eylemler belirgin kartlarda. İş kuralları/yetki/para değişmedi. [Sonuç](../dogrulama/DEV-046.md).


## DEV-047 — Gider fişi
Kullanıcı yeni talimatıyla yalnız fişi Firebase Storage Iowa/us-central1 üzerinde yetkilendirdi; önceki fiş ertelemesi/no-Blaze bu modül için güncellendi. Billing/kart kullanıcı adımı, diğer ücretli servisler açılmaz. İlk kapsam tek JPEG/PNG≤1MiB, creator ekler/kaldırır, üye/arşiv sahibi okur; toplam proje500 rezervasyon/500MiB ihtiyatlı bütçe. Silme iade etmez; Google sert fatura limiti değildir. Görev fotoğrafı/LLM/OCR yok. [Sözleşme](../prompts/Modules/Expenses/authz.md#ev-45).

DEV-047 canlı güncelleme: Kullanıcı faturalandırma ve Iowa bucket kurulumunu tamamladı. API REGIONAL sınıfı Standard eşdeğeri; kaynaklar taşınmadı. Gerekli sınırlı cross-service rolü/iki rules yayını ve anonim ret doğrulandı.16 yapı/15 ekran, fiş manuel kabulü bekler; bütçe uyarısı ayrıca yapılandırılmadı. [Kanıt](../dogrulama/DEV-047-canli-sonuclar.json).


## DEV-048 — Fiş görünürlüğü
Kullanıcı DEV-047 testlerinin hepsini geçti bildirdi ve fiş görünürlüğü için üç öneriyi yetkilendirdi: başlık altında fiş, yeni giderde opsiyonel ACK-sonrası galeri, liste fiş simgesi. Aynı1MiB/500 toplam yükleme bütçesi ve creator/üye/arşiv hakları korunur. Listeye otomatik fotoğraf/thumbnail indirilmez. [EV-46](../prompts/Modules/Expenses/base.md#ev-46).


## DEV-049 — Masraf belgesi ve inceleme
Kullanıcı fişi fatura/belgeye genişletmeyi ve dokunmatik büyük incelemeyi istedi. Dar kapsam tek JPEG/PNG/PDF≤1MiB, PDF20sayfa/şifresiz, mevcut500 toplam yükleme bütçesi; Word/Excel/çoklu ek/OCR/LLM yok. PDF iOS PDFKit ile yerel bytes; harici site/public URL/dışa aktarma eklenmedi. Görsellerde çift dokunma+pinch, PDFde native sayfa/pinch. [EV-47](../prompts/Modules/Expenses/base.md#ev-47).
