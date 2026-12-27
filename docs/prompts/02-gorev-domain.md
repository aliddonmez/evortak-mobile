# EV-02 — Görev modeli, tekrar ve dönüşüm

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Mevcut kod/kayıttan geriye dönük uzlaştırıldı; bu metinlerin geçmişte çalıştırıldığı iddia edilmez.

Gerçek geçmiş: DEV-001, DEV-003. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Görev modeli, tekrar ve dönüşüm için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **UR-04, UR-05; K-04-02/03, K-05-01/02/03**. [Ortak bağlam](BAGLAM.md), [mimari](../teslim-belgeleri/03-teknik-mimari.md), [veri](../teslim-belgeleri/04-veri-modeli.md), [yetki](../teslim-belgeleri/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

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
| AC-EV-02.6 | 1 Aralık 09:30 günlük iş 17 Aralık 10:00 tamamlanırsa sonraki tarih 18 Aralık 09:30; yıl sınırında haftalık takvim ve eşit an ileri adımı korunur. | [Tekil kanıt eşleştirmesi](../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-02.7 | Sonraki kaydı silmek önceki nextTaskId/tekrar bağını keser; geri alma kendiliğinden yeni tekrar üretmez. | [Tekil kanıt eşleştirmesi](../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-02.8 | Tekrarlı/eksik/aktif olmayan üyeli veya assignedTo ile tutarsız sıra reddedilir. | [Tekil kanıt eşleştirmesi](../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-02.9 | Üstlenme sorumlu/sırayı korur; başkası bırakamaz; kişisel görevi üstlenme reddedilir. | [Tekil kanıt eşleştirmesi](../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-02.10 | HomeTask/TaskTiming ve ShoppingItem alanları 04 sözlüğüyle eşleşir; mevcut dosya okuması kimlik, trim başlık ve repetition değerini korur. Tam alan round-trip ayrı kontrol kapsamıdır. | [Tekil kanıt eşleştirmesi](../teslim-belgeleri/08-izlenebilirlik.md) |

## Kapsam dışı

Çok cihaz atomik tamamlama, ortak görev ekranları ve sunucu üyelik doğrulaması.

## Çıktılar

- [lib/features/tasks/domain/home_task.dart](../../lib/features/tasks/domain/home_task.dart)
- [lib/features/tasks/domain/task_rules.dart](../../lib/features/tasks/domain/task_rules.dart)
- [lib/features/tasks/application/task_view_model.dart](../../lib/features/tasks/application/task_view_model.dart)

- [lib/features/shopping/domain/shopping_item.dart](../../lib/features/shopping/domain/shopping_item.dart)
- [test/task_rules_test.dart](../../test/task_rules_test.dart)
- [test/view_models_test.dart](../../test/view_models_test.dart)
- [test/local_repository_test.dart](../../test/local_repository_test.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../teslim-belgeleri/08-izlenebilirlik.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi. Bu metinler geriye dönük hazırlanmıştır; gerçek eski DEV kayıtlarının yerine geçmez.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

EV-00 sonrasında saf görev ve ürün modellerini kur. Gecikmiş tekrarda planlanan saati koru ve tek sonraki kayıt oluştur.

**Bağlam** · K-05-02 · K-05-03 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-001](kayitlar/DEV-001-flutter-ilk-aktarim.md) · [DEV-013](kayitlar/DEV-013-flutter-pdd-tam-denetim.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-02.1 | [home_task.dart](../../lib/features/tasks/domain/home_task.dart) |
| P-EV-02.2 | [task_rules.dart](../../lib/features/tasks/domain/task_rules.dart) |
| P-EV-02.3 | [task_rules.dart](../../lib/features/tasks/domain/task_rules.dart) |
| P-EV-02.4 | [shopping_item.dart](../../lib/features/shopping/domain/shopping_item.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-001](../dogrulama/DEV-001.md) · [DEV-013](../dogrulama/DEV-013.md)
