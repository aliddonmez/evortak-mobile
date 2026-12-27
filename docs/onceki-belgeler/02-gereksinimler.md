# EvOrtak — Gereksinimler ve kabul koşulları

Sürüm: 0.9 · 20 Aralık 2026 · Hedef ürün gereksinimleri ve mevcut Flutter kapsamının güncel kabul sözleşmesi.

Bu belge uygulamanın ne yapacağını ve kabul koşullarını tanımlar. Flutter kişisel görev/alışveriş, JSON kalıcılığı, saf görev kuralları, Core/Auth ve ev/davet/üyelik yönetimi uygulandı. Aşağıdaki K koşulları hedefin tamamına aittir; yerel alt kapsam bütün online/rol kabulü sayılmaz. Güncel durum KABUL-MATRISI ve PDD-ESLESTIRME içindedir; son uygulama sürümü DEV-017, güncel read-only test/denetim sonucu DEV-018’dir. Açık yeni kararlar çözülmeden ilgili modül kodlanmaz.

## Amaç, kaynak ve sınır

EvOrtak; ev arkadaşlarının görev, alışveriş, gider ve ödeme süreçlerini kişisel alanlarından ayrı yönetmesini sağlar. Gereksinim kimlikleri önceki ürün özetindeki UR-01…UR-12 ile aynıdır; K kimlikleri bunların kabul senaryolarıdır.

İş kuralları önceki ürün planından alınmıştır. Önceki prototip çalışmaları yalnız davranış referansıdır; Flutter test sonucu değildir. Dersin teknik şartları DR kimlikleriyle ayrıca kaydedilmiştir. Yeni ürün işlevi eklenmemiştir. Proje kapsamı [ürün özetinde](01-proje-ozeti.md) açıklanır.

Bu belgede veri alanlarının tam şeması, kesin ekran sayımı veya teknoloji seçimi yapılmaz. Mevcut Flutter alanları 04, ekranlar 05, mimari 03 ve erişim 06 belgelerinde tamamlanmıştır; henüz uygulanmamış online fiziksel şema yeni tasarım kapsamıdır. Banka transferi gerçekleştirmek kapsamda yoktur; ödeme bildirimi ve tarafların mutabakatı tutulur. App Store yayını uzun vadeli hedeftir; ders için en az bir mobil platformda çalışma gereklidir.

## Kullanıcılar ve erişim ilkesi

| Aktör | Mevcut kapsam |
|---|---|
| Misafir | Flutter’da kalıcı guest kişisel alanı vardır; hesaba otomatik aktarım yapılmaz (KD-01). Ortak verilere erişemez. |
| Hesap sahibi | Kendi hesabı ve kişisel alanı; doğrulama durumuna göre ev işlemleri. |
| Ev üyesi | Üyesi olduğu evin izin verilen ortak işlemleri. Başka üyenin kişisel alanına erişemez. |
| Ev yöneticisi | Üye yetkilerine ek olarak merkezi yetki matrisinde tanımlanacak yönetim işlemleri ve yönetici devri. |

Yönetici ve üye iki ayrı ev rolüdür. Misafir ve e-posta doğrulama durumu ayrı yönetim rolleri sayılmaz. Mevcut Flutter sınırları ve Swift kaynak kurallarının ayrıntılı CRUD matrisi 06-yetkilendirme.md içinde tamamlandı; yeni finans/ayrılma rollerinin bilinmeyen yetkileri genişletilmez.

## UR-01 — Hesap, oturum ve kişisel alan

Kayıt, giriş, çıkış, oturum yönetimi ve e-posta doğrulama bulunmalıdır. Kullanıcının kişisel görev ve alışveriş verileri kendisine ait olmalıdır.

- **K-01-01:** Geçerli bilgilerle kayıt olduğunda doğrulama akışı açılır. Doğrulanmamış hesap ev oluşturmayı denediğinde işlem reddedilir; ev kaydı oluşmaz.
- **K-01-02:** Bir hesap doğrulandığında başka hesabın doğrulama durumu değişmez. Doğrulanmış hesap ev oluşturma akışına erişebilir.
- **K-01-03:** Başarılı girişten sonra korumalı alana erişilir; çıkıştan sonra korumalı ekranın doğrudan açılması veri erişimi sağlamaz.
- **K-01-04:** Hesap değiştirilince önceki hesaba ait kişisel veriler yeni hesabın listesinde veya açık ayrıntı ekranında görünmez.

Karar: AK-01/02 için KD-01/02 uygulanır: guest ayrı, otomatik aktarım yok; e-posta/parola, 6 grapheme kayıt/tekrar ve genel sıfırlama yanıtı var; Apple giriş bu dilimde yok. Ev kapısının backend kabulü ayrı bekler.

### K-01-05 — Hesap profil adı (22 Aralık kullanıcı isteği)
Giriş yapmış kullanıcı Hesabım'da kendi ad-soyadını ekleyip güncelleyebilir; değer hesabına bağlı kalıcı saklanır ve hesap değiştirince doğru kişiye ait isim gösterilir. Boş/geçersiz isim reddedilir, iptal kaydetmez. Evdeki görünen ad ve eski görev aktör adları kendiliğinden değişmez. Kullanıcı beyanı olan profil adı üyelik/rol veya doğrulanmış kimlik değildir. Özgün 51 kabul koşuluna bu yeni kullanıcı koşulu eklendi; güncel toplam 12 UR / 52 K / 8 DR.

## UR-02 — Ev oluşturma ve davet

Ev kurma ve davetle katılma bulunmalıdır. Davet süreli, iptal edilebilir ve tek kullanımlı olmalıdır. Bağlantıyı açmak kabul etmek değildir.

- **K-02-01:** Yetkili hesap ev oluşturduğunda ev ve kurucunun yönetici üyeliği birlikte oluşur; yarım oluşmuş ev/üyelik durumu bırakılmaz.
- **K-02-02:** Geçerli daveti yalnız görüntülemek daveti tüketmez. Kabul gerçekleşince üye ev listesine eklenir ve katılan hesap ortak alana erişebilir.
- **K-02-03:** Süresi dolmuş, iptal edilmiş veya kullanılmış davet kabul edilemez; üyelik oluşmaz.
- **K-02-04:** Aynı tek kullanımlık davet eşzamanlı kabul edildiğinde en fazla bir kabul başarılı olur; yinelenen üyelik oluşmaz.

Karar: tek aktif ev, owner daveti/iptali, en fazla 7 gün ve tek kullanım uygulandı (EV-15/16). Toplam üye kapasitesi için yeni ürün kotası tanımlanmadı; dönüşümün 50 sınırı ev kapasitesi değildir.

## UR-03 — Rol, sahiplik ve ev sınırı

Erişim kontrolleri hem arayüzde hem backend'de uygulanmalıdır. Ortak kayıtlar ev üyeliğiyle, kişisel kayıtlar sahip kullanıcıyla sınırlandırılmalıdır.

- **K-03-01:** Başka eve ait bilinen bir kayıt kimliğiyle doğrudan backend okuma/yazma denemesi yetkisiz kullanıcı için reddedilir.
- **K-03-02:** Aynı evin üyesi veya yöneticisi olmak başka kişinin kişisel görevini/alışverişini okumaya veya değiştirmeye izin vermez.
- **K-03-03:** Kullanıcı arayüzden atlayıp kendisine yönetici rolü vermeyi denediğinde backend işlemi reddeder.
- **K-03-04:** Sonraki yetki matrisinde üye için yasaklanan bir yönetim işlemi doğrudan istekle de gerçekleştirilemez. Rol değişince menü ve backend erişimi yeni role uyar.

Karar: ev/ad/davet/owner çıkarma-kapatma ve sıradan üye ayrılması rules ile tanımlı (EV-15/16). Görev/ürün bulut ve finans yetkileri ayrı bekler; K-03-04 bu alt dilimlerle sınırlı kanıtlıdır.

## UR-04 — Kişisel/ortak görev, atama ve üstlenme

Görev oluşturma, listeleme, ayrıntı, güncelleme ve iş kuralına uygun silme bulunmalıdır. Ortak görevde planlanan sorumlu, görevi üstlenen ve gerçekten tamamlayan bilgileri karıştırılmamalıdır.

- **K-04-01:** Geçerli görev kaydedildiğinde doğru kişisel veya ortak listede görünür; yalnız boşluk içeren başlık reddedilir ve düzeltildikten sonra form tekrar gönderilebilir.
- **K-04-02:** Bir üyenin sorumlu olduğu görevi başka üye tamamladığında planlanan sorumlu korunur ve gerçek yapan doğru hesap olarak kaydedilir.
- **K-04-03:** Görevi üstlenme tek başına görevi tamamlamaz veya dönüşümlü sırayı ilerletmez.
- **K-04-04:** Silinmiş veya erişimi kalkmış görevin ayrıntısına gidildiğinde uygulama çökmez; uygun boş/erişim durumu veya listeye dönüş sunulur.

Açık: görev CRUD yetkileri AK-04; tamamlama sonrası silme ve geri alma sınırları AK-05.

## UR-05 — Dönüşümlü görevler

Günlük/haftalık dönüşüm, seçilmiş üye sırası, erteleme, tamamlama ve geri alma desteklenmelidir. Planlanan sorumlunun sırası gerçek yapana göre yeniden yazılmamalıdır.

- **K-05-01:** Sıra Üye A → Üye B iken A'nın görevini B tamamladığında gerçek yapan B olur; sonraki görev B sırasındadır. Son üyeden sonra sıra başa döner.
- **K-05-02:** Yalnız görev tarihi ertelendiğinde planlanan sorumlu ve sıra değişmez.
- **K-05-03:** Sonraki tekrar tamamlanmamışken tamamlama geri alınabilir; sonraki açık kayıt kaldırılır ve önceki sorumlunun sırası geri gelir. Açık tekrarda sonradan düzenlenen başlık/tarih/tekrar tercihleri yeniden açılan görevde korunur. Düzenlenmemiş otomatik ileri tarih, önceki planlanan tarihe döner. Sonraki tekrar da tamamlanmışsa geri alma engellenir ve uyarı eylemin yapıldığı ekranda hemen gösterilir.
- **K-05-04:** Aynı gerçekleşme iki cihazdan tamamlanırsa backend'in ilk kabul ettiği tamamlama korunur; tek sonraki tekrar oluşur ve sıra bir kez ilerler.

Karar: KD-07/08 geri alma/silme, KD-09/10 günlük/haftalık ve sıra davranışını belirler. Açık kalan kısım çok cihaz zaman dilimi/üyelik değişimi ve yeni aylık fatura politikasıdır.

### K-05-05 — Ayrılan üyeye bağlı açık görevlerin toplu düzenlenmesi (kullanıcı isteği)
Güncel ev üyesi ayrılan üyelerin açık ortak görevlerini tek noktadan önizler; seçilmiş güncel sorumlu ve düzenlenen sıralar açıkça gösterilir. Uygula tek atomik pakettir; iptal, stale önizleme veya ret kısmi değişiklik yapmaz. Tamamlanmış/kişisel/sağlam görevler ve kayıtlar silinmez. Bu yeni kullanıcı koşuluyla güncel toplam 12 UR/53 K/8 DR (özgün 51 + iki kullanıcı koşulu).

- **K-05-06:** Ayrı görev ayrıntısında gerçek sorumlu/üstlenen/yapan, tekrar/sıra ve kayıtlı gerçekleşmeler gösterilir. Yeni ortak complete ile history atomik oluşur; undo aynı olayı işaretler, re-complete yeni olaydır. Görev silinse/değişse kaydedilmiş olay kalır. Legacy kayıtta tutulmamış history uydurulmaz; hesap/ev yetkisi korunur. DEV-036 kullanıcı modül talebinden türetilmiştir.

## UR-06 — Alışveriş

Kişisel/ortak listelerde ürün ve miktar ekleme/güncelleme/silme, alındı işareti, geri alma ve tekrar ihtiyaç listesine ekleme desteklenmelidir. Alışverişi üstlenen kişinin kimliği evde tutarlı görünmelidir.

- **K-06-01:** Ürün ve miktar kaydedildiğinde doğru listede görünür; başka kişi kendi kişisel alanında bu ürünü göremez.
- **K-06-02:** Alındı işaretini geri almak ürünü yeniden alınacak duruma getirir. “Yine lazım” işlemi önceki miktarı korur.
- **K-06-03:** Alışverişi A üstlendiğinde B listeyi açsa da üstlenen kişi A görünür.
- **K-06-04:** Yetkili güncelleme/silme backend'e kalıcı olarak yansır; uygulama yeniden açılınca eski kayıt geri gelmez.

Karar: kişisel ürün adı/miktarı trim ve 1–500/1–200 UTF-16 sınırlarıyla metindir. Swift ortak CRUD/revizyon kaynağı KD-05/11’de; alışveriş üstlenen özelliği Flutter ve Swift’te tamamlanmış değildir.

## UR-07 — Gider, fatura ve paylaştırma

Tutar, ödeyen, katılımcılar, eşit/özel paylar, vade ve aylık tekrar yönetilmelidir. Faturanın kuruma ödenmesi ile ev üyelerinin birbirine borcu ayrı tutulmalıdır.

- **K-07-01:** 100,00 TL üç kişiye eşit bölündüğünde paylar 33,34 + 33,33 + 33,33 TL olur; toplam tam 100,00 TL'dir. Fazla kuruşun kime verileceği AK-08 ile kesinleşir.
- **K-07-02:** 900 TL için 500 + 200 + 200 TL özel pay kabul edilir; toplamı 900 TL etmeyen dağılım reddedilir ve kısmi borç kaydı oluşmaz.
- **K-07-03:** Ödenmemiş fatura üye borcu oluşturmaz. Kuruma ödeme kaydedildiğinde ilgili üye payları oluşur; bu işlem üyelerin borcunu otomatik kapatmaz.
- **K-07-04:** Aylık tekrar yeni dönemi hazırladığında eski tutardan otomatik borç üretmez; yeni tutar girilmesi gerekir.
- **K-07-05:** Eve sonradan katılan üyeye geçmiş giderin payı otomatik yüklenmez.
- **K-07-06:** Bekleyen ödeme bildirimi bulunan gider düzenlenemez. Başka üyenin masrafını düzenleme backend'de de sahiplik kuralına uyar.

Açık: dağıtım sırası, gider düzeltme/silme ve onaylı ödeme bağımlılıkları AK-08; aylık üretim AK-06. Teknik para gösterimi veri tasarımında seçilecek.

## UR-08 — Borç ve ödeme bildirimi

Borçlu kısmi ödeme bildirebilir; alacaklı onaylar veya reddeder. Gönderen bekleyen bildirimi geri çekebilir. Onaylı kayıt düzeltmesi karşı tarafın kabulünü gerektirir.

- **K-08-01:** 200 TL açık borç için 201 TL bildirim reddedilir; 100 TL bildirim beklerken bakiye 200 TL kalır.
- **K-08-02:** Alacaklı bekleyen 100 TL'yi onayladığında bakiye 100 TL olur. Aynı onay yeniden işlendiğinde bakiye bir kez daha azalmaz.
- **K-08-03:** Bekleyen bildirimi alacaklı reddederse veya gönderen geri çekerse bakiye değişmez.
- **K-08-04:** Bekleyen tutar ikinci kez bildirilemez; bekleyen bildirimlerin toplamı ve kalan borç birlikte dikkate alınır.
- **K-08-05:** Onaylı 100 TL ödemenin geri alınmasına yönelik düzeltmeyi karşı taraf kabul ederse örnek bakiye 200 TL'ye döner. Düzeltmeyi isteyen kendi talebini onaylayamaz; reddedilirse mevcut bakiye korunur.
- **K-08-06:** Borç/ödeme ile ilgisi olmayan hesap doğrudan onay/ret/düzeltme isteği gönderdiğinde backend reddeder.

Açık: tutar değiştirme dahil tüm düzeltme geçişleri ve eşzamanlı onay/geri çekme davranışı AK-09.

## UR-09 — Masraf belgesi ve kota

DEV-049 kullanıcı kararı: masrafa tek belge/fatura/belge (JPEG/PNG/PDF); görev fotoğrafı ve OCR/LLM kapsam dışı. Ek ve ana gider ayrı yaşam döngüsündedir.

- **K-09-01:** Yalnız gerçek yükleme doğrulanınca ek görünür; hata/çakışma başarı değildir.
- **K-09-02:** Belgeyi yalnız gider creator'ı ekler/kaldırır; aktif üyeler ve gerçek arşiv sahibi okuyabilir. Yetki doğrudan backend'dedir.
- **K-09-03:** Vazgeç hiçbir şey silmez; onaylanan kaldırma yalnız eki kaldırır, gider/para/geçmiş korunur.
- **K-09-04:** Toplam proje yükleme bütçesi dolunca yeni belge engellenir; görev tamamlama etkilenmez. Silme harcanan yükleme bütçesini iade etmez.

AK-10 teknik ayrıntıları [EV-47](../prompts/47-masraf-belgesi.md) ile tanımlandı: JPEG/PNG/PDF≤1MiB; PDF1…20 sayfa/şifresiz yerel parser, tek ek, toplam500 rezervasyon/500MiB; Iowa Standard, ücret sıfır garantisi yok. **Canlı kurulum tamam; manuel kabul bekliyor**; [gerçek sonuç](../dogrulama/DEV-049.md). Eski erteleme satırları tarihsel karardır.

## UR-10 — Bildirimler ve tercihler

Bildirimler ilgili kişilere yönlendirilmeli, tercihler kullanıcı bazında saklanmalıdır.

- **K-10-01:** A'nın bildirim tercihini değiştirmek B'nin tercihini değiştirmez; A'nın tercihi oturum yeniden açılınca korunur.
- **K-10-02:** Başka üye görevi üstlendiğinde önceki sorumluya ilgili bildirim ulaşır; ilgisiz üyeye gitmez.
- **K-10-03:** Vadesi gelen fatura hatırlatması ilgisiz üyede görünmez; fatura ödenince artık geçerli olmayan hatırlatma kalkar.

- **K-10-04:** Alıcı kendi bildirimini okundu/gizli yapar, geri gösterir; ilgili kaydı açmak ayrıca güncel ev/hesap yetkisi ister ve ödeme onayı vermez.
- **K-10-05:** Bildirim doğrulanmış gerçek kaynak geçişine ve deterministik olay kimliğine bağlıdır; aynı olay tekrar üretilmez, sahte aktör/alıcı/metin reddedilir.

DEV-038: K-10-04/05, kullanıcının ve koddan önce EV-36'nın zaten tanımladığı koşulların ana gereksinim kimliklerine bağlanmasıdır; sonradan eklenen ürün kararı değildir. AK-11 ilk dilimi uygulama içi olarak kesinleşti: hesaba bağlı görünürlük tercihleri, özel olay kayıtları ve ayrı yerel görev/fatura alarmları. Push yok; OS izni/cihaz anahtarı buluttan açılmaz. [Tam sözleşme](../modules/bildirim-merkezi.md).

## UR-11 — Ayrılma, yönetici devri ve arşiv

Açık borçla evden ayrılma engellenmeli; yönetici başka üye varken devretmeden ayrılamamalıdır. Son üye evi arşivleyebilmelidir.

- **K-11-01:** Açık borcu bulunan üyenin ayrılma isteği reddedilir; üyeliği ve erişimi korunur.
- **K-11-02:** Yönetici devri teklif edildiğinde yeni kişi kabul edene kadar roller değişmez. Kabul sonrası yetkiler birlikte değişir; eski yönetici kendiliğinden evden ayrılmış sayılmaz.
- **K-11-03:** Ayrılmasına engel bulunmayan üye ayrıldığında aktif üye listesinden çıkar ve eski evin ortak verilerine yeni okuma/yazma yapamaz.
- **K-11-04:** Son üye arşivlemeyi onaylamaktan vazgeçerse ev açık kalır. Uygun koşullarda onaylarsa ortak görev/gider geçmişine salt okunur erişim sunulur; düzenleme backend'de reddedilir.

Açık: alacak, bekleyen ödeme/düzeltme durumunda ayrılma; son üyenin kapanış koşulları; arşiv erişiminin kimde kalacağı AK-12. Aktif evden ayrılma ile son üyenin arşiv erişimi aynı işlem sayılmaz.

## UR-12 — Offline ve eşitleme

Desteklenen offline görev/alışveriş işlemleri bekleyen olarak gösterilmeli; backend kabulü olmadan eşitlendi sayılmamalıdır. Offline ödeme ve davet işlemleri engellenmelidir.

- **K-12-01:** Bağlantı yokken desteklenen görev/alışveriş işlemi kuyruğa alınır ve bekliyor görünür; uygulama yeniden açıldığında kuyruk korunur.
- **K-12-02:** Bağlantı geldiğinde işlem doğru kayda gönderilir. Başarılı eşitleme sonrası diğer yetkili hesapta görünür ve aynı kuyruk kaydı tekrar işlenerek çoğalmaz.
- **K-12-03:** Aynı görev başka cihazda önce tamamlanmışsa ilk kabul edilen kayıt korunur; kaybeden işlem ve reddedilen fotoğraf başarı olarak sunulmaz.
- **K-12-04:** Offline ödeme veya davet kabulü yapılmaz; kullanıcıya bağlantı gerektiği açıklanır.

Açık: tüm işlem bazında offline destek, alışveriş çakışması ve hesap değişiminde kuyruk ayrımı AK-07. Fotoğraf kuyruğu sınırları AK-10 ile birlikte tanımlanacak.

## Dersin teknik ve süreç gereksinimleri

| Kimlik | Gereksinim | Kabul kanıtı — henüz bekliyor |
|---|---|---|
| DR-01 | Flutter/Dart ve en az bir mobil platform | Seçilen cihaz/emülatörde kurulum, oturum ve ana kullanıcı akışlarının gerçek çalışması. |
| DR-02 | En az 15 anlamlı tablo/koleksiyon | Alanlar, ilişkiler, bağımsız iş gerekçesi, veri bütünlüğü ve CRUD yetkilerinin veri tasarımında gösterilmesi; gerçek backend karşılığının doğrulanması. |
| DR-03 | En az 15 farklı çalışan ekran | Kesin ekran envanteri, navigasyon ve ilgili işlevlerin çalışması. Bileşen veya durum varyantlarını sayarak sayı şişirilmez; HTML ekranları sayılmaz. |
| DR-04 | Gerçek online backend ve CRUD | Yetkili oluştur/oku/güncelle/sil işlemlerinin kalıcı olması; yeniden açma ve ikinci hesap kontrolleri. Finansal kayıt silme gibi iş kuralları silmeyi sınırlandırabilir. |
| DR-05 | Auth, oturum ve çoklu rol | Giriş/çıkış, oturum devamı/sona ermesi; rol, ev ve sahiplik bazlı izinli/yasak işlemlerin backend testleri. |
| DR-06 | Loading/error/empty ve responsive davranış | Her ilgili ekranda bekleme, başarısız istek/tekrar deneme, boş liste veya bulunamayan kayıt; seçilecek farklı ekran genişliklerinde ve klavye açıkken kullanılabilirlik. |
| DR-07 | Koddan önce PDD belgeleri | Gereksinim, mimari, veri, UI, yetki ve modül belgeleri; ilgili geliştirmeden önce hazırlanmış prompt ve sürüm referansları. |
| DR-08 | Gereksinim–prompt–kod–test izlenebilirliği | Her geliştirilen gereksinimin gerçek prompt kaydı, kod/commit bağlantısı, incelemesi ve test sonucu. Belge kontrolü uygulama testi yerine geçmez. |

## Açık kararlar ve çözüm sırası

Önce kaynak kararlarda aranır; bulunmayan ürün kararı kullanıcıyla netleştirilir. Rutin teknik seçimler gerekçesiyle mimari belgesinde yapılabilir. Bu tablo ilk açık konuları korur. AK-01/02/13 ile AK-03/04/05/06/07/11’in kaynakta çözülen alt konuları [karar kaydında](../modules/KARAR-KAYDI.md) kesinleştirilmiştir. Bunlar yeniden belirsiz sayılmaz; yalnız gerçekten açık alt konular yeni tasarım kapısıdır.

| Kimlik | Açık konu | Çözülmesi gereken aşama |
|---|---|---|
| AK-01 | Çözüldü: guest kalıcı/ayrı, otomatik aktarım yok (KD-01) | Mevcut Flutter'da uygulandı |
| AK-02 | Çözüldü: e-posta/parola, kayıt 6 grapheme/eşleşme; Apple giriş dışarıda (KD-02) | Mevcut Flutter'da uygulandı; dokuz hesap testi kullanıcı kabulü geçti |
| AK-03 | Kaynakta tek aktif ev/yönetici daveti/en fazla 7 gün kesin; toplam ev kapasitesi açık | Flutter ev/backend tasarımı |
| AK-04 | DEV-033 finans oluşturucu/taraf yetkileri ve guard kesin; 06 matrisi | 06 matrisi + yeni modül öncesi |
| AK-05 | Mevcut geri alma/silme kesin (KD-07/08); yeni ortak yaşam döngüsü ayrıca doğrulanır | Görev/ortak backend aktarımı |
| AK-06 | DEV-033 aylık Türkiye takvimi/ay sonu/boş dönem kesin; görev günlük/haftalık ve 2–50 sıra korunur | Yeni ortak/fatura tasarımı |
| AK-07 | Swift koleksiyon revizyonu ve davet online sınırı kesin; yeni kuyruk/ek politikaları açık | Ortak veri aktarımı |
| AK-08 | DEV-031 kuruş sırası + DEV-033 oluşturucu edit/iptal, bekleyen kilidi, önce karşılıklı geri alma kesin | Finans tasarımı |
| AK-09 | DEV-033 karşılıklı geri alma/yeni bildirim, sabit işlem kimliği/revision ve atomik rezerv kesin | Finans tasarımı |
| AK-10 | DEV-047 kullanıcı yeni kararı: Iowa fiş; JPEG/PNG≤1MiB, creator yazar, üyeler/arşiv sahibi okur; toplam500 rezervasyon/500MiB. Teknik sözleşme EV-45; Iowa/rules canlıda; DEV-049 PDF+tam ekran için manuel kabul bekler | Manuel kabul |
| AK-11 | DEV-038 uygulama içi merkez ve hesap görünürlük tercihleri; cihaz alarmı/OS ayrı, push yok | [Bildirim sözleşmesi](../modules/bildirim-merkezi.md) |
| AK-12 | DEV-033 kendi açık borç/alacak/reversal ile ayrılma/çıkarma ve açık finansla kapatma ret; devir/arşiv erişimi ayrıca açık | Üyelik/finans tasarımı |
| AK-13 | Ayrı Core/Auth ve ev/davet Firestore/owner-member kuralları hazır; Android ve ortak liste backend’i bekliyor | Backend dilimi |
| AK-14 | Kesin final tarihi/Excel bildirim durumu kullanıcı bilgisiyle doğrulanacak | 10 Aralık kaydı final tarihi sayılmaz |

## Güncel kapsamın izlenmesi

12 UR, 51 K ve 8 DR korunur. Flutter'a aktarılmış bütün mevcut dosyalar için gereksinim, alan, akış, P/AC ve gerçek kanıt bağlantısı tamamlandı. [Kabul matrisi](KABUL-MATRISI.md) bütün K'leri, [tekil eşleştirme](PDD-ESLESTIRME.md) mevcut testleri, [şart incelemesi](SARTLARA-UYGUNLUK.md) ilk duyurunun her koşulunu gösterir. Mevcut kapsamın belge tamamlanması yeni ortak CRUD/15+15 şartını uygulamada tamamlamaz.

## Belge değişiklik kaydı

- 16 Aralık 2026, v0.1: İlk 12 ürün gereksinimi ve 51 kabul senaryosu yazıldı.
- 16 Aralık 2026, v0.2: Teslim klasörü düzenlendi; dosya adı `02-gereksinimler.md` oldu, kaynak açıklaması ve bağlantılar güncellendi. İş kuralları ve kabul senaryoları değişmedi.

- 16 Aralık 2026, v0.3: Günlük konuşma/görev başlatma kayıtlarına bağlantılar kaldırıldı; teknik prompt kayıt politikası ve izlenebilirlik güncellendi. Gereksinimler ve 51 kabul senaryosu değişmedi.

- 17 Aralık 2026, v0.4: İlk Flutter kişisel dilimi ve doğrulama durumu eklendi; kabul senaryolarının metni değişmedi. Aktarım dönemindeki geriye dönük belge hazırlığı, kullanıcı tarafından bildirilen öğretmen izni kapsamında PDD çalışma kurallarında açıklanır.

- 17 Aralık 2026, v0.5: Manuel T6/T7 bulgularıyla K-05-03 açıklandı: eylem yerinde uyarı ve sonraki açık tekrardaki kullanıcı düzenlemelerinin korunması. Kimlikler korunarak kabul davranışı bilinçli güncellendi; DEV-003.

## DEV-009 aktarım netleştirmesi

18 Aralık 2026. AK-01 misafir aktarımı otomatik değildir: mevcut guest kayıtları girişte hesaba/ortak eve taşınmaz. AK-02 bu dilimde Swift gibi e-posta/parola, en az altı kullanıcıca görülen karakter, tekrar eşleşmesi, doğrulama ve adres varlığını açıklamayan sıfırlama yanıtı olarak uygulanır. Apple giriş bu dilimde eklenmedi. Şifre üzerinde trim veya case dönüşümü yoktur.

Hesaplı kişisel listeler UID'ye göre ayrı yerel kaynak kullanır; online CRUD ve hesap bulut eşitlemesi henüz yoktur. K-01-04 cihaz kaynak izolasyonu test edildi; bütün backend kabulü sayılmaz. K-01-01/02 ev oluşturma ve backend verified claim kapısı EV-15/16 ile sağlandı; canlı yeni ev/üyelik manuel kabulü ayrı izlenir.

## DEV-012 geriye dönük gereksinim uzlaştırması — v0.7

18 Aralık 2026. 12 UR ve 51 K kimliği/değerlendirme koşulu korunarak mevcut davranışın dokümantasyonu tamamlandı. Swift kaynaklarında bulunan tek aktif ev, yönetici daveti, en fazla 7 gün, atomik kabul, ortak CRUD, 1–40 görünen ad, revizyon/offline ve dönüşüm ayrıntıları [KD kayıtlarına](../modules/KARAR-KAYDI.md), veri/yetki/modül belgelerine işlendi. Önceki “açık” notları bu karar kaydıyla birlikte okunur.

Her K için uygulama/kanıt durumu [KABUL-MATRISI.md](KABUL-MATRISI.md) içindedir. Matrisin tamamlanması tüm senaryoların Flutter’da geçtiği anlamına gelmez. Mevcut kapsamın belge işi [tamamlandı](GERIYE-DONUK-TAMAMLAMA.md); yeni finans/ek/arşiv kararları ve yapılmamış Flutter özellikleri ayrı kalır.

- 18 Aralık 2026, v0.8 / DEV-013: Flutter başlangıçtan geliştirme belgeleri uzlaştırıldı; güncel Auth/kapsam ve açık karar durumu düzeltildi. 12 UR, 51 K ve 8 DR koşulu değiştirilmedi.

20 Aralık / DEV-014: K-01-01/02 ev doğrulama kapısı Flutter ve ev/davet rules içinde uygulandı; 52 demo yetki kontrolü var. Hesap dokuz adım kullanıcı kabulü geçti. UR-02/03 için [ev/davet sözleşmesi](../modules/ev-davet.md) ve EV-15 hazır; DEV-015 ile Frankfurt ücretsiz kurulum/yayın tamam; canlı iki hesap kabulü bekliyor. Kişisel bulut CRUD hâlâ eklenmedi. Önceki 18 Aralık paragrafı kendi aşamasının kaydıdır.


20 Aralık v0.9 / DEV-018: UR-11 ayrılma/devir/arşivdir; UR-12 offline/eşitlemedir. EV-16/17 bu doğru kimliklere bağlandı. Sıradan üye ayrılması K-11-03 alt kapsamıdır. Finans henüz olmadığından borç/alacak engeli K-11-01, devir K-11-02 ve geçmiş salt-okunur arşiv K-11-04 uygulanmış sayılmaz; finans kodlanmadan bu kapılar zorunlu eklenir. 12 UR/51 K/8 DR metin ve kimliği değiştirilmedi.

DEV-031 açıklaması: K-07-01 kuruş sırası kullanıcı onayıyla gösterilen seçili katılımcı sırasıdır. K-07-01/02 hesaplama önizlemesi uygulandı; kalıcı kayıt/borç ve kalan UR-07/08 akışları tamamlanmış değildir. [Modül](../modules/masraf-paylastirma.md).

## DEV-033 — K-07/08 ve finans ayrılma koşullarının güncel durumu
Yukarıdaki önceki açık finans politikaları kullanıcı onayıyla [Masraflar sözleşmesinde](../modules/masraflar.md) kesinleşti ve uygulandı. UR-07/08 ile fatura yerel alarmı, online atomik finans ve K-11-03 finans kapısı testli; gerçek cihaz manuel kabulü bekler. UR-09 ertelendi. Görev/ürün geçmişi ve ayrılma/devir/arşiv gibi bunun dışında kalan açık kararlar aynı kalır. [Gerçek kanıt](../dogrulama/DEV-033.md).

## DEV-034 — DR-02/03 ve kalan UR kapsamının uygulama sırası
[KALAN-PLAN](KALAN-PLAN.md) DR-02 için 7+8 gerçek yapı hedefini, DR-03 için 11+4 ekran hedefini ve ilgili UR-05/07/08/10/11/12 bağımlılıklarını belirler. D08 geçmiş, D09/10 tercih/uygulama içi bildirim, D11 devir, D12 read-only arşiv ve D13/14/15 finans yaşam döngüsü planlanmıştır; uygulandı veya test geçti değildir. İlk bildirim kanalı uygulama içi; yerel OS alarmı ayrı kalır, push teslim garantisi yoktur. AK-12'nin son üye arşivinde yalnız kapatan son üyeye read-only hak hedeflenir; ayrılan üyenin canlı ev erişimi açılmaz. Ayrıntılı teknik ve açık ürün kararları ilgili modülün kodundan önce tamamlanır. UR/K sayıları değiştirilmedi; UR-09 fiş ertelemesi finalde açık kalır.

## DEV-040 — K-11-02 karşılıklı devir uygulaması
UR-11/K-11-02, EV-38 v1.1 ile backend/ayrı E14/gerçek hedefli test/yayın ve sürüm kanıtına bağlandı; kullanıcı manuel kabulü bekleniyor. [Tek sözleşme](../modules/yonetici-devri.md) · [sonuç](../dogrulama/DEV-040.md). AK-12'nin devir kısmı: kabul rolü değiştirir, üyeliği/finansı değiştirmez; borç tek başına devir engeli değil. Ayrılma/çıkarma/kapatma borç kapıları korunur. Arşiv erişimi kısmı halen gelecek modüldür. 12 UR/56 K/8 DR; gerçek 11/14, final değil.

## DEV-041 — Mevcut finans koşullarının V2 tamamlanması
UR-07/08, ilgili UR-10 alarm ve UR-11 borçla ayrılma koşulları değişmedi. Eşit/özel kuruş paylaşımı, ödeme rezervi/karşılıklı onay ve düzeltme aynı; bağımsız D13/D14/D15 gerçek kaynak oldu. [EV-39 v1.2](../prompts/39-finans-v2.md) ve [gerçek kanıt](../dogrulama/DEV-041.md). 12 UR/56 K/8 DR; 14/14 ve kullanıcı kabulü bekler. UR-09 fiş ve UR-11 D12 arşiv/final şartlar açık. Eski masraf 1–12 planlama kabulü korunur, iki cihaz/gerçek OS kabulü otomatik testle kapanmaz.

DEV-043: UR-11/K-11-04, AK-12 son kapatana read-only arşiv kısmı [EV-41](../prompts/41-ev-arsivi.md) ile uygulanıp yerel/demo testli. Üyelik ve finans kararları aynı; arşiv mevcut kaynakları değiştirmez. 12 UR/56 K/8 DR; teknik envanter15/15 ve açık onaylı canlı yayın tamam; manuel/final kabul ayrı bekler. [Kanıt](../dogrulama/DEV-043.md).
