# Masraflar

- E09 Masraflar · [EV-30](MasraflarScreen.md#ev-30) · [EV-31](../Modules/Expenses/base.md#ev-31) · [EV-39](../Modules/Expenses/base.md#ev-39) · [EV-40](MasraflarScreen.md#ev-40) · [EV-44](MasraflarScreen.md#ev-44) · [EV-46](../Modules/Expenses/base.md#ev-46)
- E10 Gider formu · [EV-31](../Modules/Expenses/base.md#ev-31) · [EV-46](../Modules/Expenses/base.md#ev-46) · [EV-47](../Modules/Expenses/base.md#ev-47)
- E11 Gider ayrıntısı · [EV-31](../Modules/Expenses/base.md#ev-31) · [EV-44](MasraflarScreen.md#ev-44) · [EV-45](../Modules/Expenses/authz.md#ev-45) · [EV-46](../Modules/Expenses/base.md#ev-46) · [EV-47](../Modules/Expenses/base.md#ev-47) · [EV-48](MasraflarScreen.md#ev-48)
- E08 Pay hesaplayıcı · [EV-29](../Modules/Expenses/base.md#ev-29)

<a id="ev-30"></a>

<!-- Önceki kaynak: docs/prompts/30-masraflar-sekmesi.md -->

# EV-30 — Prototip referansıyla Masraflar sekmesi

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

22 Aralık 2026 · v1.0 · Koddan önce. Kullanıcı verdiği HTML'deki Alışveriş yanındaki Masraflar sekmesini inceleyip benzer düzen istedi. [Prototip değerlendirmesi](../../teslim-belgeleri/05-ekranlar-ve-akislar.md), UR-07, EV-29 ve öğretmenin çalışan ekran/dürüst kanıt şartı geçerli. HTML salt okunur incelendi: alt gezinme Bugün/İşler/Alışveriş/Masraflar/Evim, Ortak masraflar başlığı, kartlar, kalan pay ve fiş/fatura grupları. Birebir kopya talebi yok; mevcut Bugün/Alışveriş/Hesabım düzenine Masraflar eklenir, İşler veya Evim adıyla yeni kopya sekme oluşturulmaz.

### P-EV-30.1 — Gerçek kapsamla sekme ve giriş
Bugün → Alışveriş → Masraflar → Hesabım; anlamlı AppTab sabitleriyle Hesabım/davet indeksi birlikte güncellensin. Masraflar sayfası prototipin başlık, kısa alt metin, receipt simgesi ve gruplu kart yaklaşımını mevcut SwiftPalette ile sunsun. Çalışan Paylaşımı hesapla eylemi EV-29 sayfasına güncel ev modeliyle gider. Guest/doğrulanmamış/evsiz kullanıcıya doğru açıklama ve Hesabıma git; kaynak yükleme/hata ve retry gerçek VM durumu. Yeni ağ okuması sırf sekme build edildi diye başlatılmaz. Ortak masraf kaydı/borç yokken sahte 0 bakiye/boş veri sorgusu/işlevsiz Masraf ekle/ödeme butonu gösterilmez; kapsam açık. Eski Evim kısayolu aynı sayfaya gider. AC-EV-30.1/2/3.

### P-EV-30.2 — Dar navigasyon kanıtı
Yeni sekme sırası, guest→Hesabım, verified/evli→gerçek paylaştırma, loading/error/evsiz, üyelik/UID değişimi ve 320/2x testleri; etkilenen hesap sekmesi şifre temizliği ve davet→Hesabım/UID route testi hedefli koşulsun. Para aritmetiği/backend değişmediği için bütün domain/security paketi tekrar yok. Analiz, normal önbellekli iOS/veri koruma; PDD/ekran/prototip izi ve gerçek sonuç güncellensin. AC-EV-30.4.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-30.1 | Masraflar Alışveriş yanında, Hesabım ve davet bağlantısı doğru sekmeye gider |
| AC-EV-30.2 | Gerçek evli kullanıcı mevcut hesaplama sayfasına ulaşır; guest/verify/evsiz/loading/hata doğru |
| AC-EV-30.3 | Kimlik/üyelik değişiminde eski kişiler/hesaplama taşınmaz; 320/2x kullanılabilir, sahte bakiye/kayıt yok |
| AC-EV-30.4 | Hedefli gerçek kanıt, normal iOS/veri ve teslim belgeleri tutarlı; finans veya 15+15 bitmiş sayılmaz |

[Gerçek görev](../kayitlar/DEV-032-masraflar-sekmesi.md), [sonuç](../../dogrulama/DEV-032.md). Kalıcı gider/pay, ödeme, fatura ve fiş sonraki modüllerdir; bu talep onların backend/yetki politikasını değiştirmez.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Prototip referansıyla Masraflar sekmesi.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-30.1, P-EV-30.2. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-30.1, AC-EV-30.2, AC-EV-30.3, AC-EV-30.4. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-032](../../dogrulama/DEV-032.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-29 hesaplayıcısını Masraflar girişinden aç. Güncel beş sekme EV-42, ödeme kayıtları EV-39 ile tamamlanır.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](../Rules/general_rules.md) · [Uygulama sırası](../README.md)

**Özgün girdi** · [DEV-032](../kayitlar/DEV-032-masraflar-sekmesi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-30.1 | [evortak_app.dart](../../../lib/app/evortak_app.dart), [expenses_page.dart](../../../lib/features/expenses/presentation/expenses_page.dart) |
| P-EV-30.2 | [expenses_tab_test.dart](../../../test/expenses_tab_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-032](../../dogrulama/DEV-032.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Ev değişince önceki evin tutarlarını gösterme. Önizlemeyi ödenmiş masraf olarak kaydetme.


<a id="ev-40"></a>

<!-- Önceki kaynak: docs/prompts/40-finans-bildirim-ui.md -->

# EV-40 — Finans ve bildirim sadeliği
DEV-042 v1.0, koddan önce. Kullanıcı finans manuel testlerini geçti bildirdi; iki cihaz/gerçek OS bekler. Öğretmen PDD/AGENTS, mevcut finans sözleşmesi ve Swift görsel düzeni korunur.
- P-EV-40.1: Masraf özetini okunaklı borç/alacak hiyerarşisi, kompakt gider satırları ve ikincil yenile eylemiyle düzenle. AC-40.1: aynı tutarlar/kayıt linkleri; boş/hata korunur.
- P-EV-40.2: Kalabalık çift chip grubunu başlıklı iki sade seçim alanına dönüştür; tüm filtre değerleri/gerçek query korunur. Şablon/geçmiş kartlarında daha sakin görünüm. AC-40.2: Kayıtlar başlığı, Kişi/Durum ayrı etiket, birbirinden farklı varsayılan metin; seçim doğru parametreyi iletir. AC-40.3: 320/2x ve uzun ad taşmaz, eylemler erişilir.
- P-EV-40.3: Bildirim listesi/sayfalama önce, hesap tercihleri ve cihaz ayarı sonra. AC-40.4: gerçek bildirim ayarlardan üstte, okundu/gizle/kaynağa git ve tercih kaydı korunur.
- P-EV-40.4: İlgili UI/nav testleri, analiz ve imzalı veri koruyan native güncelleme; belge/iz ve kullanıcı görsel kontrolü. AC-40.5: gerçek sonuç; backend/para/OS şeması aynı, 14/14, yeni modül/push yok.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Finans ve bildirim sadeliği.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-40.1, P-EV-40.2, P-EV-40.3, P-EV-40.4. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-40.1, AC-EV-40.2, AC-EV-40.3, AC-EV-40.4, AC-EV-40.5. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-042](../../dogrulama/DEV-042.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-39 ve EV-36 üzerine kişi ve durum filtrelerini bağla. Filtre değiştirmek bakiye veya tercih yazmaz.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](../Rules/general_rules.md) · [Uygulama sırası](../README.md)

**Özgün girdi** · [DEV-042](../kayitlar/DEV-042-finans-bildirim-ui.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-40.1 | [expenses_page.dart](../../../lib/features/expenses/presentation/expenses_page.dart), [finance_panel.dart](../../../lib/features/expenses/presentation/finance_panel.dart) |
| P-EV-40.2 | [finance_lifecycle_panel.dart](../../../lib/features/expenses/presentation/finance_lifecycle_panel.dart) |
| P-EV-40.3 | [notification_page.dart](../../../lib/features/notifications/presentation/notification_page.dart) |
| P-EV-40.4 | [finance_ui_test.dart](../../../test/finance_ui_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-042](../../dogrulama/DEV-042.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Filtre değişikliği ödeme tutarını değiştirmesin. Boş filtre sonucunu bağlantı hatasıyla karıştırma.


<a id="ev-44"></a>

<!-- Önceki kaynak: docs/prompts/44-filtre-ayrinti-ui.md -->

# EV-44 — Finans filtreleri ve ayrıntı okunaklılığı
DEV-046 v1.0 · Koddan önce. Kullanıcı ödeme geçmişindeki Herkes/Tüm durumlar açılır menülerini eski, görev/masraf ayrıntılarını okunaksız buldu. Hocanın PDD yöntemi, UR-04/05/07/08 ve DR-05/06/07/08, mevcut MVVM/Repository/para/ücretsiz ortam kararları esas; HTML yardımcı görsel referans. 15/15 aynı.
- P-EV-44.1: Kişi/Durum için projeye uygun seçim alanı ve alttan açılan işaretli seçenek listesi; aynı filtre değerleri/sorguları. AC-44.1: Herkes/borçlu/alacaklı/isteyen/karşı taraf ve bütün durumlar doğru eski parametreyi iletir; Vazgeç yazmaz/sorgulamaz. AC-44.2: yükleme/devre dışı/kapsam kaybı korunur; açık seçimde eski hesap/ev için sorgu yapılmaz;320/2x uzun etiketler kesilmez.
- P-EV-44.2: Görev ayrıntısı/geçmişinde başlık-durum, sorumluluk, takvim/tekrar, işlemler ve gerçek geçmişi okunaklı kartlara ayır. AC-44.3: doğru sorumlu/üstlenen/yapan/tekrar/sıra, eski gerçek metadata ve kayıp/silinmiş görev geçmişi aynıdır. AC-44.4: tamamla/geri al/üstlen/düzenle/sil, açık onay ve busy/scope/error engelleri korunur; ana eylem belirgindir.
- P-EV-44.3: Masraf ayrıntısında tutar/durum, kişi/vade, paylar/kalan-bekleyen, ödeme/düzeltme ve işlem geçmişi ayrı hiyerarşide; ilgili masraf/görev bağlantısı belirgin. AC-44.5: aynı kuruşlar ve snapshot adları; taslak/iptal/kuruma ödeme ile üye ödemesi ayrımı korunur. AC-44.6: taraf yetkisi, onay/ret/geri çekme/düzeltme, açık onay ve hata/kalıcılık davranışı değişmez.
- P-EV-44.4: İlgili filtre, görev geçmişi/ayrıntısı ve finans UI/domain regresyonu; açık/koyu320/2x görsel/test ve imzalı veri koruyan iOS güncellemesi. AC-44.7: ölçülmüş hedefli test/analiz/native veri koruma kanıtı; değişmeyen backend gereksiz tekrar yok. AC-44.8: belge/kaynak-test izi ve tek kısa kullanıcı kontrolü; iş şeması/OS/ücretli servis/sayım değişmez; onaysız push/sonraki faz yok.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Finans filtreleri ve ayrıntı okunaklılığı.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-44.1, P-EV-44.2, P-EV-44.3, P-EV-44.4. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-44.1, AC-EV-44.2, AC-EV-44.3, AC-EV-44.4, AC-EV-44.5, AC-EV-44.6, AC-EV-44.7, AC-EV-44.8. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-046](../../dogrulama/DEV-046.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-40 ve EV-42 sonrası seçimleri alttan aç. Filtreler görev geçmişini ve gider ayrıntısındaki tam geçmişi kesmez.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](../Rules/general_rules.md) · [Uygulama sırası](../README.md)

**Özgün girdi** · [DEV-046](../kayitlar/DEV-046-filtre-ayrinti-ui.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-44.1 | [sheet_choice_field.dart](../../../lib/core/presentation/sheet_choice_field.dart), [finance_lifecycle_panel.dart](../../../lib/features/expenses/presentation/finance_lifecycle_panel.dart) |
| P-EV-44.2 | [task_detail_page.dart](../../../lib/features/tasks/presentation/task_detail_page.dart) |
| P-EV-44.3 | [expense_detail_page.dart](../../../lib/features/expenses/presentation/expense_detail_page.dart) |
| P-EV-44.4 | [detail_ui_test.dart](../../../test/detail_ui_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-046](../../dogrulama/DEV-046.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Kişi filtresini değiştirmek durum filtresini sıfırlamasın. Ayrıntı ekranına girerken ödeme onaylama.


<a id="ev-48"></a>

<!-- Önceki kaynak: docs/prompts/48-belge-kaldirma-ui.md -->

# EV-48 — Belge kaldırma onayının uygulamayla tutarlılığı
DEV-050 v1.2 · İlk sözleşme v1.0; her revizyonun eki koddan önce. Kullanıcı Belgeyi kaldır UI'ının diğer silme işlemleri gibi olmasını istedi. UR-09/K09-03, DR-06/07/08; hocanın küçük PDD/AC yöntemi ve mevcut Cupertino silme akışı referans. Veri/para/rol/yükleme bütçesi/Storage kuralları aynı;49 küme/186P/327AC,16 yapı/15 ekran.
- P-EV-48.1: Material AlertDialog yerine uygulamadaki silme/ayrılma onaylarıyla aynı alttan CupertinoActionSheet. Başlık, korunacak masraf/geçmiş ve bütçe açıklaması; kırmızı destructive Belgeyi kaldır ve ayrı Vazgeç. Mevcut seçenek menüsü, onay sonucu ve scope/busy korumaları sürer. AC-48.1: görünür destructive eylem ve ayrı iptal; menü/onay dışında kaldırma tetiklenmez. AC-48.2: Vazgeç uzak kayıt değiştirmez; onay yalnız mevcut yetkili eki kaldırır, masraf/para korunur; geç scope sonucu işlem başlatmaz.
- P-EV-48.2: mevcut kaldırma iptal/onay widget kontrolünü hedefli çalıştır, analiz ve aynı paketlerle normal imzalı iOS güncelleme/kişisel hash kontrolü. AC-48.3: gerçek sonuç; backend/domain değişmediği için rules yayını ve bütün uygulama/fiş testi tekrarı yok. AC-48.4: kaynak→test/belge izi, tek görsel kullanıcı kontrolü; önceki belge/PDF/cihaz kabulleri kendiliğinden kapanmaz, onaysız push/sonraki modül yok.

## v1.1 — Kullanıcının köşeli menü geri bildirimi (koddan önce)
Kullanıcı özellikle “Belgeyi kaldır” yazısının bulunduğu köşeli yüzeyi düzeltti. Aynı P48.1 kapsamında seçenek menüsüne20px dış/14px satır köşesi, hafif kırmızı yüzey, çöp simgesi ve rahat satır boşluğu; onay akışı aynı. **AC-48.5:**320px/2x açık-koyu menü satırı kesilmez; kaldır→onay/vazgeç aynı çalışır. Mevcut iki hedefli widget kontrolü yeterli; backend/yeni paket/geniş test yok. Toplam49 küme/186P/328AC;16/15 aynı.

## v1.2 — Daha hafif menü (koddan önce)
Aynı P48.1/AC48.5 revizyonu: kullanıcı v1.1 görünümünü kaba buldu. İçteki renkli kutu kaldırılır; tek kart yüzeyi,16px dış köşe,18px ince çöp simgesi,15px normal ağırlıklı metin ve48px dokunma satırı kullanılır. Hafif gölge; aynı menü/onay/iptal ve yetki. AC48.5 dar ekran/2x açık-koyu erişilebilirliğini korur; ayrıca gerçek widget menüsü açık görsel yakalamayla incelenir. İki mevcut hedefli test/analiz ve kayıt koruyan native güncelleme; backend testi/yayını gerekmez. Sayılar49/186/328 ve16/15 aynı.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Belge kaldırma onayının uygulamayla tutarlılığı.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-48.1, P-EV-48.2. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-48.1, AC-EV-48.2, AC-EV-48.3, AC-EV-48.4, AC-EV-48.5. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-050](../../dogrulama/DEV-050.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-47 sonrası son sürüm v1.2 geçerlidir. Tek yüzeyli menüden ayrı kaldırma onayı aç. Vazgeç uzak belgeyi değiştirmez.

**Bağlam** · K-09-03 · [Ortak kurallar](../Rules/general_rules.md) · [Uygulama sırası](../README.md)

**Özgün girdi** · [DEV-050](../kayitlar/DEV-050-belge-kaldirma-ui.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-48.1 | [receipt_panel.dart](../../../lib/features/receipts/presentation/receipt_panel.dart) |
| P-EV-48.2 | [receipt_module_test.dart 257](../../../test/receipt_module_test.dart#L257) |

**Doğrulama** · [AC ve kanıt tablosu](../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-050](../../dogrulama/DEV-050.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Kaldırma menüsünü açmak veya vazgeçmek silme başlatmasın. Onay masraf geçmişini değiştirmesin.
