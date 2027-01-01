# Görevler, sıra, geçmiş ve hatırlatmalar

<a id="ev-02"></a>

<!-- Önceki kaynak: docs/prompts/02-gorev-domain.md -->

# EV-02 — Görev modeli, tekrar ve dönüşüm

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Geçerli geliştirme sözleşmesi.

Gerçek geçmiş: DEV-001, DEV-003. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Görev modeli, tekrar ve dönüşüm için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **UR-04, UR-05; K-04-02/03, K-05-01/02/03**. [Ortak bağlam](../../Rules/general_rules.md), [mimari](../../../teslim-belgeleri/03-teknik-mimari.md), [veri](../../../teslim-belgeleri/04-veri-modeli.md), [yetki](../../../teslim-belgeleri/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

## Sıralı promptlar

Ortak bağlamı ve referans belgelerin kullanılan sürümünü her uygulama kaydına ekle. Aşağıdaki adımları sırayla, her adımın çıktısını inceleyerek uygula.

### P-EV-02.1 — Model sözleşmesini koru

```text
HomeTask(id:String,title:String,personal:bool,timing:TaskTiming?,done:bool,
completedAt:DateTime?,nextTaskId:String?,assignedTo:String?,claimedBy:String?,
completedBy:String?,completedByName:String?,rotationMemberIds:List<String>?,
rotationIndex:int?) modelini oluştur. TaskTiming dueDate ve nullable daily/
weekly repetition tutmalı. Alanlar final, üye sırası değiştirilemez kopya olsun.
edit/withClaim işlemleri yeni değer döndürsün. Başlık trim sonrası 1–500 UTF-16
birimi; eski tamamlanmış kayda sahte yapan ekleme. AC-EV-02.10.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-02.2 — Tekrar ve sırayı hesapla

```text
TaskRules.nextDate planlanan saatten takvimde günlük +1/haftalık +7 adımla
completedAt'tan ileri ilk tarihi seçsin; eşitse bir sonraki adıma geçsin.
Erteleme aynı id'yi/sorumluyu/sırayı korusun. nextTurn 2–50 benzersiz aktif
üye, geçerli index ve assignedTo=order[index] şartını denetlesin. Son üyeden
sonra başa dön. Gerçek yapan farklı olsa da sırayı planlanan index'ten ilerlet.
Claim/release tamamlanma/sıra ilerletmesin; yalnız üstlenen bırakabilsin.
Kişisel göreve ortak aktör/dönüşüm atama. AC-EV-02.1/4/6/8/9.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-02.3 — Geri almayı sınırla

```text
TaskRules.toggle, tekrarlı tamamlamada mevcut kaydı done+completedAt ile
kapatıp tek successor ve nextTaskId üretsin; yeni kayda eski üstlenen/yapanı
taşıma. Geri almada açık successor kaldırılıp önceki sıra açılsın. Sonraki
zaten tamamlandıysa reddet. Açık successor'da bilinçli değiştirilen başlık/
tarih/tekrar ve null tarih korunsun; değişmemiş otomatik tarih eski planlanan
tarihe dönsün. Silinen successor'a işaret eden önceki bağ ve tekrar temizlensin.
Dönüşümü tek liste sonucu döndür; repository hatasında kısmi görünüm üretme.
AC-EV-02.2/3/5/7; sunucu transaction'ı bu saf kuralın kapsamı değildir.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-02.4 — ShoppingItem ve JSON sözleşmesi

```text
ShoppingItem(id,name,quantity,purchased) final alanlarını oluştur. HomeTask dueDate/repetition alanlarını flat JSON, tarihleri ISO-8601, enumları daily/weekly adıyla serileştir. Optional ortak alanları null olarak okuyabil; bilinmeyen sürüm/tür bozuksa repository yüklemesi hata versin. Bütün alanların sözlüğünü 04 ile eşleştir. Kişisel ShoppingItem içinde henüz personal/claimedBy yoktur; sırf hedef şema diye ekleme. AC-EV-02.10; tam alan round-trip kapsamını kaynak incelemesinden ayır.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir.
```

## Kabul kriterleri

| Kimlik | Ölçülebilir koşul | Kontrol / kanıt yolu |
|---|---|---|
| AC-EV-02.1 | Erteleme kimliği ve sırayı korur, yeni tekrar üretmez. | test/view_models_test.dart |
| AC-EV-02.2 | Tamamlama ve izinli geri alma tek açık tekrarı oluşturur/kaldırır. | test/task_rules_test.dart |
| AC-EV-02.3 | Sonraki tekrar tamamlandıysa geri alma reddedilir. | test/task_rules_test.dart |
| AC-EV-02.4 | Gerçek yapan planlanan sorumludan farklı olabilir; dönüşüm sırası planlanan sorumluya göre ilerler. | test/task_rules_test.dart |
| AC-EV-02.5 | Açık tekrarda kapatılan tarih/tekrar veya değiştirilen başlık geri alındığında korunur. | test/view_models_test.dart |
| AC-EV-02.6 | 1 Aralık 09:30 günlük iş 17 Aralık 10:00 tamamlanırsa sonraki tarih 18 Aralık 09:30; yıl sınırında haftalık takvim ve eşit an ileri adımı korunur. | [Tekil kanıt eşleştirmesi](../../../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-02.7 | Sonraki kaydı silmek önceki nextTaskId/tekrar bağını keser; geri alma kendiliğinden yeni tekrar üretmez. | [Tekil kanıt eşleştirmesi](../../../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-02.8 | Tekrarlı/eksik/aktif olmayan üyeli veya assignedTo ile tutarsız sıra reddedilir. | [Tekil kanıt eşleştirmesi](../../../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-02.9 | Üstlenme sorumlu/sırayı korur; başkası bırakamaz; kişisel görevi üstlenme reddedilir. | [Tekil kanıt eşleştirmesi](../../../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-02.10 | HomeTask/TaskTiming ve ShoppingItem alanları 04 sözlüğüyle eşleşir; mevcut dosya okuması kimlik, trim başlık ve repetition değerini korur. Tam alan round-trip ayrı kontrol kapsamıdır. | [Tekil kanıt eşleştirmesi](../../../teslim-belgeleri/08-izlenebilirlik.md) |

## Kapsam dışı

Çok cihaz atomik tamamlama, ortak görev ekranları ve sunucu üyelik doğrulaması.

## Çıktılar

- [lib/features/tasks/domain/home_task.dart](../../../../lib/features/tasks/domain/home_task.dart)
- [lib/features/tasks/domain/task_rules.dart](../../../../lib/features/tasks/domain/task_rules.dart)
- [lib/features/tasks/application/task_view_model.dart](../../../../lib/features/tasks/application/task_view_model.dart)

- [lib/features/shopping/domain/shopping_item.dart](../../../../lib/features/shopping/domain/shopping_item.dart)
- [test/task_rules_test.dart](../../../../test/task_rules_test.dart)
- [test/view_models_test.dart](../../../../test/view_models_test.dart)
- [test/local_repository_test.dart](../../../../test/local_repository_test.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../../../teslim-belgeleri/08-izlenebilirlik.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

EV-00 sonrasında saf görev ve ürün modellerini kur. Gecikmiş tekrarda planlanan saati koru ve tek sonraki kayıt oluştur.

**Bağlam** · K-05-02 · K-05-03 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-001](../../kayitlar/DEV-001-flutter-ilk-aktarim.md) · [DEV-013](../../kayitlar/DEV-013-flutter-pdd-tam-denetim.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-02.1 | [home_task.dart](../../../../lib/features/tasks/domain/home_task.dart) |
| P-EV-02.2 | [task_rules.dart](../../../../lib/features/tasks/domain/task_rules.dart) |
| P-EV-02.3 | [task_rules.dart](../../../../lib/features/tasks/domain/task_rules.dart) |
| P-EV-02.4 | [shopping_item.dart](../../../../lib/features/shopping/domain/shopping_item.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-001](../../../dogrulama/DEV-001.md) · [DEV-013](../../../dogrulama/DEV-013.md)


## Swift referans sözleşmesi

<a id="ev-13"></a>

<!-- Önceki kaynak: docs/prompts/13-swift-ortak-veri.md -->

# EV-13 — Swift ortak veri ve sıra referansını yeniden oluşturma

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez. Bu kümeyi kod üretiminde atla.

Sürüm: 1.0 · 18 Aralık 2026 · **Swift referans sözleşmesi.** Eski Swift kapsamının belgelenmesi tamamlandı. Flutter aktarımı yapılmadı.

## Amaç

Mevcut Swift davranışını ayrıntılı ve yeniden uygulanabilir küçük adımlarla belgelemek.

## Bağlam

Modül sözleşmesi, [karar kaydı](../../../modules/KARAR-KAYDI.md), [veri](../../../teslim-belgeleri/04-veri-modeli.md), [yetki](../../../teslim-belgeleri/06-yetkilendirme.md) ve ortak küme bağlamı geçerlidir. Kaynaklar modül içinde göreli adlarıyla listelidir. Swift kaynakları salt okunurdur; bugünkü görev kod üretmez/deploy yapmaz.

## Sıralı promptlar

### P-EV-13.1 — Alan ve kaynaklar

```text
Private users/uid ve shared households/home görev/alışveriş feedlerini repository katmanında birleştir. Eski personal=false veriyi paylaşma; cache UID+ev ayrımı ve generation ile geç sonuç engeli sağla.
İş kuralını domain, veri erişimini repository, koordinasyonu ViewModel içinde tut.
İlgili AC-EV-13 koşullarına göre hata/iptal/çakışma senaryosunu doğrula; gerçek sonucu ayrı kaydet.
```

### P-EV-13.2 — Atomik ortak yazma

```text
Görev ve alışveriş için bağımsız _state revision uygula. Her pakette +1 ve kayıtlarda yeni _revision doğrula; eski sürümün bütün paketini reddet. Offline yerel sonucu sunucu kabulü gibi sunma.
İş kuralını domain, veri erişimini repository, koordinasyonu ViewModel içinde tut.
İlgili AC-EV-13 koşullarına göre hata/iptal/çakışma senaryosunu doğrula; gerçek sonucu ayrı kaydet.
```

### P-EV-13.3 — Aktör ve dönüşüm

```text
Sorumlu/üstlenen/gerçek yapanı ayır. Yalnız kendi üstlenmesini bırak; tamamlamada gerçek actor kaydet. 2–50 aktif tekil üye sırasını planlanan sorumlu üzerinden ilerlet, tek successor üret; geri almada açık successor silinsin.
İş kuralını domain, veri erişimini repository, koordinasyonu ViewModel içinde tut.
İlgili AC-EV-13 koşullarına göre hata/iptal/çakışma senaryosunu doğrula; gerçek sonucu ayrı kaydet.
```

## Kabul kriterleri

| Kimlik | Beklenen davranış | Kanıt durumu |
|---|---|---|
| AC-EV-13.1 | Aynı evdeki üye diğerinin kişisel verisini okuyamaz. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-13.2 | Görev ve alışveriş revisionları bağımsız; eski sürüm yazısı yeni veriyi ezmez. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-13.3 | Ev değişince eski feed veya editör yeni eve kayıt taşımaz. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-13.4 | A sırasını B yaparsa yapan B, sonraki sıra B; üstlenme/erteleme sırayı ilerletmez. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-13.5 | Sonraki tamamlanmışsa geri alma reddedilir; açık sonraki tek paketle kaldırılır. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |

## Kapsam dışı

Swift canlı ortamını değiştirme; Flutter'a taşındı veya bugün test edildi iddiası; izin olmadan deploy/harici mesaj. Yeni gider/ödeme/arşiv kapsamı.

## Çıktılar

- Mevcut referans modülü
- [PDD çalışma kuralları](../../../teslim-belgeleri/07-pdd-calisma-kurallari.md)

Yukarıdaki orijinal Swift dosya adları tarihsel çıktı referansıdır; bu turda yeniden üretilmedi. Yeni Flutter implementasyon dosyaları sonraki gerçek görevde koddan önce seçilecek.

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — Swift referans sözleşmesi tamamlandı; Swift/Flutter uygulama kodu değiştirilmedi. AC koşulları test planı/kaynak kanıtıdır, bugünkü test sonucu değildir.

## Güncel okuma eki

Sonradan eklenen açıklama. Yardımcı geçmiş referansı. Flutter üretiminde atlanır.

Ortak ürün ve görevi EV-17…24 üzerinden kur. Kişisel veriyi otomatik taşıma.

**Bağlam** · DR-07 · DR-08 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-012](../../kayitlar/DEV-012-geriye-donuk-belgeleri-tamamlama.md) · [DEV-013](../../kayitlar/DEV-013-flutter-pdd-tam-denetim.md)


## Swift referans sözleşmesi

<a id="ev-14"></a>

<!-- Önceki kaynak: docs/prompts/14-swift-hatirlatma.md -->

# EV-14 — Swift yerel hatırlatma referansını yeniden oluşturma

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez. Bu kümeyi kod üretiminde atla.

Sürüm: 1.0 · 18 Aralık 2026 · **Swift referans sözleşmesi.** Eski Swift kapsamının belgelenmesi tamamlandı. Flutter aktarımı yapılmadı.

## Amaç

Mevcut Swift davranışını ayrıntılı ve yeniden uygulanabilir küçük adımlarla belgelemek.

## Bağlam

Modül sözleşmesi, [karar kaydı](../../../modules/KARAR-KAYDI.md), [veri](../../../teslim-belgeleri/04-veri-modeli.md), [yetki](../../../teslim-belgeleri/06-yetkilendirme.md) ve ortak küme bağlamı geçerlidir. Kaynaklar modül içinde göreli adlarıyla listelidir. Swift kaynakları salt okunurdur; bugünkü görev kod üretmez/deploy yapmaz.

## Sıralı promptlar

### P-EV-14.1 — Plan

```text
Tamamlanmamış, reminderEnabled=true, gelecekte tarihli görevleri tarihe ve eşitlikte kimliğe göre sırala; en çok 60 yerel plan seç. Ortak görev alıcısını sorumlu/üstlenen filtresiyle sınırla.
İş kuralını domain, veri erişimini repository, koordinasyonu ViewModel içinde tut.
İlgili AC-EV-14 koşullarına göre hata/iptal/çakışma senaryosunu doğrula; gerçek sonucu ayrı kaydet.
```

### P-EV-14.2 — İzin ve yaşam döngüsü

```text
Bildirim iznini ve hatayı açık sun. Görev/scope değişince planı yenile; uygun olmayan bekleyenleri kaldır. İzin reddini görevin kaydedilmesine engel yapma. FCM veya uygulama kapalıyken uzaktan tepki uygulanmış gibi gösterme.
İş kuralını domain, veri erişimini repository, koordinasyonu ViewModel içinde tut.
İlgili AC-EV-14 koşullarına göre hata/iptal/çakışma senaryosunu doğrula; gerçek sonucu ayrı kaydet.
```

## Kabul kriterleri

| Kimlik | Beklenen davranış | Kanıt durumu |
|---|---|---|
| AC-EV-14.1 | Yalnız uygun ve ilgili kullanıcıya ait görev planlanır. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-14.2 | Bildirim izni reddedildiğinde görev akışı sürer, planlandı iddiası yapılmaz. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-14.3 | Tamamlanan/silinen veya kapsamdan çıkan görevin bekleyen hatırlatması kaldırılır. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |

## Kapsam dışı

Swift canlı ortamını değiştirme; Flutter'a taşındı veya bugün test edildi iddiası; izin olmadan deploy/harici mesaj. Yeni gider/ödeme/arşiv kapsamı.

## Çıktılar

- Mevcut referans modülü
- [PDD çalışma kuralları](../../../teslim-belgeleri/07-pdd-calisma-kurallari.md)

Yukarıdaki orijinal Swift dosya adları tarihsel çıktı referansıdır; bu turda yeniden üretilmedi. Yeni Flutter implementasyon dosyaları sonraki gerçek görevde koddan önce seçilecek.

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — Swift referans sözleşmesi tamamlandı; Swift/Flutter uygulama kodu değiştirilmedi. AC koşulları test planı/kaynak kanıtıdır, bugünkü test sonucu değildir.

## Güncel okuma eki

Sonradan eklenen açıklama. Yardımcı geçmiş referansı. Flutter üretiminde atlanır.

Hatırlatmada EV-28 ve EV-31 geçerlidir. İzin yalnız kullanıcının eylemiyle istenir.

**Bağlam** · DR-07 · DR-08 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-012](../../kayitlar/DEV-012-geriye-donuk-belgeleri-tamamlama.md) · [DEV-013](../../kayitlar/DEV-013-flutter-pdd-tam-denetim.md)


<a id="ev-18"></a>

<!-- Önceki kaynak: docs/prompts/18-ortak-gorev-temeli.md -->

# EV-18 — Ortak görev temeli

21 Aralık 2026 · v1.0 · Yeni özellik; koddan önce hazırlanmıştır. UR-03/04/12; K-04-01/02/04 temel alt kapsamı, K-03-01/02, K-12-01/02. Swift ortak veri/gerçek yapan ve HTML yardımcı referanstır; hocanın şartları önceliklidir.

## Amaç ve sınır
Evimiz'de tek seferlik tarihsiz/tarihli ortak görev CRUD, tamamlama/geri alma ve gerçek yapanı bağla. Kişisel JSON ve ortak alışveriş korunur. Sorumlu seçimi, üstlenme, günlük/haftalık ortak tekrar ve dönüşüm sonraki dilimdir; mevcut kişisel tekrar aynen sürer. Yeni koleksiyon başlangıçtan bu sınırlı şemayla korunur; ileri alanlar henüz açılmaz.

## Sıralı küçük promptlar — gerçek uygulama metni

### P-EV-18.1 — Ortak görev şeması ve VM
HomeTask'ı JSON uyumluluğunu bozmadan kullan. Ortak VM actor UID ve güncel görünen ad okuyucusuyla çalışsın. Yeni görev personal=false; tek seferlik, ileri atama/claim/rotation alanları yok. Tamamlamada gerçek actor, geri almada actor/time temizliği; tamamlanmış görev düzenlenemez. Tarih ve kişisel tekrar davranışı değişmesin. Ortak tarih Timestamp, tamamlanma server timestamp olur; pending null tarih geçmişe sahte an eklemez. AC-EV-18.1/2.

### P-EV-18.2 — Ortak revision adaptörünü yeniden kullan
Alışverişin çalışan wire şemasını/yolunu koruyarak paylaşılan koleksiyon listener/batch/metadata/close işini ortak altyapıya çıkar. Küçük shopping/task codec'leri ile alan/tip/kimlik doğrulaması ayrı kalsın. Save, kaynak revision'ı ilk await'ten önce sabitlesin; eski form/listeyi yeni gelen snapshot sürümüne sessiz rebase etmesin. Sync feed VM ile revision'ın aynı anlık görüntüde kalmasını sağlasın. UID/ev kapanışı ve pending/ack/red korunur. AC-EV-18.3/4.

### P-EV-18.3 — Backend tek seferlik görev kuralları
households/{home}/tasks/_state schemaVersion=1/revision+1; görev id/title/dueAt/done/completedAt/completedBy/completedByName/_revision. Güncel verified member okur/yazar. Yeni görev done=false, actor/time null. Tamamlama başlık/tarihi korur, request.auth.uid ve request.time kaydeder; ad null veya o UID'nin gerçek ev profil adı. Geri alma time/actor/name null yapar. Tamamlanmış kaydın geçmişini değiştirme, state silme, stale/yarım paket, bilinmeyen alanlar, kişisel veya ileri tekrar/atama alanları ret. Aktif görev ad/tarih düzenlenebilir; silme ortak state artışına bağlı. AC-EV-18.2/3/5.

### P-EV-18.4 — Kaynak seçimi ve mevcut görev görünümü
Evimiz görevleri için UID/home bazlı ayrı workspace/model bağla; mevcut alışveriş workspace yaşam döngüsünü ortaklaştır, üyeliği iki kez gereksiz başlatma. TaskPage kişisel/ortak kaynağı seçsin, gate/retry/kişisel dönüş ve cache/pending metni erişilebilir olsun. Kart yapan adını gösterir, kimlik/e-posta ifşa etmez. Ortak editörde Alan=Evimiz ve pending Kapat; desteklenmeyen ortak tekrar seçicisi açılmaz. Hesap/ev değişimi eski route/editörü kapatır; onay beklerken yeni kaynağa silme gitmez. Tasarım korunur. AC-EV-18.4/6.

### P-EV-18.5 — Kanıt ve teslim durumu
Eski alışveriş/hesap/ev regresyonu; ortak görev VM create/done/undo/delete/repeat ret, widget gate/CRUD/pending, workspace UID/home ve domain şema kontrolleri. Demo rules aktör/ad/tarih sahteciliği, tarih tipi, ileri alan, stale/yarım paket/yarış/üyelik kaybı ret; gerçek kullanıcı verisine yıkıcı test yapma. Analyze/full suite, normal imzalı iOS/Keychain/update ve kişisel JSON hash koruması. Yalnız yetkili Flutter rules yayını. Gerçek iki hesap/offline kabulünü bekliyor yaz. AC-EV-18.1…7.

## Kabul kriterleri

| Kimlik | Ölçülebilir sonuç |
|---|---|
| AC-EV-18.1 | Kişisel kayıt/tekrar aynı kalır; ortak create/edit/delete doğru kaynakta, personal=false; ortak tekrar/ileri alan ret |
| AC-EV-18.2 | Tamamlama gerçek actor/server time, ad sahte olamaz; undo tüm yapan alanlarını temizler; completed düzenleme ret |
| AC-EV-18.3 | State tam +1; stale/yarım paket atomik ret; değişiklik eski sürümü sabitler, sessiz rebase yok |
| AC-EV-18.4 | UID/home/verification değişimi kaynakları kapatır; geç sonuç eski listeyi geri getirmez; kişisel kayıt taşınmaz |
| AC-EV-18.5 | Güncel verified member CRUD; yabancı/unverified/ayrılan/kapalı ev ve kişisel yol ret |
| AC-EV-18.6 | Swift düzeninde gerçek Evimiz CRUD/actor/gate/retry/pending/Kapat; kişisel alana dönüş erişilebilir |
| AC-EV-18.7 | Eski alışveriş/ev regresyonu ve yeni anlamlı otomatik/native kanıt; iki hesap manuel sonucu ayrı |

## Çıktılar
core/data ortak Firestore koleksiyon altyapısı; shopping/task codec adaptörleri; core/app household kayıt workspace'i ve iki ince tipli wrapper; TaskVM/TaskPage/TaskEditor ve main/session/kabuk; firebase/firestore.rules; anlamlı Dart ve demo rules testleri; güncel modül/şema/AC/sonuç belgeleri. Yeni paket/mimari sistemi veya Swift mutasyonu yok. Alışverişin kabul edilmiş şeması değişmez.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-04 ve EV-17 sonrası kişisel listeyi ortak evden ayır. Ortak görev yazısı ürün listesinin revizyonunu tüketmez.

**Bağlam** · K-03-01 · K-03-02 · K-04-01 · K-12-01 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-020](../../kayitlar/DEV-020-ortak-gorev-temeli.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-18.1 | [shared_task_rules.dart](../../../../lib/features/tasks/domain/shared_task_rules.dart), [task_view_model.dart](../../../../lib/features/tasks/application/task_view_model.dart) |
| P-EV-18.2 | [firestore_task_repository.dart](../../../../lib/features/tasks/data/firestore_task_repository.dart), [firestore_record_repository.dart](../../../../lib/features/household/data/firestore_record_repository.dart) |
| P-EV-18.3 | [firestore.rules 823](../../../../firebase/firestore.rules#L823) |
| P-EV-18.4 | [shared_task_workspace.dart](../../../../lib/app/shared_task_workspace.dart), [task_page.dart](../../../../lib/features/tasks/presentation/task_page.dart) |
| P-EV-18.5 | [shared_task_test.dart](../../../../test/shared_task_test.dart), [check_task_rules.py](../../../../tool/check_task_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-020](../../../dogrulama/DEV-020.md)


<a id="ev-21"></a>

<!-- Önceki kaynak: docs/prompts/21-ortak-gorev-tekrari.md -->

# EV-21 — Ortak görev günlük/haftalık tekrar

22 Aralık 2026 · v1.0 · Koddan önce sözleşme. UR-04/05/12, K-05-03/04, KD-07/08/09/11, DR-06. Önce ortak tekrar; dönüşümlü üye sırası ayrı dilim. Swift salt okunur ürün referansı, öğretmen PDD kuralları önceliklidir.

### P-EV-21.1 — Tekrar ve zincir domain sözleşmesi
Ortak TaskTiming günlük/haftalık kabul etsin; tek completion tek yeni açık occurrence doğursun, planlanan tarihten tamamlamadan sonraki ilk uygun takvim tarihine atlasın. Mevcut TaskRules günlük/haftalık algoritması yeniden kullanılır. Tamamlanan kaydın nextTaskId'sine ek reciprocal previousTaskId yalnız shared kaynakta eklenir; undo yalnız açık child'ı atomik kaldırır, child tamamlandıysa reddeder. Child'daki bilinçli başlık/tarih/tekrar değişikliği korunur. Silme yalnız seçili kaydı siler; komşu bağlar aynı pakette temizlenir. Rotation bu dilimde hâlâ ret. AC-EV-21.1/2/3.

### P-EV-21.2 — Wire ve backend atomik bağlantı
repeat/nextTaskId/previousTaskId optional nullable, eski EV-18/19 belgeleri okunabilir; bilinmeyen/bozuk alan ret. Timestamp/gerçek yapan/server zamanı/assignee/claim kuralları korunur. Revision'lı tek batch parent completion+child, undo+child delete, delete+komşu detach içerir. Backend parent-child karşılıklı bağını getAfter ile doğrulasın; parent tek başına completion, sahte ikinci child, stale revision, completed child undo, yetkisiz ev yazısı reddedilsin. Takvim hesabı domain'de; backend child tarihini parent'tan ileri ve bağlantıyı aynı revision'da doğrular, tüm yerel saat dilimi hesabını yaptığını iddia etmez. AC-EV-21.2/3/4/5.

### P-EV-21.3 — Mevcut form ve kartlar
Ortak tarihli formda mevcut Tekrar seçicisini aç; Tek sefer/Her gün/Her hafta ve Vazgeç davranışı kişisel formdaki gibi. Mevcut kart tekrar bilgisini göstersin; yeni tasarım/bağımsız ekran üretme. Claim/erteleme yeni occurrence üretmez; kaydetme hatası formu kapatmaz. Offline/pending/retry DEV-022 mekanizması korunur. AC-EV-21.1/5/6.

### P-EV-21.4 — Gerçek doğrulama ve kabul
Domain/VM/codec/widget ve doğrudan loopback demo backend kontrolleriyle bağlantı/undo/edit/delete/race/old-read doğrula. Analiz, uygun regresyon, normal imzalı iOS/Keychain ve kişisel JSON korunumu; yalnız Flutter rules yayını. Yeni manuel adımları otomatik geçti sayma. Güncel PDD/kod/test eşleştirmesi ve 15+15 açık durumu bildir. AC-EV-21.1…7.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-21.1 | Günlük/haftalık ortak tarihli görev kaydedilir; gecikmede tek ileri child oluşur |
| AC-EV-21.2 | Completion+child ve undo+child delete tek revision; ikinci completion/stale batch reddedilir |
| AC-EV-21.3 | Açık child düzenlemeleri undo'da korunur; tamamlanan child undo'yu engeller; silme komşuları ayırır |
| AC-EV-21.4 | Doğrudan sahte/eksik/çift child/başka ev/actor yazıları backend'de reddedilir |
| AC-EV-21.5 | Eski görevler okunur, kişisel kayıtlar ve assignment/claim/DEV-022 davranışı korunur |
| AC-EV-21.6 | Ortak form Tekrar açılır, iptal korunur ve mevcut tasarıma uyar; rotation hâlâ kapalı |
| AC-EV-21.7 | Gerçek otomatik/native sonuçlar ve yeni manuel kabul ayrıdır; 15+15 tamamlandı denmez |

Saat dilimi: mevcut referans gibi completion yapan cihazın yerel takvim/saat hesabı; wire anı Timestamp'tir ve diğer cihaz yerel gösterir. Ev çapında sabit IANA zaman dilimi/cihaz değişiminde DST politikası AK-06 olarak açık, bu dilimde çözüldü denmez. Yeni periyodiklik aylık değildir. Kişisel JSON formatı korunur; yeni reciprocal alan yalnız shared wire'dadır.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Ortak görev günlük/haftalık tekrar.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-21.1, P-EV-21.2, P-EV-21.3, P-EV-21.4. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-21.1, AC-EV-21.2, AC-EV-21.3, AC-EV-21.4, AC-EV-21.5, AC-EV-21.6, AC-EV-21.7. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-023](../../../dogrulama/DEV-023.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-19 ve EV-20 sonrası tekrarda tek çocuk kayıt oluşur. Çocuk tamamlanmışsa geri almayı reddet.

**Bağlam** · K-05-03 · K-05-04 · K-12-03 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-023](../../kayitlar/DEV-023-ortak-gorev-tekrari.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-21.1 | [task_rules.dart](../../../../lib/features/tasks/domain/task_rules.dart), [shared_task_rules.dart](../../../../lib/features/tasks/domain/shared_task_rules.dart) |
| P-EV-21.2 | [firestore_task_repository.dart](../../../../lib/features/tasks/data/firestore_task_repository.dart), [firestore.rules 823](../../../../firebase/firestore.rules#L823) |
| P-EV-21.3 | [task_editor.dart](../../../../lib/features/tasks/presentation/task_editor.dart), [task_page.dart](../../../../lib/features/tasks/presentation/task_page.dart) |
| P-EV-21.4 | [shared_task_repeat_test.dart](../../../../test/shared_task_repeat_test.dart), [check_task_repeat_rules.py](../../../../tool/check_task_repeat_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-023](../../../dogrulama/DEV-023.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Tekrarlı görevi iki kez bitirince ikinci alt görev oluşmasın. Tamamlanmış alt görev varken üst işlemi geri alma.


<a id="ev-23"></a>

<!-- Önceki kaynak: docs/prompts/23-donusumlu-gorev-sirasi.md -->

# EV-23 — Dönüşümlü görev sırası

22 Aralık 2026 · v1.0 · Koddan önce sözleşme. UR-04/05/12, K-05-01…04, KD-07…11 ve DR-06. Öğretmen PDD şartları öncelikli; Swift TaskRotation salt okunur referans. Kullanıcı DEV-024 otomatik ağ kabulünü geçti bildirdi. Mevcut TaskRules.nextTurn yeniden kullanılır, yeni ayrı algoritma kurulmaz.

### P-EV-23.1 — Sıra domain ve form sözleşmesi
Yalnız tarihli günlük/haftalık ortak görevde 2–50 benzersiz aktif üye sırası, geçerli index ve order[index]==assignedTo kabul et. Tamamlayan farklı olsa da planlanan index bir ilerler ve sarar; claim/erteleme ilerletmez. Eski formda sıra/index değişmişse stale ret. Undo önceki planlanan sıra/index'i geri getirir; child başlık/tarih/tekrar tercihleri korunur. Tekrar kapatılmışsa rotation temizlenir; bağımsız silmede komşu bağlantı ve rotation birlikte tutarlı kalır. Eski üye içeren kayıt geçmiş olarak okunur, completion için açık görevin sırası aktif üyelerle düzeltilir; kendiliğinden kullanıcı atlanmaz. AC-EV-23.1/2/3/4.

### P-EV-23.2 — Eski wire ve güvenli backend
Nullable optional rotationMemberIds/rotationIndex alanları; eski kayıtlar null okunur, malformed şema ret. Parent completion'da sıra/index sabit, child aynı order ve index+1, assignedTo yeni planlanan kişi; iki yönlü zincir ve revision atomikliği korunur. Backend list2…50/unique/active/index/assignee/repeat kapısını doğrular; atlanan kişi, sahte index, dış üye ve stale packet ret. Undo/delete cleanup tekrar kapatılınca rotation'ı temizler. Eski alanı olmayan belgelerde claim/release/completion yeni null alanlar yüzünden bozulmaz. AC-EV-23.1/2/3/5.

### P-EV-23.3 — Swift uyumlu küçük mevcut form
TaskEditor tarih+repeat açıkken Dönüşümlü sıra seçeneği; modalda sıraya üye ekle/çıkar/yukarı-aşağı ve Tamam/Vazgeç. Vazgeç formu değiştirmez; kayıt ancak Kaydet/Ekle ile gider. Sorumlu picker rotation listesiyle sınırlı ve index uyumlu; tekrar/tarih kapanınca rotation açıkça temizlenir. Kartta mevcut kişi etiketlerine ek planlanan sıra okunur. Widget SDK veya domain algoritması içermez; mevcut tasarım korunur, modal yeni bağımsız ekran sayılmaz. AC-EV-23.4/6.

### P-EV-23.4 — Hedefli kanıt ve yayın hazırlığı
Yalnız görev/domain/codec/editor/repeat/rotation ile ilgili testleri ve doğrudan demo task rules kontrollerini çalıştır; tüm uygulama regresyonunu otomatik başlatma. Analiz, normal imzalı native ve kişisel JSON koruma kontrolü; yeni production rules yayını somut kaynak/test sonucu hazırken açık yayın onayına sunulur. Yeni manuel kabul ayrı; gerçek iki cihaz yarış 8 bekleyeni kapanmaz. AC-EV-23.1…7.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-23.1 | 2–50 farklı aktif kişi+repeat/index/assignee tutarlı; farklı yapan planlanan sırayı bir ilerletir, wrap korunur |
| AC-EV-23.2 | Backend yanlış child/index/order/actor/üye ve eski revision'ı reddeder; tek atomik successor |
| AC-EV-23.3 | Undo/delete/tekrar kapatma links+rotation tutarlı; tamamlanmış child undo ret |
| AC-EV-23.4 | Claim/erteleme index'i ilerletmez; sıra değişmiş eski form reddedilir; eski üye completion öncesi açıkça düzeltilir |
| AC-EV-23.5 | Eski wire/null ek alanlar ve kişisel kayıt/DEV-024 retry korunur |
| AC-EV-23.6 | Modal üye seçimi/sıralama/iptal ve mevcut kart görünümü işlevsel, tek kişiyle kayıt yok |
| AC-EV-23.7 | Hedefli test/native/kişisel koruma kanıtı, yayın ve yeni manuel kabul ayrı; 15+15 şişirilmez |

Çıktılar: mevcut task domain/VM/codec/editor/page, küçük rotation picker, task rules, ilgili hedefli test ve PDD/kanıt. Yeni paket veya toplu göç yok; saat dilimi AK-06 politikası değiştirilmez. Finans ve bildirim ayrı kapsam; Swift canlı kaynakları değiştirilmez.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Dönüşümlü görev sırası.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-23.1, P-EV-23.2, P-EV-23.3, P-EV-23.4. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-23.1, AC-EV-23.2, AC-EV-23.3, AC-EV-23.4, AC-EV-23.5, AC-EV-23.6, AC-EV-23.7. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-025](../../../dogrulama/DEV-025.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-21 sonrası dönüşümlü sırada 2–50 tekil etkin üye gerekir. Başkası tamamlasa da sıra yalnız bir kez ilerler.

**Bağlam** · K-05-01 · K-05-02 · K-05-03 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-025](../../kayitlar/DEV-025-donusumlu-gorev-sirasi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-23.1 | [task_rules.dart](../../../../lib/features/tasks/domain/task_rules.dart), [home_task.dart](../../../../lib/features/tasks/domain/home_task.dart) |
| P-EV-23.2 | [shared_task_rules.dart](../../../../lib/features/tasks/domain/shared_task_rules.dart), [firestore.rules 823](../../../../firebase/firestore.rules#L823) |
| P-EV-23.3 | [task_rotation_picker.dart](../../../../lib/features/tasks/presentation/task_rotation_picker.dart) |
| P-EV-23.4 | [task_rotation_test.dart](../../../../test/task_rotation_test.dart), [check_task_rotation_rules.py](../../../../tool/check_task_rotation_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-025](../../../dogrulama/DEV-025.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Sıradan ayrılan üyeyi yeni göreve atama. İkiden az uygun üyede dönüşümü zorla sürdürme.


<a id="ev-24"></a>

<!-- Önceki kaynak: docs/prompts/24-ayrilan-uye-gorev-uyarisi.md -->

# EV-24 — Ayrılan ev üyesi için görev uyarısı ve düzeltme

22 Aralık 2026 · v1.0 · Koddan önce sözleşme. UR-04/05, K-05-01/02, KD-10/EV-23 inaktif üyeyi sessiz atlamama ve DR-06. Kullanıcı evden ayrılan sorumlu/sıra üyesi için görünür uyarı istedi; bekletmek yerine güncel sorumlu/sıra seçme eylemi sunulur. Yeni otomatik sıra atlama politikası kurulmaz.

### P-EV-24.1 — Domain üyelik durumu ve ViewModel
Açık ortak görevde aktif üyeler dışında kalan assignedTo veya rotationMemberIds tespitini saf TaskRules'ta tut; yalnız sıranın o kişiye gelmesini bekleme, listedeki gelecek inaktif kişi de uyarı doğursun. Güncel VM membership callback'i her değerlendirmede kullanılsın; profil adı değil gerçek üye ID kümesi belirlesin. Kişisel/tamamlanan geçmişte gereksiz uyarı yok. Açıklama ve düzeltme etiketi VM'de; sıra ilerletme/actor kuralları değişmez. AC-EV-24.1/2.

### P-EV-24.2 — Açık ve erişilebilir düzeltme
Kartta bu kişi artık evde değil açıklaması ve Sırayı düzenle / Sorumluyu değiştir düğmesi, mevcut TaskEditor'a açılır; completion dairesinin tap alanından ayrı olsun. Formda ayrılan üye uyarısı ve tek aktif üye kaldıysa sırayı kapatma rehberi sun. Kullanıcı picker'da açıkça sırayı kapatır ve sorumlu hâlâ ayrılan kişiyse formdaki assignee null olur; kaydetmeden veri yazılmaz. Aktif sorumlu korunur, iptal değişiklik yapmaz. Uyarı kendi başına veri silmez/atananı değiştirmez. AC-EV-24.2/3/4.

### P-EV-24.3 — Hedefli doğrulama ve güncelleme
Yalnız yeni üyelik uyarısı/domain/VM/widget ile etkilenen sıra/atama testleri; tam uygulama regresyonu yok. Aktif/ayrılmış sorumlu, gelecekteki sıra üyesi, kişisel/geçmiş, tek aktif üyeyle sırayı kapatma+unassign, düzeltme düğmesi+Kaydet/Vazgeç ve dar ekranı kontrol et. Analiz/normal iOS imza/kurulum/kişisel JSON korunumu. Rules/şema aynı kaldığı için yeni deploy yok. Kullanıcının yeni manuel kabulü ayrı bekler. AC-EV-24.1…5.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-24.1 | Açık ortak görevde ayrılan assignee veya sıradaki herhangi bir inaktif ID güncel üyelikten tespit edilir |
| AC-EV-24.2 | Kart ve form anlaşılır uyarı gösterir; düğme mevcut düzenleyiciye gider, yanlışlıkla completion yapmaz |
| AC-EV-24.3 | Sorumlu/sıra güncel kişilerle düzeltilir; tek aktif kişide açıkça sırayı kapatıp ayrılmış sorumluyu kaldırmak mümkündür |
| AC-EV-24.4 | Uyarı/verilen form iptali veri yazmaz; aktif, kişisel, tamamlanan geçmiş ve eski sıranın sessiz atlanmama kuralı korunur |
| AC-EV-24.5 | Hedefli test/native/veri kanıtı ve yeni manuel kabul ayrıdır; rules/Swift/billing değişmez, 15+15 şişirilmez |

Çıktılar: TaskRules/TaskVM/TaskPage/TaskEditor, hedefli test ve PDD/sonuç. Mevcut üyeler aynı verified yetki ve revision ile kaydeder; yeni backend izni gerekmez. Claim'i devralma ve otomatik sıra atlama bu kapsamda eklenmez.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Ayrılan ev üyesi için görev uyarısı ve düzeltme.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-24.1, P-EV-24.2, P-EV-24.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-24.1, AC-EV-24.2, AC-EV-24.3, AC-EV-24.4, AC-EV-24.5. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-026](../../../dogrulama/DEV-026.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-23 sonrası ayrılmış üyeyi açık görevde görünür kıl. Geçmişi değiştirme ve sessiz atlama yapma.

**Bağlam** · K-05-05 · K-11-03 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-026](../../kayitlar/DEV-026-ayrilan-uye-gorev-uyarisi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-24.1 | [task_view_model.dart](../../../../lib/features/tasks/application/task_view_model.dart), [task_rules.dart](../../../../lib/features/tasks/domain/task_rules.dart) |
| P-EV-24.2 | [task_page.dart](../../../../lib/features/tasks/presentation/task_page.dart), [task_editor.dart](../../../../lib/features/tasks/presentation/task_editor.dart) |
| P-EV-24.3 | [departed_task_member_test.dart](../../../../test/departed_task_member_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-026](../../../dogrulama/DEV-026.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Uyarıyı göstermek tek başına görevi değiştirmesin. Tamamlanmış geçmişi yeni kişiye atama.


<a id="ev-27"></a>

<!-- Önceki kaynak: docs/prompts/27-ayrilan-uye-toplu-gorev-duzenleme.md -->

# EV-27 — Ayrılan üyelerin açık görevlerini toplu düzenleme

22 Aralık 2026 · v1.0 · Koddan önce. Kullanıcı önerilen önizleme→Uygula toplu düzeltmeyi istedi. UR-04/05/12, yeni kullanıcı K-05-05, KD-10/DEV-026 ve DR-06. Öğretmen şart/PDD/mimari ve hedefli test tercihi korunur.

### P-EV-27.1 — Saf düzeltme planı
Yalnız açık ortak task'ta inaktif assignedTo veya rotation üyeleri etkilensin. Domain planı önce/sonra immutable liste üretir; tamamlanmış/kişisel/sağlam görev, başlık/tarih/repeat/claim/previous-next bağlantısı korunur, silme/tamamlama olmaz. Sıradan bütün inaktif kişiler çıkarılır: en az iki kişi kalırsa mevcut aktif sorumlu korunup index düzeltilir; mevcut kişi ayrılmışsa eski sıradaki bir sonraki aktif kişi alınır. Daha az kişi kalırsa rotation kapanır; aktif sorumlu korunur, ayrılan sorumlu seçilmiş güncel kişiye atanır. Sırasız ayrılan sorumlu da seçilene atanır. Tek paket için uygulama sınırı 100 değişen görev; sınırda sessiz parçalama veya kısmi yazma yok. AC-EV-27.1/2/3.

### P-EV-27.2 — Önizleme, stale ve atomik uygulama
TaskVM önizlemeyi kendi scope token'ına/current üye kümesine bağlar. Uygula öncesi güncel affected kümesi/önceki görev imzası/üyelik/target karşılaştırılsın; eklenen/silinen/değişen ilgili görev veya gözlenen üyelik farkı yeni önizleme gerektirsin. Tek RecordVM.change/repository save ile current liste+değişen kayıtlar, mevcut _state revision ve batch kullanılır; backend ret bütün paketi geri alır. UID/home değişiminde modal eski içeriği gizleyip apply kapatır. UI yalnız mevcut Evimiz'de ilgili görev varsa toplu düğme, kişi seçimi, görev sayısı/yeni sorumlu-sıra ve Uygula/Vazgeç; pending DEV-024 notice/retry korunur. Başlamış pakette Kapat iptal değildir. AC-EV-27.2/3/4/5.

### P-EV-27.3 — Hedefli kanıt ve normal güncelleme
Yeni domain/VM/widget plan ve atomic-failure/no-duplicate, stale tasks/membership/UID scope, cancel, 100 sınırı, 320/2x ile ilgili sıra/atama testleri. Yalnız yeni bulk task backend demo: çok kaydı tek revision düzeltme, stale/invalid target/başka ev/guest/member çıkışı ret ve paketin tamamının korunması; tüm uygulama/security suite tekrarı yok. Analiz, normal iOS/Keychain ve kişisel JSON korunumu. Rules/şema değişmiyorsa deploy yok; yeni Ali/Saner/Mert manuel kabulü ayrı. AC-EV-27.1…6.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-27.1 | Yalnız inaktif sorumlu/sıralı açık ortak görevler değişir; kişisel/geçmiş/sağlam görevler korunur |
| AC-EV-27.2 | Sıra filtreleme/reindex/sonraki aktif kişi ve küçük sıra kapatma doğru; seçili kişi aktif olmalı |
| AC-EV-27.3 | Önizleme/cancel yazmaz; tek save/revision atomik, ret kısmi başarı değildir, 100 sınırı aşılmaz |
| AC-EV-27.4 | İlgili görev/üyelik/target/scope stale ise yeni önizleme gerekir; eski modal başka UID/ev verisi yazamaz |
| AC-EV-27.5 | Mevcut kartlarda toplu düğme ve erişilebilir preview; pending/retry/close doğru, 320/2x taşmaz |
| AC-EV-27.6 | Hedefli otomatik/native/veri kanıtı ve yeni manuel kabul ayrı; 15+15 şişirilmez |

Çıktılar: küçük saf repair domain'i, TaskVM, TaskPage ve preview sheet, hedefli test/backend araçları/PDD. Yeni yetki/şema, otomatik üyelik silme, borç/finans davranışı veya arka planda kendiliğinden düzeltme yok. Üyelik güncellemesi henüz cihaza gelmemişse uygulama bunu biliyor sayılmaz; backend mevcut üyelik/revision yetkisini yine doğrular. Gözlenen üyelik değişimi apply öncesi reddedilir. Kullanıcının açık Uygula seçimi bu kayıtlarla sınırlı düzenleme iznidir.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Ayrılan üyelerin açık görevlerini toplu düzenleme.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-27.1, P-EV-27.2, P-EV-27.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-27.1, AC-EV-27.2, AC-EV-27.3, AC-EV-27.4, AC-EV-27.5, AC-EV-27.6. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-029](../../../dogrulama/DEV-029.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-24 uyarısından seçili ev için önizleme oluştur. Eski önizleme veya iptal hiçbir görevi değiştirmez.

**Bağlam** · K-05-05 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-029](../../kayitlar/DEV-029-ayrilan-uye-toplu-gorev-duzenleme.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-27.1 | [departed_task_repair.dart](../../../../lib/features/tasks/domain/departed_task_repair.dart) |
| P-EV-27.2 | [task_bulk_repair_editor.dart](../../../../lib/features/tasks/presentation/task_bulk_repair_editor.dart), [task_view_model.dart](../../../../lib/features/tasks/application/task_view_model.dart) |
| P-EV-27.3 | [bulk_task_repair_test.dart](../../../../test/bulk_task_repair_test.dart), [check_bulk_task_repair_rules.py](../../../../tool/check_bulk_task_repair_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-029](../../../dogrulama/DEV-029.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Önizlemede yazma. Üye listesi değişirse eski planı kısmen uygulama, yeni önizleme iste.


<a id="ev-28"></a>

<!-- Önceki kaynak: docs/prompts/28-gorev-hatirlatmalari.md -->

# EV-28 — Cihazda görev hatırlatmaları

22 Aralık 2026 · v1.0 · Koddan önce · UR-10/K-10-01 kısmi, EV-14 yerel referans, DR-06. Öğretmen küçük prompt/ölçülebilir AC, MVVM+Repository ve gerçek kanıt şartı korunur. Swift tarih/alıcı/60 sınırı referanstır; ilk Flutter dilimi görev başına alan yerine hesap+cihaz tercihi kullanır. Eski görev şeması değişmez.

### P-EV-28.1 — Saf plan
Açık, gelecekte tarihli kişisel ve mevcut UID assignedTo/claimedBy ortak görevleri seç. Atanmamış/başkasına ait/bitmiş/geçmiş/tarihsiz işleri dışla; tarih+anahtarla sırala, en yakın 60, alan çakışmasına dayanıklı anahtar. Tekrarda mevcut sonraki kayıt planlanır; bitmeyen görevin hayali tekrarları üretilmez. AC-EV-28.1/2.

### P-EV-28.2 — Yerel izin ve kaynak eşitleme
Repository arayüzü/native iOS UserNotifications köprüsü, ChangeNotifier koordinatör ve mevcut zil ayarı. Varsayılan kapalı hesap/guest ayrı cihaz tercihi; yalnız açık kullanıcı açma eylemi OS izni ister. Red/OS ayar değişimi/hata görev kaydını engellemez, planlandı diye gösterilmez. Görev değişimi/complete/delete/claim ve kaynak yüklenmesi planı yeniler. Hesap/ev geçişi native generation ile eski async sonucu geçersiz kılar, kendi bekleyen+teslim edilmiş bildirimlerini temizler. Başka kanalları silmez. Resume izin/planı tazeler. AC-EV-28.2/3/4/5.

### P-EV-28.3 — Hedefli kanıt ve belgeler
Domain/koordinatör fake repository/widget testleri: alıcı, tarih/sınır, ret, scope yarışları, kapatma, güncelleme ve hata. İlgili workspace testleri+analiz+normal imzalı iOS build/veri koruma. Gerçek OS izin/banner manuel kabulü ayrıdır. Paket/rules/Firestore şeması değişmez, tam regresyon gerekmez. AC-EV-28.6.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-28.1 | Yalnız uygun kişisel/ilgili ortak gelecek açık işler, tarih/anahtar sırası ve 60 sınırı |
| AC-EV-28.2 | Güncelleme/tamamlama/silme/claim/sonraki tekrar planı yeniler; tarihsiz/geçmiş iş bildirim üretmez |
| AC-EV-28.3 | İzin kullanıcı eylemiyle, varsayılan kapalı; hesap tercihi ayrı ve kalıcı, red görev işlemini engellemez |
| AC-EV-28.4 | UID/ev değişiminde eski bekleyen/teslim edilen içerik temizlenir; eski async plan yeni scope'a geçemez |
| AC-EV-28.5 | Zil ayarı durum/sayı/hata/OS ayarları ve dürüst yerel sınırı gösterir; küçük ekranda kullanılabilir |
| AC-EV-28.6 | Hedefli test/native kanıtı ile gerçek cihaz kabulü ayrılır, 15+15 sayısı şişirilmez |

Yerel kapsam: uygulama kapalıyken önceden kurulan alarm OS tarafından gösterilebilir; başka cihaz değişikliği ancak bu cihaz eşitlenince işlenir. Push/FCM/APNs, K-10-02/03 fatura/uzak olay ve bulut tercihleri tamamlanmış değildir. İlk dilimde görev başına aç/kapat yoktur; hesap tercihi tüm uygun görevlere uygulanır. Bildirime basınca uygulama açılır; otomatik kayıt detayına yönlendirme bu dilimde yoktur.

Apple referansı: [yerel plan ve iptal](https://developer.apple.com/documentation/usernotifications/scheduling-a-notification-locally-from-your-app), [bağlam içinde izin](https://developer.apple.com/documentation/usernotifications/asking-permission-to-use-notifications). [Gerçek sonuç](../../../dogrulama/DEV-030.md).

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Cihazda görev hatırlatmaları.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-28.1, P-EV-28.2, P-EV-28.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-28.1, AC-EV-28.2, AC-EV-28.3, AC-EV-28.4, AC-EV-28.5, AC-EV-28.6. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-030](../../../dogrulama/DEV-030.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-19 ve EV-23 görevlerinden yalnız uygun gelecek alarmlarını planla. EV-31 ile faturalar dahil en yakın 60 isteği koru.

**Bağlam** · K-10-03 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-030](../../kayitlar/DEV-030-gorev-hatirlatmalari.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-28.1 | [task_reminder_plan.dart](../../../../lib/features/reminders/domain/task_reminder_plan.dart) |
| P-EV-28.2 | [native_reminder_repository.dart](../../../../lib/features/reminders/data/native_reminder_repository.dart), [task_reminder_view_model.dart](../../../../lib/features/reminders/application/task_reminder_view_model.dart) |
| P-EV-28.3 | [task_reminders_test.dart](../../../../test/task_reminders_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-030](../../../dogrulama/DEV-030.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Tarihsiz veya bitmiş görev için bildirim üretme. İzin reddi görev kaydını engellemesin.


<a id="ev-34"></a>

<!-- Önceki kaynak: docs/prompts/34-gorev-ayrintisi-gecmis.md -->

# EV-34 — Görev ayrıntısı ve gerçek gerçekleşme geçmişi

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

23 Aralık 2026 · v1.1 · İlk sözleşme v1.0 koddan önce, state-marker v1.1 ilgili değişiklikten önce, DEV-036. DR-02/03/04/05/06/07/08 ve UR-04/05/12; AGENTS, KALAN-PLAN Faz 1, öğretmen PDD örneği ve PROTOTIP-REFERANSI görev ayrıntısı/tamamlama akışı esas. Kart/Blaze/fiş ve sonraki modüller kapsam dışı.

### P-EV-34.1 — Gerçekleşme domain ve veri sözleşmesi
`taskCompletions/{event}` immutable tamamlanma snapshot'ı; kimlik `taskId_revision`, görev ID/başlık/sorumlu/üstlenen/gerçek yapan/ad/tarih/tekrar/sıra, server completedAt, nullable undoneAt/undoneBy, createdRevision/revision. Yeni tamamlanan task optional completionId taşır. Geri alma aynı event'i yalnız undo alanlarıyla işaretler; tekrar tamamlama farklı revision ile yeni event. Görev fiziksel silinse de event silinmez. Legacy task'ta pointer yoksa gerçek mevcut metadata ayrı gösterilir, geçmiş uydurulmaz. Kişisel JSON şeması değişmez. AC-EV-34.1/2.

### P-EV-34.2 — Backend atomiklik ve yetki
Mevcut tasks/_state revision batch mekanizması korunur. Repository değişen görev için history yazılarını aynı batch'e ekler; shopping default hook no-op. Tamamlama yeni event ve task pointer olmadan kabul edilmez. History create yalnız aynı geçişin gerçek actor/server zamanı/önceki snapshot ile; undo yalnız bağlı task aynı revision'da geri alınırsa. History silme/serbest düzenleme/uydurma actor/tarih yasak; güncel ev verified üyeliği read/write kapısı. Eski client yeni tamamlamayı geçmişsiz yazamaz; legacy undo desteklenir. AC-EV-34.3/4/5.

### P-EV-34.3 — History repository ve ViewModel
TaskHistoryRepository capability portu; Firestore adaptörü taskId eşitlik sorgusunda o görevin tüm olaylarını, ev geçmişi girişinde son 100 olayı sunar. Sıralama domain/VM'de; genel listede sınır açık. Cache/pending metadata başarıdan ayrılır, pending server tarih bilinmiyorsa etiketlenir. Bozuk history hata verir, boş/başarı gibi gösterilmez. TaskDetailViewModel görev+history durumunu bağlar; dispose ve UID/home değişimi eski veriyi gizler. AC-EV-34.6/7.

### P-EV-34.4 — İşlevli ayrı detay ekranı
Mevcut hızlı tamamla/undo korunur; kartta Ayrıntılar ve ortak alanda Görev geçmişi girişi. Detayda gerçek sorumlu/üstlenen/yapan, tarih/tekrar/sıra, mevcut görev eylemleri, history ve eksik legacy geçmiş açıklaması. Silme onaylı, history kalır; silinen görevin olaylarından detay tekrar açılır. Kişiselde yalnız gerçek mevcut yerel metadata; backend geçmişi varmış gibi gösterilmez. Loading/error/empty/bulunamadı/iptal/pending, 320/2x ve isCurrent guard. AC-EV-34.8/9.

### P-EV-34.5 — Katman ve geriye uyum testleri
Domain/wire plan, codec legacy/pending/bozuk kayıt, VM scope/dispose/stream hata ve widget eylem/320-2x testleri. Backend gerçek complete/undo/recomplete/delete/tekrar/sıra/yarış, eksik/forged history, ilgisiz ev/ayrılmış/unverified/guest, immutable snapshot ve stale/duplicate doğrudan test. Eski görev güvenlik fixture'ları yeni atomik wire'a açık helper ile uyarlanır; history eksikliği testleri ham REST kullanır. Görev yazısı/rules ortak altyapıyı etkilediğinden ilgili görev/backend regresyonu ve paylaşılan repository'nin shopping testleri gerekir; değişmeyen finans tam paketi rutin tekrar yok. AC-EV-34.10.

### P-EV-34.6 — Modül sonu gerçek kanıt ve kabul
Analiz, normal imzalı iOS/Keychain, kaldırmadan güncelleme, kişisel dosya hash koruma; yalnız Flutter rules yayını ve gerçek sonuç doğrulanınca 8 yapı/12 ekran envanteri. Modül/şema/yetki/ekran/PDD/kabul belgeleri birlikte güncellenir. Tek Ali yönetici/Saner-Mert üye manuel paketi ver ve kullanıcı sonucunu bekle; sonraki modüle geçme. Çalıştırılmayan manuel/OS testi bekler. AC-EV-34.10.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-34.1 | Gerçek yapan ile sorumlu/üstlenen snapshot ayrılır; geçersiz veri reddedilir |
| AC-EV-34.2 | Legacy pointer yokken uydurma history yok; kişisel JSON ve gerçek kayıtlar korunur |
| AC-EV-34.3 | Yeni complete task+history+revision atomik; eksik veya sahte snapshot ret |
| AC-EV-34.4 | Undo aynı history'yi işaretler, re-complete yeni event; stale/duplicate/yarış çoğaltmaz |
| AC-EV-34.5 | History keyfi update/delete ve yetkisiz ev erişimi ret; task silme geçmişi silmez |
| AC-EV-34.6 | Liste/pending/cache/hata doğru; bozuk geçmiş boş sayılmaz |
| AC-EV-34.7 | UID/ev kaybı ve dispose sonrası eski detay/history görünmez veya yazılmaz |
| AC-EV-34.8 | Ayrı route mevcut eylemler ve geçmişle çalışır; silinen görev geçmişten açılır |
| AC-EV-34.9 | İptal veri yazmaz; 320/2x ve hata/empty/legacy durumları kullanılabilir |
| AC-EV-34.10 | Hedefli gerçek test/rules/native/veri/belge kanıtı; tek manuel paket; sonraki modül yok |

Çıktı sınırı: tasks domain/data/application/presentation, generic repository hook, ilgili rules/test/tool ve teslim belgeleri. Finans/üyelik politikası, yeni ücretli servis, commit/push veya gerçek kullanıcı verisi silme kapsam dışı. [Gerçek görev](../../kayitlar/DEV-036-gorev-ayrintisi-gecmis.md), [sonuç](../../../dogrulama/DEV-036.md).

## v1.1 — Atomik state marker, ilgili değişiklikten önce
Dönüşümlü görev değerlendirme bütçesi için tasks/_state optional historyTaskId taşır. Yeni complete veya pointer'lı undo işleminde bu marker ilgili task olmalı; state belgesinin kendi allow kontrolü task+history'nin aynı revision/server actor/time bağını doğrular. Böylece pahalı kontrol her task ifadesine eklenmez. History create/update kendi immutable snapshot/yetki kontrolünü korur. Bir batch en çok bir complete/undo geçişi taşır (mevcut toggle API'si zaten tek görev); tekrar child/undo child silme aynı batch'te kalır. Bulk onarım yalnız açık görevleri düzenler ve marker gerektirmez. Eski iki alanlı state okunur; shopping state değişmez. Marker teknik metadatadır, yeni yapı sayılmaz. Fixture helper current wire'a marker ekler; ham eksik/forged marker testleri zorunlu.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Görev ayrıntısı ve gerçek gerçekleşme geçmişi.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-34.1, P-EV-34.2, P-EV-34.3, P-EV-34.4, P-EV-34.5, P-EV-34.6. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-34.1, AC-EV-34.2, AC-EV-34.3, AC-EV-34.4, AC-EV-34.5, AC-EV-34.6, AC-EV-34.7, AC-EV-34.8, AC-EV-34.9, AC-EV-34.10. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-036](../../../dogrulama/DEV-036.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-21 ve EV-23 üzerine gerçekleşme kaydını görevle atomik yaz. Silinen görev için geçmiş korunur ve eylemler kapanır.

**Bağlam** · K-04-02 · K-04-04 · K-05-04 · K-05-06 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-036](../../kayitlar/DEV-036-gorev-ayrintisi-gecmis.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-34.1 | [task_completion.dart](../../../../lib/features/tasks/domain/task_completion.dart) |
| P-EV-34.2 | [firestore.rules 792](../../../../firebase/firestore.rules#L792) |
| P-EV-34.3 | [task_history_repository.dart](../../../../lib/features/tasks/domain/task_history_repository.dart), [task_detail_view_model.dart](../../../../lib/features/tasks/application/task_detail_view_model.dart) |
| P-EV-34.4 | [task_detail_page.dart](../../../../lib/features/tasks/presentation/task_detail_page.dart) |
| P-EV-34.5 | [task_history_detail_test.dart](../../../../test/task_history_detail_test.dart), [task_history_repository_test.dart](../../../../test/task_history_repository_test.dart) |
| P-EV-34.6 | [check_task_history_rules.py](../../../../tool/check_task_history_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-036](../../../dogrulama/DEV-036.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Görev silindiğinde gerçekleşme geçmişini silme. Geri almada yapan kişinin kimliğini değiştirme.


<a id="ev-35"></a>

<!-- Önceki kaynak: docs/prompts/35-gorev-gercek-istek-duzeltmesi.md -->

# EV-35 — Görev tamamlama gerçek istek düzeltmesi

23 Aralık 2026 · v1.0 · DEV-037; düzeltme kodundan önce. EV-34, UR-05, DR-03/04/07/08, AGENTS ve öğretmen PDD sözleşmesi geçerli. Yeni modül/ekran/yapı yok; gerçek veri silinmez.

### P-EV-35.1 — Birleşik istek ve neden
Mert'in Ali sorumlu dönüşümlü görevi tamamlamasını gerçek TaskRules → FirestoreTaskRepository.save → batch çıktısı ile demo backend üzerinde üret. Fixture helper isteğe pointer/history eklemesin. Eski tamamlanmış kayıtların bulunduğu listeyi ve profil adını dahil et. Geçmiş görünmesi aktif görevin varlığını kanıtlamaz; canlı kayıt okunamazsa belirsizliği açık bırak. AC-EV-35.1.

### P-EV-35.2 — Dar düzeltme ve koruma
Yalnız yeniden üretilebilen nedeni düzelt. Sorumlu/üstlenen/gerçek yapan ayrımı, atomik history, tekrar/sıra, legacy ve yetki korunsun. Geri alma ve yeniden tamamlama aynı birleşik yoldan doğrulansın. Reddedilen işlem veri kaybı veya başarı gibi sunulmasın. AC-EV-35.2/3.

### P-EV-35.3 — Kanıt ve teslim
Etkilenen hedefli Flutter/backend testleri ve analiz; rules değişirse ilgili görev/yetki regresyonu, yayın ve normal imzalı veri koruyan iOS güncellemesi. Gerçek sonuç tek DEV kaydında; kullanıcıya küçük tekrar paketi, sonraki modül yok. AC-EV-35.4.

| Kabul | Ölçülebilir koşul |
|---|---|
| AC-EV-35.1 | Gerçek adaptörün tam batch'i helper ile değiştirilmeden demo backend'de denenir; önceki boşluk açık |
| AC-EV-35.2 | Mert Ali'nin sıralı görevini tamamlar; sonraki sıra ve gerçek yapan/history doğru; undo/recomplete atomik |
| AC-EV-35.3 | Legacy/ilgisiz kayıt ve yetki korunur; sahte/eksik history ve stale ret sürer |
| AC-EV-35.4 | Gerçek test/analiz/native/yayın durumu, veri koruma ve belirsiz aktif görev durumu dürüst kaydedilir |

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Görev tamamlama gerçek istek düzeltmesi.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-35.1, P-EV-35.2, P-EV-35.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-35.1, AC-EV-35.2, AC-EV-35.3, AC-EV-35.4. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-037](../../../dogrulama/DEV-037.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-34 sonrasında gerçek adaptörün ürettiği paketi denetle. Eski kayıtta eksik geçmişi uydurma.

**Bağlam** · K-05-06 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-037](../../kayitlar/DEV-037-gorev-gercek-istek-duzeltmesi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-35.1 | [task_wire_backend_test.dart](../../../../test/task_wire_backend_test.dart) |
| P-EV-35.2 | [firestore_task_repository.dart](../../../../lib/features/tasks/data/firestore_task_repository.dart), [firestore.rules 823](../../../../firebase/firestore.rules#L823) |
| P-EV-35.3 | [task_history_repository_test.dart](../../../../test/task_history_repository_test.dart), [check_task_history_rules.py](../../../../tool/check_task_history_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-037](../../../dogrulama/DEV-037.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Eksik geçmiş yazısını başarılı sayma. Geçmişsiz eski göreve sahte gerçekleşme oluşturma.
