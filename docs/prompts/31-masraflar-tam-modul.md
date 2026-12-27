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

Bu tam sözleşme planlanan kapsamdır; 12 AC'nin tamamı uygulanmış/test edilmiş değildir. [Gerçek görev](kayitlar/DEV-033-masraflar-tam-modul.md), [gerçek durum](../dogrulama/DEV-033.md).


## v1.1 — Kullanıcı kararları ve uygulama sözleşmesi
Kullanıcı AK-04/06/08/09/12 önerilerini onayladı; kart/Blaze yok, fiş canlı yükleme ertelendi. AC-31.10 bu teslimde açık kullanıcı ertelemesidir, tamamlanmış yükleme sayılmaz. Kalan gider/fatura/ödeme/aylık hazırlama/yerel alarm/ayrılma tam kapsamla sürer. Kuruma ödendi kaydını yalnız ödeyen doğrular; başka ödeyen seçilen yeni gider ödenmemiş başlar. Onaylı ödeme düzeltmesi karşılıklı geri alma ve sonra yeni doğru bildirimdir; geçmiş fiziksel silinmez. Düzenleme/iptal için onaylı tutar, bekleyen ödeme ve geri alma sıfır olmalı. Ayrılma/çıkarma kişinin kendi açık borç/alacak/bekleyen düzeltmesinde, ev kapatma evin bütün açık finansında ret. Ödenmemiş faturada borç yok; katılımcı ayrılırsa ödeme öncesi oluşturucu güncel kişilerle düzenlemeli.

Gerçek veri: households/<ev>/expenses/<id> immutable pay/kişi snapshot'ı ve kendi ödeme/işlem geçmişini tutar; finance/state transaction revision ve UID açık gider sayacı güvenlik metadatasıdır, bağımsız iş varlığı sayılmaz. Yeni üyeye eski pay otomatik eklenmez. v1.1 ilk teknik taslağı gider başına 6 katılımcı (ev kapasitesi değildir), 500 ödeme kaydı/1000 işlem geçmişi; büyük evde katılımcı seçimiyle açık sınır gösterilir. Kuruş toplamı backend'de sıralı kümülatif payla doğrulanır. Ödeme değişimi tek payment map anahtarı ve ilgili approved/pending/reversing bakiyeleriyle sınırlandırılır; transaction expense+finance state atomik, işlem kimliği tekrar yazılmaz. Gider iptali tombstone ve tarihçe bırakır. Backend yetkileri yeni rules doğrudan olumsuz/yarış testleri olmadan açılmaz.

Tarih: vade Türkiye gün/ay/yıl, yerel alarm 10:00 Türkiye (UTC+03), bir gün önce ve vade günü yalnız ödeyen. Aylık hazırlama açık eylem; aynı series/yıl/ay deterministik belgeyle tek yeni dönem, tutarı boş ve ödenmemiş. Ay sonu clamp, asıl gün korunur. Fotoğraf bu teslim dışında; sahte fiş/yükleme düğmesi yok.

v1.1 tarihsel teknik taslak (v1.2 ile aşıldı): Firestore işlem değerlendirme bütçesi nedeniyle bu sürümde bir giderin katılımcı sayısı 6 ile sınırlıdır; ev kapasitesi sınırı değildir. 7 kişi seçimi açık hata verir, sessiz kişi atma yapılmaz. En üst sınır backend testiyle ayrıca doğrulanacak.

## v1.2 — İşlem bütçesi için atomik doğrulama satırları
Tek uzun rules ifadesi yerine financeChecks/<expenseID>_<index> güvenlik satırları kullanılır. Her satır aynı işlemde önceki satırı ve giderin son işlem kimliğini doğrular; gider son satırı gerektirir. Böylece bütün paylar ve eski/yeni UID kilit farkları doğrulanmadan gider tek başına yazılamaz. Satırlar bağımsız iş tablosu veya 15 yapı sayısına eklenmez; aynı giderin indeksleri yeniden kullanılır. Oluştur/düzenle/iptal/kuruma ödendi geçişinde max(eski,yeni katılımcı sayısı) satır, ödeme geçişinde yalnız ilgili borçlu+alacaklı sayaç kontrolü. Finans guard state sadece bu doğrulanmış UID'lerin değişmesine izin verir. Bu tasarım 12 kişilik gideri hedefler; üst sınır doğrudan backend testiyle doğrulanmadan etkin sınır büyütülmez.

Son uygulama: 12 katılımcı üst sınırı doğrudan emülatörde doğrulandı; önceki 6 kişilik teknik taslak bu v1.2 ile aşılmıştır. Her geçişte -2 yaşam döngüsü kanıtı, ödeme geçişinde ayrıca -1 ödeme kanıtı vardır. [Gerçek modül sözleşmesi](../modules/masraflar.md) ve [sonuç](../dogrulama/DEV-033.md).

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Masraflar tam modül sözleşmesi.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-31.1, P-EV-31.2, P-EV-31.3, P-EV-31.4, P-EV-31.5, P-EV-31.6. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-31.1, AC-EV-31.2, AC-EV-31.3, AC-EV-31.4, AC-EV-31.5, AC-EV-31.6, AC-EV-31.7, AC-EV-31.8, AC-EV-31.9, AC-EV-31.10, AC-EV-31.11, AC-EV-31.12. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-033](../dogrulama/DEV-033.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-28 ve EV-29 sonrası kurum ödemesi ile üyeler arası ödemeyi ayır. Yeni ödeme kaynağı EV-39, ekler EV-45…48 kapsamındadır.

**Bağlam** · K-07-03 · K-07-04 · K-07-05 · K-07-06 · K-08-01 · K-08-02 · K-08-03 · K-08-04 · K-08-05 · K-08-06 · K-10-03 · K-11-01 · K-12-04 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-033](kayitlar/DEV-033-masraflar-tam-modul.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-31.1 | [payment_ledger.dart](../../lib/features/expenses/domain/payment_ledger.dart) |
| P-EV-31.2 | [finance_engine.dart](../../lib/features/expenses/domain/finance_engine.dart), [finance_record.dart](../../lib/features/expenses/domain/finance_record.dart) |
| P-EV-31.3 | [firestore_finance_repository.dart](../../lib/features/expenses/data/firestore_finance_repository.dart), [firestore.rules 439](../../firebase/firestore.rules#L439) |
| P-EV-31.4 | [expenses_page.dart](../../lib/features/expenses/presentation/expenses_page.dart), [expense_editor.dart](../../lib/features/expenses/presentation/expense_editor.dart), [expense_detail_page.dart](../../lib/features/expenses/presentation/expense_detail_page.dart) |
| P-EV-31.5 | [bill_reminder_plan.dart](../../lib/features/expenses/domain/bill_reminder_plan.dart) |
| P-EV-31.6 | [finance_module_test.dart](../../test/finance_module_test.dart), [check_finance_rules.py](../../tool/check_finance_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-033](../dogrulama/DEV-033.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Bekleyen rezervi ödenmiş sayma. Borçlu kendi bildirimini onaylayamasın.
