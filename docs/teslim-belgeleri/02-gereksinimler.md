# EvOrtak — Fonksiyonel gereksinimler

**Güncel eşleştirme eki.** UR kullanıcı ihtiyacını, K beklenen ürün davranışını, DR ders şartını gösterir. [08 tablosu](08-izlenebilirlik.md) her K satırını ilgili EV adımlarına bağlar. Her adımdaki P-EV kodu talimatı, AC kodu ölçülebilir koşulu belirtir.

## UR-01 — Hesap, oturum ve kişisel alan

- **K-01-01:** Geçerli bilgilerle kayıt olduğunda doğrulama akışı açılır. Doğrulanmamış hesap ev oluşturmayı denediğinde işlem reddedilir; ev kaydı oluşmaz.
- **K-01-02:** Bir hesap doğrulandığında başka hesabın doğrulama durumu değişmez. Doğrulanmış hesap ev oluşturma akışına erişebilir.
- **K-01-03:** Başarılı girişten sonra korumalı alana erişilir; çıkıştan sonra korumalı ekranın doğrudan açılması veri erişimi sağlamaz.
- **K-01-04:** Hesap değiştirilince önceki hesaba ait kişisel veriler yeni hesabın listesinde veya açık ayrıntı ekranında görünmez.
- **K-01-05:** Hesap sahibi adını Hesabım ekranından kalıcı günceller. Ad trim1…80 grapheme, boş/kontrol karakteri içermez. İptal yazmaz; hesap değişiminde doğru ad görünür. Evdeki görünen ad ve geçmiş aktör adları ayrı kalır.

## UR-02 — Ev oluşturma ve davet

- **K-02-01:** Yetkili hesap ev oluşturduğunda ev ve kurucunun yönetici üyeliği birlikte oluşur; yarım oluşmuş ev/üyelik durumu bırakılmaz.
- **K-02-02:** Geçerli daveti yalnız görüntülemek daveti tüketmez. Kabul gerçekleşince üye ev listesine eklenir ve katılan hesap ortak alana erişebilir.
- **K-02-03:** Süresi dolmuş, iptal edilmiş veya kullanılmış davet kabul edilemez; üyelik oluşmaz.
- **K-02-04:** Aynı tek kullanımlık davet eşzamanlı kabul edildiğinde en fazla bir kabul başarılı olur; yinelenen üyelik oluşmaz.

## UR-03 — Rol, sahiplik ve ev sınırı

- **K-03-01:** Başka eve ait bilinen bir kayıt kimliğiyle doğrudan backend okuma/yazma denemesi yetkisiz kullanıcı için reddedilir.
- **K-03-02:** Aynı evin üyesi veya yöneticisi olmak başka kişinin kişisel görevini/alışverişini okumaya veya değiştirmeye izin vermez.
- **K-03-03:** Kullanıcı arayüzden atlayıp kendisine yönetici rolü vermeyi denediğinde backend işlemi reddeder.
- **K-03-04:** Sonraki yetki matrisinde üye için yasaklanan bir yönetim işlemi doğrudan istekle de gerçekleştirilemez. Rol değişince menü ve backend erişimi yeni role uyar.

## UR-04 — Kişisel/ortak görev, atama ve üstlenme

- **K-04-01:** Geçerli görev kaydedildiğinde doğru kişisel veya ortak listede görünür; yalnız boşluk içeren başlık reddedilir ve düzeltildikten sonra form tekrar gönderilebilir.
- **K-04-02:** Bir üyenin sorumlu olduğu görevi başka üye tamamladığında planlanan sorumlu korunur ve gerçek yapan doğru hesap olarak kaydedilir.
- **K-04-03:** Görevi üstlenme tek başına görevi tamamlamaz veya dönüşümlü sırayı ilerletmez.
- **K-04-04:** Silinmiş veya erişimi kalkmış görevin ayrıntısına gidildiğinde uygulama çökmez; uygun boş/erişim durumu veya listeye dönüş sunulur.

## UR-05 — Tekrar, dönüşümlü görev ve gerçekleşme

- **K-05-01:** Sıra Üye A → Üye B iken A'nın görevini B tamamladığında gerçek yapan B olur; sonraki görev B sırasındadır. Son üyeden sonra sıra başa döner.
- **K-05-02:** Yalnız görev tarihi ertelendiğinde planlanan sorumlu ve sıra değişmez.
- **K-05-03:** Sonraki tekrar tamamlanmamışken tamamlama geri alınabilir; sonraki açık kayıt kaldırılır ve önceki sorumlunun sırası geri gelir. Açık tekrarda sonradan düzenlenen başlık/tarih/tekrar tercihleri yeniden açılan görevde korunur. Düzenlenmemiş otomatik ileri tarih, önceki planlanan tarihe döner. Sonraki tekrar da tamamlanmışsa geri alma engellenir ve uyarı eylemin yapıldığı ekranda hemen gösterilir.
- **K-05-04:** Aynı gerçekleşme iki cihazdan tamamlanırsa backend'in ilk kabul ettiği tamamlama korunur; tek sonraki tekrar oluşur ve sıra bir kez ilerler.
- **K-05-05:** Güncel üye ayrılan üyeye bağlı açık ortak görevleri önizler. Uygula tek atomik paket; iptal, eski önizleme veya ret kısmi değişiklik yapmaz. Kişisel, tamamlanmış ve sağlam görevler ile gerçekleşme geçmişi korunur.
- **K-05-06:** Ayrı görev ayrıntısında gerçek sorumlu/üstlenen/yapan, tekrar/sıra ve kayıtlı gerçekleşmeler gösterilir. Yeni ortak complete ile history atomik oluşur; undo aynı olayı işaretler, re-complete yeni olaydır. Görev silinse/değişse kaydedilmiş olay kalır. Legacy kayıtta tutulmamış history uydurulmaz; hesap/ev yetkisi korunur.

## UR-06 — Alışveriş

- **K-06-01:** Ürün ve miktar kaydedildiğinde doğru listede görünür; başka kişi kendi kişisel alanında bu ürünü göremez.
- **K-06-02:** Alındı işaretini geri almak ürünü yeniden alınacak duruma getirir. “Yine lazım” işlemi önceki miktarı korur.
- **K-06-03:** Alışverişi A üstlendiğinde B listeyi açsa da üstlenen kişi A görünür.
- **K-06-04:** Yetkili güncelleme/silme backend'e kalıcı olarak yansır; uygulama yeniden açılınca eski kayıt geri gelmez.

## UR-07 — Gider, fatura ve paylaştırma

- **K-07-01:** 100,00 TL üç kişiye eşit bölündüğünde paylar 33,34 + 33,33 + 33,33 TL olur; toplam tam 100,00 TL'dir. Kalan kuruşlar seçili katılımcı sırasının başından dağıtılır.
- **K-07-02:** 900 TL için 500 + 200 + 200 TL özel pay kabul edilir; toplamı 900 TL etmeyen dağılım reddedilir ve kısmi borç kaydı oluşmaz.
- **K-07-03:** Ödenmemiş fatura üye borcu oluşturmaz. Kuruma ödeme kaydedildiğinde ilgili üye payları oluşur; bu işlem üyelerin borcunu otomatik kapatmaz.
- **K-07-04:** Aylık tekrar yeni dönemi hazırladığında eski tutardan otomatik borç üretmez; yeni tutar girilmesi gerekir.
- **K-07-05:** Eve sonradan katılan üyeye geçmiş giderin payı otomatik yüklenmez.
- **K-07-06:** Bekleyen ödeme bildirimi bulunan gider düzenlenemez. Başka üyenin masrafını düzenleme backend'de de sahiplik kuralına uyar.

## UR-08 — Borç ve ödeme bildirimi

- **K-08-01:** 200 TL açık borç için 201 TL bildirim reddedilir; 100 TL bildirim beklerken bakiye 200 TL kalır.
- **K-08-02:** Alacaklı bekleyen 100 TL'yi onayladığında bakiye 100 TL olur. Aynı onay yeniden işlendiğinde bakiye bir kez daha azalmaz.
- **K-08-03:** Bekleyen bildirimi alacaklı reddederse veya gönderen geri çekerse bakiye değişmez.
- **K-08-04:** Bekleyen tutar ikinci kez bildirilemez; bekleyen bildirimlerin toplamı ve kalan borç birlikte dikkate alınır.
- **K-08-05:** Onaylı 100 TL ödemenin geri alınmasına yönelik düzeltmeyi karşı taraf kabul ederse örnek bakiye 200 TL'ye döner. Düzeltmeyi isteyen kendi talebini onaylayamaz; reddedilirse mevcut bakiye korunur.
- **K-08-06:** Borç/ödeme ile ilgisi olmayan hesap doğrudan onay/ret/düzeltme isteği gönderdiğinde backend reddeder.

## UR-09 — Masraf belgesi ve kota

- **K-09-01:** Yalnız gerçek yükleme doğrulanınca ek görünür; hata/çakışma başarı değildir.
- **K-09-02:** Belgeyi yalnız gider creator'ı ekler/kaldırır; aktif üyeler ve gerçek arşiv sahibi okuyabilir. Yetki doğrudan backend'dedir.
- **K-09-03:** Vazgeç hiçbir şey silmez; onaylanan kaldırma yalnız eki kaldırır, gider/para/geçmiş korunur.
- **K-09-04:** Toplam proje yükleme bütçesi dolunca yeni belge engellenir; görev tamamlama etkilenmez. Silme harcanan yükleme bütçesini iade etmez.

## UR-10 — Bildirimler ve tercihler

- **K-10-01:** A'nın bildirim tercihini değiştirmek B'nin tercihini değiştirmez; A'nın tercihi oturum yeniden açılınca korunur.
- **K-10-02:** Başka üye görevi üstlendiğinde önceki sorumluya ilgili bildirim ulaşır; ilgisiz üyeye gitmez.
- **K-10-03:** Vadesi gelen fatura hatırlatması ilgisiz üyede görünmez; fatura ödenince artık geçerli olmayan hatırlatma kalkar.
- **K-10-04:** Alıcı kendi bildirimini okundu/gizli yapar, geri gösterir; ilgili kaydı açmak ayrıca güncel ev/hesap yetkisi ister ve ödeme onayı vermez.
- **K-10-05:** Bildirim doğrulanmış gerçek kaynak geçişine ve deterministik olay kimliğine bağlıdır; aynı olay tekrar üretilmez, sahte aktör/alıcı/metin reddedilir.

## UR-11 — Ayrılma, yönetici devri ve arşiv

- **K-11-01:** Açık borcu bulunan üyenin ayrılma isteği reddedilir; üyeliği ve erişimi korunur.
- **K-11-02:** Yönetici devri teklif edildiğinde yeni kişi kabul edene kadar roller değişmez. Kabul sonrası yetkiler birlikte değişir; eski yönetici kendiliğinden evden ayrılmış sayılmaz.
- **K-11-03:** Ayrılmasına engel bulunmayan üye ayrıldığında aktif üye listesinden çıkar ve eski evin ortak verilerine yeni okuma/yazma yapamaz.
- **K-11-04:** Son üye arşivlemeyi onaylamaktan vazgeçerse ev açık kalır. Uygun koşullarda onaylarsa ortak görev/gider geçmişine salt okunur erişim sunulur; düzenleme backend'de reddedilir.

## UR-12 — Offline ve eşitleme

- **K-12-01:** Bağlantı yokken desteklenen görev/alışveriş işlemi kuyruğa alınır ve bekliyor görünür; uygulama yeniden açıldığında kuyruk korunur.
- **K-12-02:** Bağlantı geldiğinde işlem doğru kayda gönderilir. Başarılı eşitleme sonrası diğer yetkili hesapta görünür ve aynı kuyruk kaydı tekrar işlenerek çoğalmaz.
- **K-12-03:** Aynı görev başka cihazda önce tamamlanmışsa ilk kabul edilen kayıt korunur; kaybeden işlem başarı olarak sunulmaz.
- **K-12-04:** Offline ödeme veya davet kabulü yapılmaz; kullanıcıya bağlantı gerektiği açıklanır.

## Ders kapıları

| Kimlik | Gereksinim | Doğrulama |
|---|---|---|
| DR-01 | Flutter/Dart, en az bir mobil platform | İmzalı iOS build ve çalışan gerçek cihaz/emülatör |
| DR-02 | En az 15 anlamlı backend yapısı | D01…16 alan, ilişki, CRUD ve kalıcılık |
| DR-03 | En az 15 farklı çalışan ekran | E01…15 giriş/çıkış ve işlev kontrolü |
| DR-04 | Online backend CRUD | Gerçek repository, yeniden okuma ve ikinci hesap |
| DR-05 | Auth, oturum, çoklu rol ve backend yetkisi | Üye/yönetici/sahiplik; doğrudan izin ve ret |
| DR-06 | UX, responsive, loading/error/empty | 320 px, 2x yazı, klavye, retry/erişim kaybı |
| DR-07 | Koddan önce analiz ve prompt sözleşmesi | İlgili küme/sürüm/AC okunmadan üretime geçilmez |
| DR-08 | Gereksinim→prompt→kaynak→test→sonuç | Her küçük P ve AC için gerçek kayıt |
