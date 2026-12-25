# FL-14 — Canonical ödeme ve karşılıklı düzeltme

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Ödeme rezervi, tek taraf yetkisi ve karşılıklı geri almayı bağımsız gerçek kayıtlarda tamamla.

## Bağlam
Gereksinim:UR-08; K-08-01…06; DR-02/04/05. Önkoşul:FL-12/13; göç FL-15. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

D13 households/{home}/expenses/{expense}/financePayments/{paymentID}: tam5 envelope alanı homeID, expenseID, payment, correctionID, sourceRevision. payment tam8 alan:id, debtor, creditor, amount int>0, status pending/approved/rejected/withdrawn/reversed, reversal none/pending/rejected/accepted, requester boş String veya tarafUID, revision int≥0. correctionID yoksa boş; sourceRevision gider revision. Yeni bildirim pending/reversal none; miktar/taraf değişmez. Yeni gider V2 boş paymentIDs ile doğar, var olmayan canonical bağ yasak.
Kalan=pay−approved; bildirilebilir=kalan−pending. Sadece debtor bildirir/withdraw; sadece creditor approve/reject. Bekleyen tutar bakiye azaltmaz, rezervi tüketir. Aynı paymentID ve aynı anlamlı istek idempotent; farklı parametre ret. Karar beklenen payment revision ve aynı gider/op ile; final ödeme tekrar onaylanmaz. Aynı30 TL kalan için iki20 TL bildirimi toplam40 rezerv oluşturamaz.
D14 .../paymentCorrections/{requestOperationID} tam13 alan:id, homeID, expenseID, paymentID, requester, counterparty, status pending/accepted/rejected, revision1pending/2terminal, createdAt client-ms, decidedAt nullable client-ms, decisionOp nullableString, sourceRevision int, legacy bool. Ödeme tarafı approved için geri alma ister; yalnız karşı taraf kabul/ret. Tek pending; yeni talep ayrı ID, rejected eskiyi ezmez. Payment correctionID güncel talebi gösterir; eski talep kararı yenisine uygulanmaz. Kabulde payment reversed/reversal accepted ve borç geri gelir; ret approved bakiye korur. İstenen düzeltme tutarı doğrudan değiştirmez; geri alma kabulünden sonra yeni doğru ödeme bildirimi yapılır. Talep/tarihçe fiziksel silinmez.
Canonical payment/correction, gider projeksiyon/guard/proof ve olay bildirimi aynı transaction. Giderin payments map'i V2 depoda boş; UI hydrate tek canonical kaynaktan. Collection-group financePayments/paymentCorrections homeID zorunlu, borçlu/alacaklı veya requester/counterparty ve status gerçek filtreleri; aynı ev üyeleri okur ama yalnız taraflar karar verir. FL-13 Kayıtlar bölümü tek başlık, ayrı kişi/durum selector ve cursor sayfalama; E11 seçili giderde tam saklanan history, global filtre yüzünden eksik görünmez.

**Ödeme geçiş tablosu:** oluştur: debtor→pending; approve: creditor, pending→approved; reject: creditor, pending→rejected; withdraw: debtor, pending→withdrawn. requestReversal: iki taraftan biri, yalnız approved ve yeni correctionID; acceptReversal/rejectReversal: yalnız o talebin counterparty'si. Kabul approved→reversed; ret approved kalır. Sonlanmış ödeme bilgisi değiştirilmez; yeni bildirim ayrı kimliktir. Yeni bildirimlerin toplam rezervi kalan borcu aşamaz. Aynı requestKey ile yinelenen opId tekrar bakiye değiştirmez; aynı opId ile farklı kind/payload hata verir.

**Bileşik sorgu indeksleri:** Aşağıdaki her satır COLLECTION_GROUP, alanlar ASCENDING:

- financePayments: homeID, payment.status.
- financePayments: homeID, payment.debtor.
- financePayments: homeID, payment.creditor.
- financePayments: homeID, payment.debtor, payment.status.
- financePayments: homeID, payment.creditor, payment.status.
- paymentCorrections: homeID, status.
- paymentCorrections: homeID, requester.
- paymentCorrections: homeID, counterparty.
- paymentCorrections: homeID, requester, status.
- paymentCorrections: homeID, counterparty, status.

Ek tek-koleksiyon sorguları: taskCompletions completedAt azalan limit100 ve taskId eşitlik; notifications createdAt azalan limit50/cursor; adminTransfers createdAt azalan limit50; archive authorizedReaderUID eşitlik; expenseReceipts status==ready limit≤500. Kombine filtre eklenirse gerekli indeks de sözleşme/indeks dosyasında tanımlanır; sorgu hata verince filtreyi istemcide gizlice kaldırma.

## Sıralı küçük promptlar

### P-FL-14.1 — Ledger ve canonical codec

```text
ExpensePayment/PaymentLedger/CanonicalPayment/PaymentCorrection tiplerini ve yukarıdaki geçişleri saf kur. Kuruş/remaining/reportable ve tek pending correction tutarlılığını doğrula; malformed map veya bilinmeyen status açık hata. Geçici hydrate ikinci değiştirilebilir para kaynağı yaratmasın.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-14 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-14.2 — Transaction ve sorgu repository

```text
Report/approve/reject/withdraw/requestReversal/acceptReversal/rejectReversal operasyonlarını mevcut gider/guard proof ile atomik bağla. CG homeID/rol/status sorgu ve yalnız gereken composite indexleri üret; limitsiz/global başka ev okuması yok. Eski client canonical belgeyi standalone değiştiremesin.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-14 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-14.3 — Ödeme ve correction UI

```text
E11 kişi payında borçlu Bildir/geri çek, alacaklı onay/ret, approved tarafı Düzeltme iste ve karşı taraf kararını göster. Her yazı sabit op/revision ve açık onaylı; bildirim linki kararı otomatik vermez. E09 kayıt detayından doğru gideri aç; ret sonrası yeni isteği ayrı geçmişte tut.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-14 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-14.4 — Para ve yarış testleri

```text
200 TL borç/100pending: kalan200 bildirilebilir100, approve→kalan100; repeated approve değişmez. İki Saner oturumundan30kalan için20+20 yarışı tek20, onay sonrası10 kalan. Yanlış taraf/self correction accept/stale request/duplicate/UID-home ve12 katılımcı transaction limit testleri yap.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-14 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-14.1:** Pending ödeme rezervdir; onay bakiye bir kez azaltır; reject/withdraw rezervi bırakır, bakiye değişmez.
- **AC-FL-14.2:** İlgisiz kişi veya owner taraf değilse karar veremez; requester kendi correction'ını kabul edemez.
- **AC-FL-14.3:** Karşılıklı kabul eski borcu geri getirir; yeni doğru bildirim ayrı ödeme, tüm geçmiş korunur.
- **AC-FL-14.4:** Paralel20+20/30borç tek20 rezerv; aynı karar tekrarında canonical/projeksiyon/counter iki kez değişmez.
- **AC-FL-14.5:** V2 tek canonical kaynak; global home filtresiz sorgu ve eski correction kararının yeni isteğe uygulanması ret.

## Çıktılar
- `lib/features/expenses/domain/payment_ledger.dart`
- `lib/features/expenses/domain/finance_lifecycle.dart`
- `lib/features/expenses/data/firestore_finance_repository.dart`
- `lib/features/expenses/presentation/finance_lifecycle_panel.dart`
- `firebase/firestore.rules`
- `firebase/firestore.indexes.json`
- `test/payment_ledger_test.dart`
- `test/finance_v2_wire_test.dart`
- `test/finance_notification_wire_test.dart`
- `tool/check_finance_v2_rules.py`

## Kapsam dışı
Ödeme tutarını tek taraflı sonradan edit, gerçek para transferi, immutable geçmiş silme/kopyalama.
