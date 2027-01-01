# Masraflar — gider, fatura ve karşılıklı ödeme

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../prompts/Rules/general_rules.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

DEV-033 · [EV-31 v1.2](../prompts/Modules/Expenses/base.md#ev-31), UR-07/08/10/11/12 alt kapsamı. Kullanıcı ilk iki finans politikasını onayladı; kart/Blaze açılmayacak, **UR-09 fiş yükleme bu sürümde ertelendi**. Bu erteleme öğretmenin nihai şartını kaldırmaz. [Gerçek sonuç](../dogrulama/DEV-033.md), [tek manuel paket](../dogrulama/MASRAFLAR-MANUEL-TESTLER.md).

## Kullanıcı akışı ve yetki

Masraflar → Masraf ekle: açıklama, kategori, toplam TL, güncel ödeyen, seçili katılımcılar, eşit/özel paylaşım, isteğe bağlı vade ve aylık tekrar. Önce Payları hesapla ile gerçek paylar görülür, sonra Kaydet. Ayrı paylaşım hesaplayıcısı önizleme olarak korunur; kendisi borç yazmaz. Başarılı sunucu yanıtı olmadan form kapanmaz; hata ve girişler korunur. İlk yüklemeden önce sahte sıfır bakiye gösterilmez.

- Her doğrulanmış güncel üye gider oluşturur. Yalnız oluşturan düzenler/iptal eder; yönetici istisnası yoktur. İptal fiziksel silme değildir, geçmiş korunur.
- Ödeyen kendisiyse oluşturucu ödendi işaretleyebilir; başkası seçilirse gider ödenmemiş fatura olarak başlar. Kuruma ödendi kaydını yalnız ödeyen verir. Ödenmemiş fatura üyeye borç yazmaz.
- Borçlu kısmi/tam ödeme bildirir ve bekleyen bildirimini geri çekebilir; alacaklı kabul/reddeder. **Bu uygulama para transfer etmez.** Bildirim önce rezerv olur, alacaklı onaylayınca bakiye düşer.
- Bekleyen bildirim veya geri alma varken düzenleme/iptal kapalıdır. Onaylı ödeme varsa önce taraflardan biri geri alma ister, yalnız karşı taraf kabul/ret verir. Kabul borcu geri getirir; düzeltme yeni doğru bildirimle yapılır. Tüm geçmiş kalır.
- Üyenin kendi açık borcu/alacağı/bekleyen düzeltmesi ayrılma ve çıkarılmayı engeller. Başkasının ilgisiz borcu onu kilitlemez. Evin herhangi bir açık finansı evi kapatmayı engeller. Sunucu guard sayacı bunları UI dışında da denetler.
- Sonradan katılan kişi eski gidere otomatik eklenmez. Ödenmemiş faturadaki kişi ayrılmışsa oluşturucu güncel üyelerle düzeltmeden kuruma ödendi yapılamaz. Oluşturucu da ayrılmışsa düzenleme yetkisi başkasına devrolmaz; eski ödenmemiş kayıt borç üretmez, güncel üyeler yeni doğru gider oluşturabilir. Devir/arşiv ayrı kalan kapsamdır.

## Para, tarih ve sınırlar

Para int kuruş; pozitif en çok 2^53−1 kuruş, girişte en fazla iki ondalık, sessiz yuvarlama yok. 100 TL, Ali/Saner/Mert sırasıyla 33,34/33,33/33,33. Özel pay toplamı birebir eşit; sıfır kişi payı mümkündür. Bakiye toplaması BigInt kullanır. Oluşturma anındaki kişi/pay sırası snapshot'tır, sonradan ad değişimi yetki değiştirmez.

Gider başına en çok **12 katılımcı** (ev kapasitesi değildir), 500 ödeme ve 1000 işlem geçmişi vardır. Sınır aşımı açık hata verir; sessiz kayıt/kişi atılmaz. Tek Firestore belge boyutu veya ücretsiz kota aşımı da başarısız işlem olarak görünür, başarı sayılmaz. Yeni dönem geçmişi ayrı giderde başlar.

Vade Türkiye takvim günüdür. Aylıkta oluşturucu açıkça Sonraki dönemi hazırla der; aynı seri/yıl/ay deterministik kimlikle bir kez açılır. Yeni dönem tutarı boş/ödenmemiştir, otomatik borç üretmez. 31 Ocak → 28/29 Şubat → 31 Mart; asıl gün korunur. Taslak gerçek tutar ve kişilerle kaydedilmeden borç değildir.

Hesabım hatırlatma tercihi ve iOS izinleri açıksa yalnız ödeyene vade öncesi gün ve vade günü Türkiye 10:00 yerel bildirim planlanır. Geçmiş tarih için bildirim yağmuru yoktur. Ödenince/iptalde/hesap veya ev değişince plan yenilenir; görevlerle birlikte en yakın 60 yerel istek sınırı vardır. Uzaktan push değildir; uygulama kapalıyken başka cihaz değişikliğinin alınması bir sonraki eşitlemeyi bekler.

## MVVM, kalıcılık ve hata

FinanceEngine/PaymentLedger/FinanceRecord saf domain; FinanceViewModel durum, sabit işlem kimliği, tekrar deneme ve revision birleştirmesini yönetir. FinanceWorkspace kullanıcı+ev değişiminde eski kaynağı kapatır. FirestoreFinanceRepository portu transaction ile güncel ev/üyelik/gider/guard/varsa dönem kaynağını okur; sonra bütün yazıları atomik yapar. FinanceGuardPlan yalnız wire guard/proof paketini kurar. Widget Firebase yolu ve iş kuralı çalıştırmaz.

Finans yazıları **online işlem** gerektirir. İnternetsiz yeni gider/ödeme kuyrukta başarı gibi gösterilmez; hata ve form korunur. SDK transaction 12 saniye/iki girişim, kullanıcı işlemi üst deadline 15 saniyedir; yeniden denemede sabit işlem kimliği çift kayıt yaratmaz; açık dinleyici geç sunucu sonucunu da alır. Görev/alışverişin mevcut otomatik reconnect davranışı değişmez. Okunan önbellek son bilinen kayıt olabilir; gerçek yazı onayı değildir. Bozuk snapshot boş sayılıp üzerine yazılmaz.

## Gerçek backend sözleşmesi

`households/<ev>/expenses/<id>` tek gider snapshot'ı: id/title/category/creator/payer/names/participants/shares/cumulative/total/split/paid/cancelled/draft/year/month/day/monthly/anchor/series/base/payments/history/opIds/revision/lastOp/approved/pending/reversing/locks + sunucu updatedAt. payments gömülü ödeme sözlüğüdür; ayrı açılmış ödeme koleksiyonu diye sayılmaz. Geçmiş olay: op/actor/kind/requestKey/paymentId/at; at istemci tarihçesidir, güvenilir sunucu değişim zamanı updatedAt'tır.

`finance/state`: revision, expenseId, lastOp ve UID→açık gider sayacı counts. `financeChecks/<gider>_<index>`: expenseId, operation, index. -2 yaşam döngüsü/yetki; -1 ödeme geçişi; 0…11 kişi payı ve eski/yeni kilit farkını doğrular. Önceki indeks zinciri ve giderin son satırı aynı işlem kimliğine bağlıdır. Satır eksik/uyumsuzsa tüm işlem reddedilir. Eski/yeni katılımcı listesinin maksimum uzunluğu kadar pay kontrolü gerekir. Satırlar aynı indeksleri yeniden kullanır, her işlem için sınırsız satır eklemez. Bunlar güvenlik metadatasıdır, bağımsız iş koleksiyonu sayılmaz.

Backend immutable alan/tek ödeme değişimi/aktör/revision/pay toplamı/guard farkı/üyelik/karşılıklı geri almayı denetler; tek uzun ifadenin Firestore değerlendirme sınırına takılmaması için doğrulamalar atomik bağlı satırlara bölünmüştür. Aynı işlem kimliği tekrar yürütülmez. İki aynı revision ödemeden tek biri kabul edilir; diğer istemci güncel kayıtla yeniden değerlendirmelidir. Fiziksel gider/proof/state silme istemciye kapalıdır.

Sorgu evdeki expenses koleksiyonunu dinler; özel composite index yoktur. Bütün üyeler ev finansını okuyabilir, ayrılan kişi erişemez. Üretim Swift ortamına dokunulmaz; eski kişisel JSON'lar bu koleksiyona taşınmaz. Önceden canlı finans şeması olmadığı için göç yoktur. Geri dönüşte finansı bilmeyen eski istemci yeni kurallarla açık borç varken ayrılma/çıkarma yapamaz; yeni finans dosyaları temizlenerek geri alma yapılmaz.

DEV-035: borç guard retleri Evim'de hemen görünür uyarıyla sunulur. Finans şeması/yetkileri aynı. [Hedefli kanıt ve manuel kabul](../dogrulama/DEV-035.md).

## DEV-041 güncel sürüm
Yukarıdaki DEV-033 gömülü ledger sözleşmesi V1 tarihsel kaydıdır. V2 gerçek canonical ödeme/düzeltme ve bağımsız şablon sözleşmesi [Finans V2](finans-v2.md); V1 kayıtlar silinmeden kontrollü geçer. Mevcut para/rol/kuruş/borç koşulları değişmedi. [Kanıt](../dogrulama/DEV-041.md) ve [yeni tek manuel paket](../dogrulama/FINANS-V2-MANUEL-TESTLER.md). Eski masraf kabulü korunur; koşullu iki cihaz ve gerçek OS bekleyenleri tamamlandı sayılmaz.


## DEV-047 — Gider fişi
Önceki fiş ertelemesi kullanıcı yeni kararıyla güncellendi. [Gider fişi modülü](gider-fisi.md) masraf/para/geçmişten ayrı eki uygular; Storage Iowa canlı aktivasyonu bekler. Para/ödeme onayı/kuruş ve finans göçü değişmez.
