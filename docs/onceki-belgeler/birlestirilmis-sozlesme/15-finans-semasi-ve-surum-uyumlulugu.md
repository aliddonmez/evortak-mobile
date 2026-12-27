# FL-15 — Eski finansı koruyan sürümlü geçiş

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
V1 gömülü ledger'dan V2 tek canonical kaynağa yeniden denenebilir, kanıtlı geçiş kur.

## Bağlam
Gereksinim:UR-07/08/12; DR-04/07/08. Önkoşul:FL-13/14. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

V1: schemaVersion yok,30domain+updatedAt, payments map tek canonical. V2: schemaVersion2, paymentIDs ve payments={} + diğer alanlar aynı. Yeni gider doğrudanV2; eski kayıt yüklenince gizlice göç ettirilmez. Gider başına lazy açık hazırlama/güvenli yeni finans işleminden önce kontrollü geçiş; UI eski/yeni karışık okuyabilir, her gider yalnız bir para kaynağıyla hesaplanır. Eski gider/payment/op/series/dönem kimlikleri değişmez.
Teknik financeLegacy/{expense}/versions/{revision}: orijinalV1 wire tam immutable. financeMigrations/{expense}: version2, phase copying/active/aborted, sourceRevision, paymentIDs sıralı eski map keys, cursor, lastRequests map. Init archive+copying marker atomik, aynı source revision; copying'de eski finans yazısı bloke, borç/guard veV1 okuma aynı. PaymentIDs'nin tam/tekil kümesi sunucuda kanıtlanır.
Adımlar önce her payment birebir stage copy, sonra bütün eski history sırayla: requestReversal ayrı correctionID=event.op, accept/reject en son ilgili request'i kapatır. Her cursor+1 yalnız o ödeme/history adımının bağlı yazılarıyla atomik, lastRequests yalnız o payment key'i değişir. Eksik/bozuk geçmiş uydurulmaz, açık hata kaynak korunur. createdAt eski client olay zamanıdır, yeni server tarih gibi gösterilmez; legacy=true.
Cursor==paymentIDs.length+history.length ve bütün stage kanıtı bitince marker active + gider schemaVersion2/paymentIDs/payments={} atomik. Diğer domain alanları/revision/history/opIds/updatedAt korunur. Stage sourceRevision/nesil eşleşmeden canonical okunmaz. Yarım kaldığında aynı cursor'dan retry/resume; güncel başka üye devam edebilir. copying→aborted V1 kaynak değişmeden açılır; yeniden başlatma güncelV1 revision immutable arşivinden. Active'den eskiV1 snapshot'ı geri yazma yok; stage ve eski arşiv kullanıcıya para kopyası gibi sunulmaz.
Eski istemci copying/active ve billTemplate varlığını atlayamaz. Firebase işlem limitleri için V1 doğrulaması değişmeyen yolunda, V2 ödeme proof ve canonical izinleri ayrı yazı kurallarında aynı işlem bağını denetler; kontrolleri kaldırıp limit çözülmüş sayma.

## Sıralı küçük promptlar

### P-FL-15.1 — Sürüm codec ve immutable arşiv

```text
FinanceV2Codec read/hydrate/wire tasarla; V1 veV2 strictkeys/version, missing canonical payment ve duplicateIDs açık hatadır. Geçici hydrate UI modelini depoya ikinci ledger olarak yazma. Marker/arşiv domain olmayan teknik kayıtlar, sayımı büyütmez.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-15 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-15.2 — Adımlı migrator ve rules

```text
Online init/step/activate/abort/resume portu ve migrator oluştur; her aşama sabit az belgeyle transaction, sourceRevision+cursor exactnext. Rules forged cursor, skipped stage, erkenactive, arşiv update/delete ve active rollback'i reddetsin. İptal/retry kaynak guard/borç değişimine neden olmasın.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-15 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-15.3 — Göç ilerleme arayüzü

```text
E11 yalnızV1 kayıtta Eski kaydı hazırla/devam/durdur ve cursor ilerlemesi göster; göç kaynağı değiştirmeden durabilir. ActiveV2 gereksiz göç düğmesi yok; bozuk kayıt veya eksik canonical ödeme açık hata, kaynak veri korunur.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-15 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-15.4 — Gerçek geçiş ve sınır doğrulaması

```text
Sentetik fixture ile yarıda kes/resume/abort→V1 edit→restart; kaynak kimlik/para/history/guard eşitliği ve500payment+1000history,12eski→12yeni sınırını gerçek adapter→demo rules yolunda doğrula. Her adım cursor/az belge, activation/old-client/active-rollback retleri ve ölçülen write/access/ifade/boyut sonucu kaydet.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-15 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-15.1:** Yarım geçiş aktif para sayılmaz; aynı göç tekrarında double borç/canonical duplicate yok.
- **AC-FL-15.2:** Init ve hercursor kanıtı zorunlu; atlanan/uydurulan ödeme veya erken active backend ret.
- **AC-FL-15.3:** Abort kaynakV1'i ve guard'ı korur; restart yeni source revision'dan, eski immutable arşiv kalır.
- **AC-FL-15.4:** ActiveV2 eski snapshot'a dönemez; eski gider/payment/op/series/dönem ID ve mevcut geçmiş aynı.
- **AC-FL-15.5:** 500 payment/1000 history tek dev batch değil küçük adımlar; gerçek erişim/ifade sınırlarıyla doğrulanır.

## Çıktılar
- `lib/features/expenses/data/finance_migrator.dart`
- `lib/features/expenses/domain/finance_lifecycle.dart`
- `firebase/firestore.rules`
- `test/finance_v2_test.dart`
- `test/finance_v2_wire_test.dart`
- `tool/check_finance_v2_boundary.py`
- `tool/check_finance_v2_rules.py`

## Kapsam dışı
Üretim üzerinde otomatik toplu göç, kaynak silme, activeV2 rollback, olmayan tarihçe üretme.
