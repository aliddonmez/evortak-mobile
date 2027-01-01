# Masraflar, finans ve belgeler

<a id="ev-29"></a>

<!-- Önceki kaynak: docs/prompts/29-masraf-paylastirma.md -->

# EV-29 — Masraf paylaştırma önizlemesi

22 Aralık 2026 · v1.0 · Koddan önce, asistan. UR-07/K-07-01/02/05 hesaplama alt kapsamı, DR-06. Öğretmen küçük prompt/AC ve MVVM korunur. Swift envanterinde finans uygulaması yok; HTML prototipinin tam kuruş/eşit-özel pay yaklaşımı ürün referansıdır. AK-08 artan kuruş kararı kullanıcıya soruldu ve gösterilen katılımcı sırasına göre dağıtım açıkça onaylandı. Ödeme/borç yetkisi varsayılmaz.

### P-EV-29.1 — Kesin para ve saf paylaşım
TRY kuruşu int olarak sakla; double ile parse/hesaplama yapma. Virgül veya nokta ile en fazla iki ondalık, dış boşluk trim; binlik ayırıcı/işaret/üs/NaN/sonsuz veya üçüncü ondalık reddedilsin, sessiz yuvarlama olmasın. Teknik güvenli tamsayı sınırı 2^53−1 kuruş; işlem sırasında taşmayı kontrol et. Toplam >0, katılımcılar tekil/dolu. Eşitte bölüm+kalan ilk gösterilen katılımcılara birer kuruş; özelde sıfır pay mümkün, negatif/eksik/fazla/ilgisiz pay ret. Çıktı immutable; aynı girdi aynı sonuç ve toplam tam. AC-EV-29.1/2/3.

### P-EV-29.2 — Gerçek üyelerle çalışan önizleme
Evim'den ayrı Masraf paylaşımı sayfası aç. Mevcut ev sırasındaki gerçek üyeler ilk açılışta seçili; seçim daralınca kalanların ekrandaki sırası korunur. Toplam, eşit/özel, katılımcı seçimi, özel pay alanları ve Hesapla. Önizleme her kişinin payı, toplam ve katılımcı sırasına göre kalan kuruş açıklaması verir. Alan değişimi eski sonucu temizler. Yeni katılan kişi açık forma kendiliğinden eklenmez; çıkarılan kişi seçilemez. Üyelik/sıra/ad değişimi sonucu geçersiz kılar. Ev/UID kaybında eski sonuç ve kişiler gizlenir; mevcut navigator UID sınırı korunur. İptal/geri hiçbir kayıt/borç oluşturmaz. UI iş kuralını tekrar hesaplamaz. AC-EV-29.4/5.

### P-EV-29.3 — Hedefli kanıt, dürüst sınır
Saf para/dağılım, VM üyelik/invalidasyon, widget gerçek giriş/özel toplam ret/geri/320-2x ve ilgili Evim giriş testi. Analiz+önbellekli normal imzalı iOS/veri koruma; değişmeyen tüm uygulama/backend suite tekrar yok. Source→test/gerçek manuel sınırını tek DEV sonuçta tut. AC-EV-29.6.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-29.1 | Para girişi tam kuruş, bozuk/belirsiz/taşan girdi ret; sessiz yuvarlama yok |
| AC-EV-29.2 | 100 TL Ali/Saner/Mert sırasında 33,34/33,33/33,33; sıra/kalan/toplam ve küçük kuruşlar doğru |
| AC-EV-29.3 | 900 TL için 500/200/200 geçer; eksik/fazla/negatif/ilgisiz pay ret, sıfır pay geçerli |
| AC-EV-29.4 | Gerçek ev üyeleri ve gösterilen sıra; katılma/ayrılma/scope değişimi eski sonucu taşımaz |
| AC-EV-29.5 | Alan değişimi sonucu temizler, hata formu korur; geri/iptal yazmaz; 320/2x kullanılabilir |
| AC-EV-29.6 | Hedefli otomatik/native/veri ve manuel kabul ayrı; finans/ödev bitmiş sayılmaz |

Bu dilim hesaplama önizlemesidir; gider/borç/ödeme kalıcı kaydı oluşturmaz. Bu sınır sayfada açık görünür. Yeni repository/Firestore koleksiyonu ve rules yayını gerekmiyor. Sonraki dilimde gerçek gider+payların atomik backend, sahiplik/idempotency ve finanslı ayrılma kapıları birlikte tasarlanacak; fatura/aylık tekrar, ödeme bildirimi/onayı, düzeltme/silme AK-04/06/08/09 kalan kararları açık. Önizleme K-07-03/04/06 veya 15 online yapı şartını karşılamaz. [Gerçek görev](../../kayitlar/DEV-031-masraf-paylastirma.md), [sonuç](../../../dogrulama/DEV-031.md).

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Masraf paylaştırma önizlemesi.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-29.1, P-EV-29.2, P-EV-29.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-29.1, AC-EV-29.2, AC-EV-29.3, AC-EV-29.4, AC-EV-29.5, AC-EV-29.6. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-031](../../../dogrulama/DEV-031.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-16 üyeleriyle 100 TL üçe bölündüğünde 33,34 + 33,33 + 33,33 TL göster. Önizleme borç yazmaz.

**Bağlam** · K-07-01 · K-07-02 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-031](../../kayitlar/DEV-031-masraf-paylastirma.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-29.1 | [expense_split.dart](../../../../lib/features/expenses/domain/expense_split.dart) |
| P-EV-29.2 | [expense_planner_page.dart](../../../../lib/features/expenses/presentation/expense_planner_page.dart), [expense_planner_view_model.dart](../../../../lib/features/expenses/application/expense_planner_view_model.dart) |
| P-EV-29.3 | [expense_planner_test.dart](../../../../test/expense_planner_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-031](../../../dogrulama/DEV-031.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Önizlemede borç oluşturma. Paylar kuruş toplamını tutturmazsa dağılımı kabul etme.


<a id="ev-31"></a>

<!-- Önceki kaynak: docs/prompts/31-masraflar-tam-modul.md -->

# EV-31 — Masraflar tam modül sözleşmesi

22 Aralık 2026 · v1.2 · İlk çekirdek kodundan önce v1.0; tam implementasyondan önce v1.1, asistan. Kullanıcı gider/fiş/fatura/pay/ödeme modülünün tamamını ve sonunda ayrıntılı test istedi; yeni manuel kabul sona bırakılır. UR-07/08/09/10/11/12 ilgili alt kapsamları, EV-29 kesin kuruş/katılımcı sırası, EV-30 gezinme, öğretmen PDD/MVVM/merkezi veri/yetki/gerçek kanıt şartları korunur. Swift finans implementasyonu yok; HTML son onaylı ödeme render'ı ürün referansı.

## Güncel karar kapısı
Kullanıcı ilk iki finans politikasını onayladı; üçüncü kararla kart/Blaze açılmadan Spark korunuyor, fiş yükleme bu sürümde erteleniyor. Önceki v1.0 önerileri aşağıdaki v1.1/v1.2 sözleşmesiyle kesinleşti. AC-31.10 açık kullanıcı ertelemesidir; geçti sayılmaz.

### P-EV-31.1 — Ödeme ve bakiye çekirdeği
Tam kuruş tutarları ve immutable durumlarla kalan/pay rezervi, borçlu bildirimi, alacaklı onay/ret, gönderen geri çekme, karşılıklı onaylı ödeme geri alma. Bekleyen bakiye düşürmez, rezerv kadar yeni bildirim sınırı; kararı yalnız doğru taraf verir. Tekrar işlenen aynı karar ikinci kez bakiye değiştirmez; stale/yanlış nesne/ilgisiz aktör ret. Negatif/fazla tutar veya tutarsız başlangıç kaydı boş/başarılı sayılmaz. AC-EV-31.1/2/3/4.

### P-EV-31.2 — Onaylı yaşam döngüsü ve fatura
Karar kapısı çözüldüğünde ödeyen/oluşturan/kategori/tarih/katılımcı snapshot'ı, ödenmemiş faturada sıfır üye borcu, kuruma ödeme sonrası kişi payları. Düzenleme/iptal ve onaylı geçmiş kuralları; aylık dönem tekilliği, tutarsız ay sonu ve boş yeni tutar. AC-EV-31.5/6.

### P-EV-31.3 — Atomik gerçek backend
Finans yazıları online transaction; ev/UID/current üyelik, expense/payment revision ve idempotency birlikte doğrulanır. Ödeme tek kabul, iki paralel rezerv toplamı kalan borcu aşamaz. Backend doğrudan sahte tutar/aktör/üyelik/çapraz ev/stale talepleri reddeder; UI gizlemesi yetki sayılmaz. Para aggregate ve ayrılma kapıları aynı atomik sözleşmeye bağlanır; eski görev/alışveriş akışları korunur. Kararlar/şema/rules doğrudan test edilmeden üretim açılmaz. AC-EV-31.7/8.

### P-EV-31.4 — Ekran ve kalıcılık
Masraflar listesi, gider ekle/detay/düzenle, kişi kalan payı, ödeme bildirimi/onay/ret/geri çekme, geçmiş ve düzeltme, dönem hazırlama. Loading/error/empty/iptal/UID/ev/departure/offline/double-tap ve 320/2x; backend kabulü olmadan tamamlandı gösterme. AC-EV-31.9.

### P-EV-31.5 — Fiş ve bildirim
AK-10 çözülünce fiş dosya tür/boyut/kota/owner ve gerçek yükleme/okuma/silme; başarısız yükleme ana gideri bozmaz, silme ayrı açık onaydır. Ücretli hizmet ve Cloud Storage engeli ayrı raporlanır. Fatura yerel hatırlatması yalnız ilgili ödeyen ve uygun tarih için; ödenince kaldırılır, push denmez. AC-EV-31.10/11.

### P-EV-31.6 — Modül sonu ayrıntılı kanıt
Tam finans domain/VM/repository/widget, doğrudan backend ret/atomiklik/idempotency/eşzamanlılık, üyelik/ev kapıları, var olan hesap/görev/alışveriş etkileri, normal iOS/Keychain/veri ve belge bağlantısı. Kapsam büyüdüğü için modül sonu geniş regresyon yapılacak; geliştirme içinde gerekli hedefli kontroller atlanmaz. Eksik/engel/gerçek cihaz kabulü ayrı. AC-EV-31.12.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-31.1 | Kalan 200, bekleyen 100 iken bakiye 200, yeni bildirilebilir 100; fazla/negatif tutar ret |
| AC-EV-31.2 | Yalnız borçlu bildirir/geri çeker, yalnız alacaklı onaylar/reddeder; ilgisiz aktör ret |
| AC-EV-31.3 | Onay bir kez bakiye düşürür; stale/ret/withdrawn ödeme sonradan onaylanamaz |
| AC-EV-31.4 | Onaylı ödeme geri alma isteğini karşı taraf kabul edince eski bakiye döner; ret değiştirmez |
| AC-EV-31.5 | Ödenmemiş fatura borç değildir; kuruma ödeme ve üyeler arası ödeme ayrıdır; güncel katılım snapshot'ı |
| AC-EV-31.6 | Onaylı düzenle/iptal kuralları ve tekil tutarı boş aylık dönem; eski tutardan otomatik borç yok |
| AC-EV-31.7 | Online atomik backend, doğru aktör/UID/ev/revision; duplicate ve yarış tek sonuç |
| AC-EV-31.8 | Onaylı açık borç/alacak/bekleyen işlem ayrılma kapısı backend'de; diğer ortak özellikler korunur |
| AC-EV-31.9 | Gerçek çalışan ekranlar, hata/iptal/offline/scope/320-2x; yapılmayan CRUD bitmiş sayılmaz |
| AC-EV-31.10 | Gerçek fiş aktarımı/owner silme/kota ve ana kayıt koruma; plan engeli açık |
| AC-EV-31.11 | Yalnız ödeyen fatura yerel alarmı; ödeme/tarih/hesap değişince doğru iptal/güncelleme |
| AC-EV-31.12 | Modül sonunda ayrıntılı gerçek test/native/veri/belge kanıtı ve kalan manuel engeller ayrı |

Bu tam sözleşme planlanan kapsamdır; 12 AC'nin tamamı uygulanmış/test edilmiş değildir. [Gerçek görev](../../kayitlar/DEV-033-masraflar-tam-modul.md), [gerçek durum](../../../dogrulama/DEV-033.md).


## v1.1 — Kullanıcı kararları ve uygulama sözleşmesi
Kullanıcı AK-04/06/08/09/12 önerilerini onayladı; kart/Blaze yok, fiş canlı yükleme ertelendi. AC-31.10 bu teslimde açık kullanıcı ertelemesidir, tamamlanmış yükleme sayılmaz. Kalan gider/fatura/ödeme/aylık hazırlama/yerel alarm/ayrılma tam kapsamla sürer. Kuruma ödendi kaydını yalnız ödeyen doğrular; başka ödeyen seçilen yeni gider ödenmemiş başlar. Onaylı ödeme düzeltmesi karşılıklı geri alma ve sonra yeni doğru bildirimdir; geçmiş fiziksel silinmez. Düzenleme/iptal için onaylı tutar, bekleyen ödeme ve geri alma sıfır olmalı. Ayrılma/çıkarma kişinin kendi açık borç/alacak/bekleyen düzeltmesinde, ev kapatma evin bütün açık finansında ret. Ödenmemiş faturada borç yok; katılımcı ayrılırsa ödeme öncesi oluşturucu güncel kişilerle düzenlemeli.

Gerçek veri: households/<ev>/expenses/<id> immutable pay/kişi snapshot'ı ve kendi ödeme/işlem geçmişini tutar; finance/state transaction revision ve UID açık gider sayacı güvenlik metadatasıdır, bağımsız iş varlığı sayılmaz. Yeni üyeye eski pay otomatik eklenmez. v1.1 ilk teknik taslağı gider başına 6 katılımcı (ev kapasitesi değildir), 500 ödeme kaydı/1000 işlem geçmişi; büyük evde katılımcı seçimiyle açık sınır gösterilir. Kuruş toplamı backend'de sıralı kümülatif payla doğrulanır. Ödeme değişimi tek payment map anahtarı ve ilgili approved/pending/reversing bakiyeleriyle sınırlandırılır; transaction expense+finance state atomik, işlem kimliği tekrar yazılmaz. Gider iptali tombstone ve tarihçe bırakır. Backend yetkileri yeni rules doğrudan olumsuz/yarış testleri olmadan açılmaz.

Tarih: vade Türkiye gün/ay/yıl, yerel alarm 10:00 Türkiye (UTC+03), bir gün önce ve vade günü yalnız ödeyen. Aylık hazırlama açık eylem; aynı series/yıl/ay deterministik belgeyle tek yeni dönem, tutarı boş ve ödenmemiş. Ay sonu clamp, asıl gün korunur. Fotoğraf bu teslim dışında; sahte fiş/yükleme düğmesi yok.

v1.1 tarihsel teknik taslak (v1.2 ile aşıldı): Firestore işlem değerlendirme bütçesi nedeniyle bu sürümde bir giderin katılımcı sayısı 6 ile sınırlıdır; ev kapasitesi sınırı değildir. 7 kişi seçimi açık hata verir, sessiz kişi atma yapılmaz. En üst sınır backend testiyle ayrıca doğrulanacak.

## v1.2 — İşlem bütçesi için atomik doğrulama satırları
Tek uzun rules ifadesi yerine financeChecks/<expenseID>_<index> güvenlik satırları kullanılır. Her satır aynı işlemde önceki satırı ve giderin son işlem kimliğini doğrular; gider son satırı gerektirir. Böylece bütün paylar ve eski/yeni UID kilit farkları doğrulanmadan gider tek başına yazılamaz. Satırlar bağımsız iş tablosu veya 15 yapı sayısına eklenmez; aynı giderin indeksleri yeniden kullanılır. Oluştur/düzenle/iptal/kuruma ödendi geçişinde max(eski,yeni katılımcı sayısı) satır, ödeme geçişinde yalnız ilgili borçlu+alacaklı sayaç kontrolü. Finans guard state sadece bu doğrulanmış UID'lerin değişmesine izin verir. Bu tasarım 12 kişilik gideri hedefler; üst sınır doğrudan backend testiyle doğrulanmadan etkin sınır büyütülmez.

Son uygulama: 12 katılımcı üst sınırı doğrudan emülatörde doğrulandı; önceki 6 kişilik teknik taslak bu v1.2 ile aşılmıştır. Her geçişte -2 yaşam döngüsü kanıtı, ödeme geçişinde ayrıca -1 ödeme kanıtı vardır. [Gerçek modül sözleşmesi](../../../modules/masraflar.md) ve [sonuç](../../../dogrulama/DEV-033.md).

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Masraflar tam modül sözleşmesi.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-31.1, P-EV-31.2, P-EV-31.3, P-EV-31.4, P-EV-31.5, P-EV-31.6. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-31.1, AC-EV-31.2, AC-EV-31.3, AC-EV-31.4, AC-EV-31.5, AC-EV-31.6, AC-EV-31.7, AC-EV-31.8, AC-EV-31.9, AC-EV-31.10, AC-EV-31.11, AC-EV-31.12. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-033](../../../dogrulama/DEV-033.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-28 ve EV-29 sonrası kurum ödemesi ile üyeler arası ödemeyi ayır. Yeni ödeme kaynağı EV-39, ekler EV-45…48 kapsamındadır.

**Bağlam** · K-07-03 · K-07-04 · K-07-05 · K-07-06 · K-08-01 · K-08-02 · K-08-03 · K-08-04 · K-08-05 · K-08-06 · K-10-03 · K-11-01 · K-12-04 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-033](../../kayitlar/DEV-033-masraflar-tam-modul.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-31.1 | [payment_ledger.dart](../../../../lib/features/expenses/domain/payment_ledger.dart) |
| P-EV-31.2 | [finance_engine.dart](../../../../lib/features/expenses/domain/finance_engine.dart), [finance_record.dart](../../../../lib/features/expenses/domain/finance_record.dart) |
| P-EV-31.3 | [firestore_finance_repository.dart](../../../../lib/features/expenses/data/firestore_finance_repository.dart), [firestore.rules 439](../../../../firebase/firestore.rules#L439) |
| P-EV-31.4 | [expenses_page.dart](../../../../lib/features/expenses/presentation/expenses_page.dart), [expense_editor.dart](../../../../lib/features/expenses/presentation/expense_editor.dart), [expense_detail_page.dart](../../../../lib/features/expenses/presentation/expense_detail_page.dart) |
| P-EV-31.5 | [bill_reminder_plan.dart](../../../../lib/features/expenses/domain/bill_reminder_plan.dart) |
| P-EV-31.6 | [finance_module_test.dart](../../../../test/finance_module_test.dart), [check_finance_rules.py](../../../../tool/check_finance_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-033](../../../dogrulama/DEV-033.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Bekleyen rezervi ödenmiş sayma. Borçlu kendi bildirimini onaylayamasın.


<a id="ev-33"></a>

<!-- Önceki kaynak: docs/prompts/33-finans-ayrilma-hata-bildirimi.md -->

# EV-33 — Finans nedeniyle reddedilen ev işlemini açık göster

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

22 Aralık 2026 · v1.0 · Koddan önce. Kullanıcı Masraflar manuel testinde borç varken ayrılma/çıkarma engelinin çalıştığını, ancak görünür hata çıkmadığını bildirdi. Test 12 açıklama istiyor; gerçek iki cihazlı 13 bekliyor. UR-11/K-11-01/03, DR-06/07/08; [finans sözleşmesi](../../../modules/masraflar.md), [kalan plan](../../../teslim-belgeleri/12-pdd-denetimi.md). Öğretmen PDD/MVVM/kanıt kuralları ve HTML'nin açık geri bildirim yaklaşımı korunur.

### P-EV-33.1 — İşlem hata sonucunu canlı okumadan ayır
HouseholdViewModel başarısız işlemin gerçek kullanıcı mesajını korusun; aynı evin arka plan snapshot'ı ekran error alanını temizlese de işlem açıklaması kaybolmasın. Yeni işlem başladığında eski sonuç taşınmasın. Mevcut bool başarı sözleşmesi/üyelik/borç ve Repository yetkileri değişmesin. AC-EV-33.1.

### P-EV-33.2 — Reddedilen ayrılma/çıkarma/kapatmaya görünür uyarı
Evim'de açık onaydan sonra başarısız ayrılma, üye çıkarma ve ev silmede Cupertino uyarısı gerçek hata mesajını göstersin. Sayfanın altındaki satıra kaydırmak gerekmesin; Tamam ile kapanabilsin. Vazgeç/başarı uyarı açmasın; geç hata kapalı sayfaya veya değişmiş hesap/ev kaynağına gösterilmesin. UI borç/yetki kuralını tekrar uygulamasın. AC-EV-33.2/3.

### P-EV-33.3 — Dar kanıt ve manuel sonucu kaydet
VM sonucu/arka plan güncellemesi, üç hata uyarısı, iptal/başarı, kapatılmış scope ve dar büyük metin için hedefli kontroller; mevcut ev yönetimi regresyonu ve analiz. Backend/para şeması değişmediği için tüm uygulama/finans rules paketi tekrar koşulmaz. Normal imzalı iOS güncelleme/veri koruma; test 12'nin zil→ayar, ödeyen, gelecek vade 10:00 ve planlanan alarm sayısını açıkla. 12 ve 13'ü geçti sayma. AC-EV-33.4.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-33.1 | Başarısız işlem bool=false, gerçek açıklama korunur; sonraki canlı okuma hata açıklamasını değiştirmez, yeni işlem eski açıklamayı temizler |
| AC-EV-33.2 | Ayrılma/çıkarma/silme retlerinde görünür kapatılabilir uyarı; mevcut üyelik/kayıtlar aynı |
| AC-EV-33.3 | Vazgeç/başarı uyarı açmaz, geç hata kapalı/eski scope'a taşınmaz; 320/2x kullanılabilir |
| AC-EV-33.4 | Hedefli gerçek test/analiz/native/belge kanıtı; alarm ve iki cihaz manuel kabulü açık |

Çıktılar: HouseholdViewModel, HouseholdPage, hedefli feedback testi ve DEV-035 kayıtları. Rules, finans domain/repository/veri şeması, alarm zamanlama, paketler ve çalışma sırası değişmez. [Gerçek görev](../../kayitlar/DEV-035-finans-ayrilma-hata-bildirimi.md) · [Sonuç](../../../dogrulama/DEV-035.md).

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Finans nedeniyle reddedilen ev işlemini açık göster.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-33.1, P-EV-33.2, P-EV-33.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-33.1, AC-EV-33.2, AC-EV-33.3, AC-EV-33.4. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-035](../../../dogrulama/DEV-035.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-16 ve EV-31 sonrasında borç nedeniyle reddedilen ayrılma görünür kalır. Liste yenilemesi işlem hatasını silmez.

**Bağlam** · K-11-01 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-035](../../kayitlar/DEV-035-finans-ayrilma-hata-bildirimi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-33.1 | [household_view_model.dart](../../../../lib/features/household/application/household_view_model.dart) |
| P-EV-33.2 | [household_page.dart](../../../../lib/features/household/presentation/household_page.dart) |
| P-EV-33.3 | [household_finance_feedback_test.dart](../../../../test/household_finance_feedback_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-035](../../../dogrulama/DEV-035.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Finans engelinde üyeliği silme. Başka eve geçildiyse önceki ret penceresini açma.


<a id="ev-39"></a>

<!-- Önceki kaynak: docs/prompts/39-finans-v2.md -->

# EV-39 — Kalan finans tek modül

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.
DEV-041 / v1.0 koddan önce. [Tam sürümlü sözleşme](../../../modules/finans-v2.md). Öğretmen şartları + AGENTS + KALAN-PLAN Faz 4–5; HTML yardımcı. Mevcut finans politikasını değiştirme. 11/14 başlangıç; kanıtla 14/14 hedef. Sonraki modül yok.

1. **P-EV-39.1 — V2 codec ve canonical domain:** V1/2 ayrımı, kayıpsız eski ID/para/history, canonical ödeme ve her karşılıklı istek ayrı kimlik, geçici hydrated aggregate. AC-39.1/2/3.
2. **P-EV-39.2 — Doğrulanmış göç:** immutable V1 archive + marker, sıralı cursor, exact payment/history adımı, resume/abort/restart/atomic active; eski istemci/yarım aktivasyon/rollback ret. AC-39.4/5/6/7.
3. **P-EV-39.3 — Canonical finans transaction:** ödeme/rezerv/onay/ret/withdraw ve request/accept/reject karşılıklı correction; gider proje/guard/canonical/notification atomik, yetki/stale/parallel koruması. AC-39.8/9/10.
4. **P-EV-39.4 — Bağımsız fatura şablonu:** eski seri/dönem ID, creator-only düzenle/durdur/devam; eski gider değişmez; yeni ay boş/borçsuz deterministik, ay sonu/ayrılan payer. AC-39.11/12.
5. **P-EV-39.5 — MVVM ve gerçek sorgu/UI:** ayrı port/codec, UID-home scope; şablon ve canonical taraf/durum geçmişi, loading/error/empty/cache/iptal/320-2x; migration progress/abort. Alarmın gerçek gidere bağlılığı. AC-39.13/14.
6. **P-EV-39.6 — Doğrudan sınır ve regresyon:** büyük history/500 ödeme, 12→12 farklı kişi, belge boyutu/write/access/expression limitleri; gerçek adapter, yetkisiz/yarış/eski şema; etkilenen ev/görev/alışveriş/alarm regresyonu. AC-39.15/16.
7. **P-EV-39.7 — Teslim ve kanıt:** kaynak-test izi, tüm değişen şema/yetki/karar ve gerçek envanter; normal imzalı veri koruyan sürüm, yalnız Flutter rules/indexler; tek manuel paket ve bekle. AC-39.17/18.

| Kabul | Ölçülebilir koşul |
|---|---|
| AC-EV-39.1 | Eski gider/ödeme/op/series/dönem kimlikleri aynı; V1 veri boş sayılmaz |
| AC-EV-39.2 | Active V2 ödeme tek canonical kaynaktır; giderde değiştirilebilir kopya yok |
| AC-EV-39.3 | Her eski gerçek request/decision, kendi doğru correction kaydına; olmayan history uydurulmaz |
| AC-EV-39.4 | Göç init/archive/lock ve cursor adımları rules kanıtlı, skip/forgery ret |
| AC-EV-39.5 | Yarım göç resume ve retry aynı sonucu verir; source guard/borç aynı |
| AC-EV-39.6 | Abort V1'i açar, restart doğru revision'dan; active eski snapshot'a dönemez |
| AC-EV-39.7 | Tamamlanmamış göç active olamaz, eski istemci active para yazamaz |
| AC-EV-39.8 | Mevcut kuruş/rezerv/taraf/onay/ret/withdraw/borç korumaları aynı |
| AC-EV-39.9 | Karşılıklı correction sadece taraf/karşı taraf, tek pending, ayrı ret/yeni istek, stale ret |
| AC-EV-39.10 | Canonical/gider/proof/guard/bildirim atomik; çift para/tekrar olay yok |
| AC-EV-39.11 | Şablon bağımsız CRUD yaşam döngüsü; eski gider düzenlenmez, yetkisiz ret |
| AC-EV-39.12 | Yeni ay boş/ödenmemiş ve tek ID; anchor/ay sonu/ayrılmış payer doğru |
| AC-EV-39.13 | Gerçek ev/taraf/durum sorgu ve kalıcı geçmiş; hesap/ev/late/iptal sınırı |
| AC-EV-39.14 | UI 320/2x; yalnız gerçek gider alarmı, mevcut cihaz/OS davranışı aynı |
| AC-EV-39.15 | 500 ödeme/1000 history ve 12→12 değişim emulator gerçek sınır kanıtlı |
| AC-EV-39.16 | Gerekli domain/VM/widget/adapter ve etkilenen geniş backend/alarm regresyonu geçer |
| AC-EV-39.17 | İmzalı veri koruyan sürüm, ücretsiz yalnız Flutter yayın; gerçek kanıt dosyası |
| AC-EV-39.18 | Tam iz/belgeler/gerçek envanter, tek manuel Ali/Saner/Mert paketi; sonraki modül yok |

## v1.1 — İfade bütçesi ayrımı (ilgili düzeltmeden önce)
Gerçek V2 writer testinde 1000 ifade bütçesi aşıldı. V1 ödeme doğrulaması kendi değişmeyen yolunda kalır; V2 proof ödeme geçişini doğrular, atomik canonical ödeme yazısı aynı gider/state çiftine bağlı iki fCounter kontrolünü taşır. Bu kontroller kaldırılmaz; ayrı yazı doğrulamasında aynı transaction için kanıtlanır. Böylece tek yazıdaki ifade bütçesi küçülür. P/AC sayıları değişmez; doğrudan limit testleri tekrar gerekir.

## v1.2 — Dönem düğmesinin tekrar anlamı (ilgili düzenlemeden önce)
Eski gider ayrıntısındaki Sonraki ayı hazırla, her çağrıda o giderin bir sonraki ayını hedefler; aynı eski giderden tekrar aynı dönem döner, yeni ay atlamaz. Bağımsız şablon kartı ise şablonun son hazırlanmış döneminden sonraki ayı açık kullanıcı eylemiyle açar. İkisi aynı deterministic gider kimliğini/tek canonical şablonu kullanır. UI yalnız V1 kayıtta eski kaydı hazırla eylemini gösterir; aktif V2'de boş yere göç teklif etmez. Ayrıntıdaki correction geçmişi ev geneli filtreleri yüzünden sessizce eksilmiş tam geçmiş gibi sunulmaz; tüm geçmişi yenile filtresini sıfırlar. P/AC sayısı değişmez.

v1.2 son sınır ayrıntısı (ilgili kontrol eklenmeden önce): yeni V2 gider yalnız boş paymentIDs ile doğar; var olmayan canonical kayda sahte bağlantı bırakılamaz. Düzeltme revision kesin int'tir. Bağımsız liste codec'i alan/taraf/status/tutar tiplerini doğrular; bozuk kayıt boş sayılmaz.

v1.2 eski istemci kapısı (ilgili kurala eklenmeden önce): bağımsız billTemplate oluştuğunda V1'in eski giderin monthly alanından dönem açması reddedilir. Böylece durdurulmuş veya düzenlenmiş canonical şablon eski istemciyle aşılmaz. Şablon oluşmamış eski seriler V1 uyumluluğunu korur; güncel istemci V2 prepare ile canonical şablonu kullanır. Gereken iki V1 ret ve mevcut V1/V2 pozitif testleri hedefli doğrulanır.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Kalan finans tek modül.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-39.1, P-EV-39.2, P-EV-39.3, P-EV-39.4, P-EV-39.5, P-EV-39.6, P-EV-39.7. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-39.1, AC-EV-39.2, AC-EV-39.3, AC-EV-39.4, AC-EV-39.5, AC-EV-39.6, AC-EV-39.7, AC-EV-39.8, AC-EV-39.9, AC-EV-39.10, AC-EV-39.11, AC-EV-39.12, AC-EV-39.13, AC-EV-39.14, AC-EV-39.15, AC-EV-39.16, AC-EV-39.17, AC-EV-39.18. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-041](../../../dogrulama/DEV-041.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-31 ve EV-36 sonrası tek ödeme kaynağını, düzeltme ve bağımsız şablonları kur. Eksik geçiş etkinleştirilemez.

**Bağlam** · K-07-04 · K-07-06 · K-08-01 · K-08-02 · K-08-03 · K-08-04 · K-08-05 · K-08-06 · K-10-05 · K-12-04 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-041](../../kayitlar/DEV-041-finans-v2.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-39.1 | [finance_lifecycle.dart](../../../../lib/features/expenses/domain/finance_lifecycle.dart), [finance_record.dart](../../../../lib/features/expenses/domain/finance_record.dart) |
| P-EV-39.2 | [finance_migrator.dart](../../../../lib/features/expenses/data/finance_migrator.dart), [firestore.rules 563](../../../../firebase/firestore.rules#L563) |
| P-EV-39.3 | [firestore_finance_repository.dart](../../../../lib/features/expenses/data/firestore_finance_repository.dart), [firestore.rules 599](../../../../firebase/firestore.rules#L599) |
| P-EV-39.4 | [finance_lifecycle.dart](../../../../lib/features/expenses/domain/finance_lifecycle.dart), [firestore.rules 653](../../../../firebase/firestore.rules#L653) |
| P-EV-39.5 | [finance_lifecycle_panel.dart](../../../../lib/features/expenses/presentation/finance_lifecycle_panel.dart), [firestore.indexes.json](../../../../firebase/firestore.indexes.json) |
| P-EV-39.6 | [check_finance_v2_boundary.py](../../../../tool/check_finance_v2_boundary.py), [finance_v2_wire_test.dart](../../../../test/finance_v2_wire_test.dart) |
| P-EV-39.7 | [12-pdd-denetimi.md](../../../teslim-belgeleri/12-pdd-denetimi.md) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-041](../../../dogrulama/DEV-041.md)


## Güncel kullanım / okuma eki · Sıralı uygulama ve sınır kontrolü

**P-EV-39.2**
1. V1 kimlikleri ve kuruş toplamlarını sabitle. Değişmez kopya ile göç işaretini birlikte başlat.
2. Her adımda beklenen sıradaki tek ödeme veya geçmiş kaydını kopyala. İmleç atlamasını reddet.
3. Kesinti sonrası kaldığı yerden sürdür. Tekrar aynı kimliği çoğaltmasın.
4. İptal ve yeniden başlatmada kaynak revizyonunu kontrol et.
5. Yalnız bütün kayıtlar eşleşince V2’yi atomik aç. Yarım geçişi ve eski istemci yazımını reddet.

**P-EV-39.3**
1. Kalan borçtan bekleyen rezervi çıkar. 200 TL borç ve 100 TL rezervde 100,01 TL bildirimi reddet.
2. Borçlunun bildirim ve geri çekme işlemlerini ayır. Geri çekme yalnız rezervi serbest bıraksın.
3. Alacaklı kararını tek bekleyen revizyona uygula. Tekrar onay borcu ikinci kez azaltmasın.
4. Onaylı ödeme için taraflardan biri düzeltme istesin. Yalnız karşı taraf aynı talebi karara bağlasın.
5. Gider, ödeme, ilgili düzeltme, kontrol kayıtları ve bildirimi aynı işlemde yaz. Eksik parçada hiçbir bakiye değişmesin.
6. Rakip işlem ve eski karar denemelerinden sonra kayıtları tekrar oku. Kabul edilen tutar kullanılabilir bakiyeyi aşmasın.

**P-EV-39.5**
1. Ödeme ve düzeltme sorgularını ev ve taraf filtreleriyle sınırla.
2. Hesap veya ev değişince eski yanıtı yok say. Önceki kayıtlar görünmesin.
3. Yükleniyor, boş, hata ve tekrar deneme durumlarını ayrı göster. Hata boş listeye dönüşmesin.
4. Şablon düzenleme ve geçmiş filtrelerini 320 px ve 2× yazıda kontrol et. Eylemler kesilmesin.
5. Göç ilerlemesini ve iptalini işlem durumuna bağla. Yarım göçü tamamlandı gösterme.
6. Şablon tek başına alarm üretmesin. Yalnız uygun gerçek faturayı planla.

Düzeltme isteğini aynı kişi kabul edemesin. Şablonu durdurmak geçmiş dönem tutarını değiştirmesin.


<a id="ev-46"></a>

<!-- Önceki kaynak: docs/prompts/46-fis-gorunurlugu.md -->

# EV-46 — Fişi görünür ve kolay erişilir yap
DEV-048 v1.0 · Koddan önce. Kullanıcı DEV-047 fiş manuel testlerini geçti bildirdi; bu tur önerilen üç UI akışını yetkilendirdi. UR-07/09, DR-05…08, hocanın küçük PDD/AC yöntemi, mevcut MVVM+Repository ve HTML yardımcı hiyerarşisi esas. Fiş/para/sahiplik/1MiB/500 rezervasyon sözleşmesi EV-45 aynı.16 yapı/15 ekran; yeni iş yapısı/ekran yok.

## P-EV-46.1 — Ayrıntı fiş kartı
Fiş kartını masraf başlık/tutarından hemen sonra getir. Projeye uygun ikon, hafif vurgu ve tek belirgin ana eylem: yoksa creator için Fiş ekle, hazırsa Fişi görüntüle. Büyük ikincil kaldır/yenile eylemlerini başlıktaki küçük erişilebilir seçeneklere al. Dosya yalnız açık kullanıcı eylemiyle indirilir; otomatik thumbnail yok. Hata/bekleyen/kapsam kaybı ve arşiv salt okunur korunur.
- AC-46.1: gerçek fiş kartı ilk özetin altında; aynı creator/üye/arşiv yetkileri. Kaldır seçenek→açık onay/vazgeç; gider/para değişmez.
- AC-46.2: 320px/2x, uzun hata, açık/koyu görünüm, erişilebilir etiket/dokunma; görsel indirmesi yalnız basınca, kapsam kaybında önizleme temizlenir.

## P-EV-46.2 — Kaydet sonrası isteğe bağlı fiş
Yalnız yeni masraf formunda, fiş capability'si olan üretim kaynağında opsiyonel “Kaydettikten sonra fiş ekle”. Varsayılan kapalı; geçici form tercihidir, gider payload'una ek alan değildir. Başarılı server ACK'den sonra bir defa ayrıntıya geç ve fiş seçiciyi aç. Hata/iptal/scope değişiminde açılmaz. Seçici iptali masrafı geri almaz; tekrar masraf yaratmaz. Eski düzenle/boş dönem akışı ve String ID route sonucu korunur.
- AC-46.3: seçili/yok/iptal/hata; ACK öncesi dosya isteği yok; kayıt tek, payload aynı, String sonuç aynı.
- AC-46.4: geç tamamlanan kayıt/picker ve hesap/ev kaybı eski kapsama rota/yükleme başlatmaz; kullanıcı geri dönüp yeniden açınca seçici kendiliğinden tekrarlanmaz.

## P-EV-46.3 — Liste fiş işareti / maliyet
Ayrı domain ReceiptBadgeSource capability; repository tek `expenseReceipts.where(status==ready).limit(500).snapshots()` aboneliğiyle yalnız geçerli gerçek hazır fişlerin gider ID kümesini verir. Koleksiyon bir ev altında; Firestore list yalnız aktif verified member + limit1…500 + ready filtresi. Arşiv koleksiyon listesi açılmaz. Yeni alan/para kaynağı/indeks yok (tek status indeksi).500, mevcut proje toplam rezervasyon tavanıdır; keyfi sınırsız tarama yok. Görseller indirilmez; fişi olmayan her gider için boş belge okuması yok. İlk abonelik hazır fiş belgeleri kadar Firestore okuması getirir (boş sorgunun da minimum maliyeti vardır); “ücretsiz/sıfır maliyet” iddiası yok. Tek abonelik state boyunca sabit, dispose/kapsam kaybında iptal. Hata/bilinmeyen durumda simge yok, “fiş yok” iddiası değil.
- AC-46.5: yalnız ready kayıt için küçük fiş simgesi/etiket; tutar/sıralama/masrafa gitme aynı. Tek abonelik, rebuild'de yeniden sorgu ve otomatik image download yok.
- AC-46.6: doğrudan demo backend üye ready+limit sorgusuna izin verir; outsiders/unverified/limitsiz/over500/filtresiz/pending/archive reddedilir. Tekil get ve mevcut fiş yazı korumaları sürer.

## P-EV-46.4 — Hedefli kanıt ve teslim
- AC-46.7: fiş domain/VM/UI, finans form/ayrıntı/liste ve yeni sorgunun rules testleri + eski80 fiş izin/ret lifecycle regresyonu; analiz, normal imzalı iOS/kaldırmadan güncelleme/veri hash. Ortak para algoritması değişmediği için tüm uygulama/finans göç/OS testi tekrar yok. Canlı rules kaynak farkı yalnız receipt list; onaylı proje/Iowa, kayıt silme yok.
- AC-46.8: gerçek kaynak→test izi, kullanıcı önceki kabulü, yeni kısa tek görsel/akış paketi. Kullanıcı sonucu beklenir; sonraki modül ve onaysız commit/push yok.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Fişi görünür ve kolay erişilir yap.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-46.1, P-EV-46.2, P-EV-46.3, P-EV-46.4. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-46.1, AC-EV-46.2, AC-EV-46.3, AC-EV-46.4, AC-EV-46.5, AC-EV-46.6, AC-EV-46.7, AC-EV-46.8. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-048](../../../dogrulama/DEV-048.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-45 sonrası yeni gider kaydı onaylanınca seçiciyi bir kez aç. İptal masrafı geri almaz. Liste yalnız hazır ekleri işaretler.

**Bağlam** · K-09-01 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-048](../../kayitlar/DEV-048-fis-gorunurlugu.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-46.1 | [expense_detail_page.dart](../../../../lib/features/expenses/presentation/expense_detail_page.dart), [receipt_panel.dart](../../../../lib/features/receipts/presentation/receipt_panel.dart) |
| P-EV-46.2 | [expense_editor.dart](../../../../lib/features/expenses/presentation/expense_editor.dart), [expenses_page.dart](../../../../lib/features/expenses/presentation/expenses_page.dart) |
| P-EV-46.3 | [firestore_finance_repository.dart](../../../../lib/features/expenses/data/firestore_finance_repository.dart), [firestore.rules 32](../../../../firebase/firestore.rules#L32) |
| P-EV-46.4 | [receipt_visibility_test.dart](../../../../test/receipt_visibility_test.dart), [check_receipt_badge_rules.py](../../../../tool/check_receipt_badge_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-048](../../../dogrulama/DEV-048.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Liste işareti için belge baytlarını indirme. Yetkisiz veya bekleyen belgeyi hazır işaretleme.


<a id="ev-47"></a>

<!-- Önceki kaynak: docs/prompts/47-masraf-belgesi.md -->

# EV-47 — Fiş/fatura/belge ve tam ekran inceleme
DEV-049 v1.0 · Koddan önce. Kullanıcı eki yalnız fişle sınırlamayıp fatura/belge olarak genişletmeyi ve telefonda dokunarak/parmakla büyütüp küçültmeyi istedi. UR-09, DR-05…08, hocanın küçük PDD/AC yöntemi, MVVM+Repository ve önceki kararlar esas. HTML yardımcı hiyerarşi; görev fotoğrafı/OCR/LLM/otomatik para kaydı yok.

## P-EV-47.1 — Dar belge kapsamı ve uyumluluk
Masraf başına **tek ek**,1…1048576 bayt, JPEG/PNG veya PDF. PDF20 sayfaya kadar, şifreli/kilitli veya okunamayan belge reddi; Word/Excel/ZIP/çoklu ek/dışa aktarma yok. PDF dosya adı/uzantısına güvenmeden header+yerel PDFKit parse/sayfa kontrolü; görsel gerçek codec doğrulaması. Seçim yalnız kullanıcı eylemi: Fotoğraflardan veya Dosyalardan. Galeri iptali/dosya iptali uzakta kayıt açmaz. Galeri mevcut1600×3000/75 sıkıştırma; dosyadan alınan PDF/görsel baytları yeniden yazılmaz,1MiB üstü reddi. Orijinal dosya adı/yol ayrı metadata olarak yüklenmez.

Aynı gerçek `expenseReceipts/{expense}`/Storage `receipts/.../image` yolları, schemaVersion1/11 alan/UUID/path ve pending-ready-deleting yaşam döngüsü korunur. Teknik eski Receipt isimleri compatibility adıdır; yeni iş yapısı sayılmaz. Yalnız contentType enum'una application/pdf eklenir. Eski JPEG/PNG değişmeden okunur; kaynak gider/para/geçmiş taşınmaz/silinmez. Eski uygulama PDF'yi anlayamazsa hata verir, boş sayıp üzerine yazamaz. Toplam500 rezervasyon/500MiB bütçe ve creator/aktif üye/arşiv okuyucu yetkileri aynı; çoklu dosya yok.
- AC-47.1: PNG/JPEG/PDF, boş/1MiB üstü/yanlış tür/yanıltıcı uzantı/bozuk/şifreli/>20sayfa PDF seçimi; iptal/okuma hatası başarı değildir. File-selector asıl dosyayı silmez/değiştirmez.
- AC-47.2: eski resim ve mevcut11 alanlı metadata/ID/para kayıtları aynı; PDF MIME yalnız doğrulanmış niyet/başarılı Storage ACK akışında; backend dosyanın gerçek PDF içeriğini kanıtlayamaz, yerel parser reddi ve viewer error vardır.
- AC-47.3: native/picker geç döndüğünde hesap/ev kaybı eski kaynağa yükleme veya görüntü açamaz; kullanıcı seçimi olmadan dosya tarama/otomatik yükleme yok.

## P-EV-47.2 — Yerel görüntüleme
Tek “Belge” kartı; resim/PDF bilgisi, Belge ekle/Belgeyi görüntüle, seçenek menüsünde creator kaldır/onay. Form/listedeki fiş etiketleri belge olur; gerçek ready sorgusu aynı. Dokununca tek tam ekran inceleme görünümü. Resimde pinch/pan, çift dokunma ile3x/normal, sıfırla; küçük ekrana sığdırma. iOS PDFKit ile PDF sayfalarında kaydırma ve pinch zoom; belge bytes bellekten, public URL/harici web viewer/LLM yok. PDF iOS hedefinde desteklenir, Android PDF uygulandı sayılmaz. Yeni bağımsız öğretmen ekranı diye sayılmaz: mevcut ekin inceleme durumu.
- AC-47.4: gerçek resim seçimi/gösterim yalnız kullanıcı basınca; tam ekran aç/kapat, çift dokunma ve pinch matris ölçeği değişir, pan/sıfırla çalışır;320px/2x erişilebilir.
- AC-47.5: gerçek PDF yerel PDFKit view'a bytes olarak gider; çok sayfa kaydırma/zoom, okunamazsa açık hata; plaintext public link/disk indirme/URL paylaşımı yok. iOS build ve gerçek platform parser testi kanıtı, cihaz pinch kabulü ayrı.
- AC-47.6: scope kaybında resim/PDF görünümü kapanır/temizlenir; kapalı ekran arka planında eski bytes kalmaz (ImageCache evict/UIView dispose); arşiv panelinden açılan viewer yalnız okur.

## P-EV-47.3 — Sunucu ve kota
Firestore/Storage MIME enum JPEG/PNG/PDF; haklar, boyut, nonce, status, quota, read/list ve silme şartları aynen. Backend MIME beyanını inceler, belge semantiğini atteste etmez. Native geçersiz dosyayı göndermeden reddeder, yanlış beyanla atılmış dosyada viewer hatası. Eski finans/üyelik şemasına ek alan yok. Dosya seçimi için resmî Flutter file_selector; PDF için Apple PDFKit (yeni ücretli SDK yok).
- AC-47.7: doğrudan demo backend gerçek PDF bayt upload/get/delete ve eski PNG/JPEG korumaları, rol/ev/verified/nonce/boyut/type/ready-list/arşiv; aynı1MiB/500 bütçe. Eski pending yarım işlem uyumlu.
- AC-47.8: gerçek PDF+görsel başarı/hata/iptal iş akışı ve parser/VM/Widget hedefli test; para payload/tek masraf/ACK sonrası seçici aynı. Geniş finans/OS testleri gereksiz tekrarlanmaz.

## P-EV-47.4 — Kanıt/teslim
- AC-47.9: PDD→kaynak→test, ilgili UR/ekran/yetki/modül/karar kaydı güncel; native normal imza/Keychain ve kaldırmadan güncelleme/kişisel hash korunur; canlı exact MIME farkı ve release doğrulanır. Ücretli ürün/Storage konumu/kart veya otomatik push yok.
- AC-47.10: tek kısa Ali yönetici/Saner-Mert üye manuel paket; belge/PDF/gallery/zoom/iptal sonucu beklenir.16 yapı/15 ekran aynı;48 küme/184P/323AC. Eski koşullu kabuller veya öğretmen final kabulü otomatik kapanmaz. GitHub push ayrıca onay bekler.

Resmî API dayanağı: https://pub.dev/packages/file_selector · https://developer.apple.com/documentation/pdfkit/pdfview.md

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Fiş/fatura/belge ve tam ekran inceleme.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-47.1, P-EV-47.2, P-EV-47.3, P-EV-47.4. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-47.1, AC-EV-47.2, AC-EV-47.3, AC-EV-47.4, AC-EV-47.5, AC-EV-47.6, AC-EV-47.7, AC-EV-47.8, AC-EV-47.9, AC-EV-47.10. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-049](../../../dogrulama/DEV-049.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-46 üzerine JPEG, PNG ve şifresiz 1–20 sayfalık PDF için 1 MiB sınırını koru. Yakınlaştırma ve erişim kaybında kapanışı denetle.

**Bağlam** · K-09-01 · K-09-02 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-049](../../kayitlar/DEV-049-masraf-belgesi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-47.1 | [expense_receipt.dart](../../../../lib/features/receipts/domain/expense_receipt.dart), [gallery_receipt_picker.dart](../../../../lib/features/receipts/data/gallery_receipt_picker.dart) |
| P-EV-47.2 | [document_viewer_page.dart](../../../../lib/features/receipts/presentation/document_viewer_page.dart), [receipt_view_model.dart](../../../../lib/features/receipts/application/receipt_view_model.dart) |
| P-EV-47.3 | [firestore.rules 25](../../../../firebase/firestore.rules#L25), [storage.rules 25](../../../../firebase/storage.rules#L25) |
| P-EV-47.4 | [expense_document_test.dart](../../../../test/expense_document_test.dart), [check_document_rules.py](../../../../tool/check_document_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-049](../../../dogrulama/DEV-049.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Şifreli veya 20 sayfayı aşan PDF’yi kabul etme. Seçim iptalinde masrafı silme.
