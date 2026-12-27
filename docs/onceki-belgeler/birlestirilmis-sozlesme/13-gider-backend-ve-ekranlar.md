# FL-13 — Gider, borç koruması ve Masraflar ekranları

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Gerçek gideri, doğru kişi paylarını ve finans nedeniyle ayrılma engelini atomik kur.

## Bağlam
Gereksinim:UR-07/08/11; DR-02/03/04/05. Önkoşul:FL-00…04/12; ödeme FL-14, V2 FL-15. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

D07 households/{home}/expenses/{id}. Domain30 alan: id, title, category, creator, payer, names, participants, shares, cumulative, total, split, paid, cancelled, draft, year, month, day, monthly, anchor, series, base, payments, history, opIds, revision, lastOp, approved, pending, reversing, locks; wire updatedAt server Timestamp, V2 ek schemaVersion2/paymentIDs (toplam33 wire alan). Alanları sıkı doğrula. id/creator/payer/series/base/lastOp String; names UID→ad snapshot; participants sıralı tekil aktif UID≤12; shares/approved/pending UID→int kuruş map; cumulative katılımcı sırasındaki int kuruş birikimli listesi; reversing UID→bekleyen geri alma talebi sayısı map, locks UID listesi, revision pozitif int, bool durumlar. split equal/custom. Kategoriler Market, Aidat, Elektrik, Su, Doğalgaz, İnternet, Diğer. Vade yoksa year/month/day0; varsa Türkiye2000…2100 geçerli gün, alarm anı UTC07.00; monthly anchor1…31, series kimliği ve base kaynak dönem bağı.
V1 payments gömülü8-alan ödeme map; V2 store'da boş, paymentIDs canonical bağlantıları; hydrate yalnız geçici. history olayları op, actor, kind, requestKey, paymentId, at integer client epoch-ms; sunucu zamanı updatedAt; mevcut olmayan tarih uydurulmaz. opIds tekil ve history'yle uyumlu, lastOp son sabit işlem ID; en çok500 ödeme/1000 history. Sınır ve Firestore belge boyutu aşımı açık hata, sessiz kesme yok.
Her verified güncel üye gider oluşturur; yalnız creator edit/iptal, owner istisnası yok. Payer aktif üye olmalı; katılımcı olmak zorunda değil. Yeni kişi eski paylara otomatik eklenmez. Creator=payer ise oluştururken paid seçebilir; başka payer'da ödenmemiş başlar, yalnız payer BillPaid verir. unpaid/draft/cancelled kişilere borç yüklemez. Paid old-participant ayrılmışsa creator güncel kişilerle düzeltmeden BillPaid yok. Creator da ayrıldıysa yetki başkasına geçmez, eski unpaid borç üretmez. Approved veya pending payment/reversal varken edit/iptal yasak; önce karşılıklı geri alma, sonra yeni doğru düzenleme. İptal tombstone/history; gider fiziksel delete yok.
Teknik households/{home}/finance/state: revision, expenseId, lastOp, counts UID→açık gider sayacı. Kişi remaining>0 veya pending reversal ise kilitli; bu kişiler varsa payer da alacak kilidi alır. Yeni işlem delta(nextLocked−oldLocked) sayaca atomik, negatif ret. Ayrılma/çıkarma yalnız hedef count0; kapanış bütün count0; yeni şema bilmeyen eski client da aşamaz. financeChecks/{expense}_{index}: expenseId, operation, index. Her işlem -2 yaşam döngüsü/yetki; ödeme ayrıca-1; create/edit/cancel/BillPaid max(eski, yeni katılımcı) indeks0…11 pay/counter kanıtları. Aynı transaction op zinciri ve son indeks zorunlu; tek uzun rules ifadesi yerine bağımsız bağlı doğrulamalar. Proof'lar sayaç veya ayrı iş kaydı sayılmaz.
E09 Masraflar: gerçek borç/alacak özeti, Yeni masraf ana eylemi/Paylaşımı hesapla ikincil; kompakt tutar/durum/vade kartları; Şablonlar ve tek Kayıtlar bölümü. Ödeme/Düzeltme görünümü ayrı seçim, Kişi/Durum ayrı etiketli alt seçimler; kaba çift Tümü chip yok. E10 açıklama/kategori/tutar/ödeyen/katılımcı/eşit-özel/vade/aylık/Payları hesapla→Kaydet; önizleme parayı yazmaz. E11 özet tutar/durum→Belge kartı→kişi/vade→pay/kalan-bekleyen→taraf işlemleri→gerçek geçmiş. Başlıklar belirgin, uzun tutar sarar; kuruma ödeme ve üye ödemesi ayrı açıklanır.

**Kesin finans alan tipleri:** title trim1…500; category/split sınırlı String; id/creator/payer/series/base/lastOp String; names Map<String, String>; participants List<String>; shares/approved/pending Map<String, int> kuruş; cumulative List<int> (shares değerlerinin participants sırasındaki birikimli toplamı); reversing Map<String, int> bekleyen geri alma sayısı; locks List<String>; total/revision/year/month/day/anchor int; paid/cancelled/draft/monthly bool; payments Map<String, ödeme>; history List<olay>; opIds List<String>. V2 wire paymentIDs List<String>, schemaVersion int=2. Cumulative sonu total, opIds birebir history uzunluğu ve tekil, lastOp history son op; para projeksiyonları canonical ledger ile aynı olmalı. Draft total0, paid=false, participants/shares boş; draft olmayan total>0 ve dağıtım tamdır. Creator kendi payına borç ödeme bildirimi oluşturmaz; borçlu payer dışında kalan katılımcıdır.
**CRUD yaşam döngüsü:** Oluşturma/güncelleme/kuruma ödeme/iptal işlemleri expectedRevision ve sabit operationId ile yürütülür. Finans işlem geçmişi eklemelidir, silerek mutabakat değiştirilmez. Hard delete yerine cancelled=true ve gerekçeyi açıklayan gerçek olay vardır. Gider değişikliği eski ve yeni kilit kümelerini birlikte doğrular; eksik proof/yanlış lastOp/yanlış sayaç bütün transaction'ı reddeder.

## Sıralı küçük promptlar

### P-FL-13.1 — Sıkı gider modeli ve motor

```text
FinanceRecord/FinanceCommand/FinanceEngine oluştur;30domain alanı, değişmez kimlik/snapshot, paylar ve durum geçişleri. Creator/payer/üyelik, canChange, sabit op ve idempotency saf kurallarda; bozuk veri eski para durumunu sıfıra çevirmesin.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-13 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-13.2 — Atomik guard ve backend

```text
FinanceRepository online transaction ile home/current/gider/state/proof ve V2 canonical okumalarını yazılardan önce alsın. Rules immutable fields, revision+1, op/pay toplamı/guard delta ve life-cycle kanıtlarını aynı request'te doğrulasın; expense/proof/state serbest delete ret. Yetkisiz client UI dışından da aynı kapılara takılsın.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-13 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-13.3 — Finans workspace ve komut koordinasyonu

```text
FinanceViewModel sabit op/revision ve online portla çalışsın. Scope değişiminde eski feed/komut sonucu rota/veri taşımamalı; stale edit preview ret. Transaction sonucunu başarı saymadan önce server ACK bekle; offline finansı onaylanmış kuyruk gibi sunma.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-13 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-13.4 — E09/E10/E11 finans arayüzü

```text
Bağlamdaki liste/özet/form/detay alan sırası ve FL-01 stilini uygula. Sade Kayıtlar/Kişi/Durum alt seçimleri gerçek filtre parametreleridir; ödenmemiş fatura/kuruma ödeme/üye ödemesi ayrımı açık. Belge kartı için FL-20 capability yeri; çift Tümü chip veya ilk okumada sahte0 yok. Başarılı ACK'de form kapanır, hata değerleri korur.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-13 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-13.5 — Sahiplik ve bütçe testleri

```text
12 aktif katılımcı/12 eski→12 yeni,1000 history/500 payment uyumunu; over-limit/başka creator/forgedpay/partialguard/offline/stale ve borçlu ayrılma-çıkarma-kapatma retlerini test et. Firestore10 belge/tek yazı,20/atomik grup ve1000ifade sınırını en büyük fixture ile doğrudan emülatörde doğrula, ölçüm yapılmadan geçti deme.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-13 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-13.1:** Ödenmemiş fatura borç değildir; payer BillPaid sonrası başkalarının payı borç, kendi payı kendine borç değil.
- **AC-FL-13.2:** Creator dışında owner bile edit/iptal yapamaz; bekleyen/onaylı ödeme veya correction kilidi atlanamaz.
- **AC-FL-13.3:** Borç/alacak ilgili kişiyi ayrılmadan korur; ilgisiz kişinin borcu hedefi kilitlemez, açık finans ev kapanışını engeller.
- **AC-FL-13.4:** Expense+proof+state eksik/forged paketinin tamamı ret; stale revision yeni tutarı ezmez.
- **AC-FL-13.5:** E09/10/11 gerçek veri/hata/boş/pending ve320/2x çalışır; ilk yüklemede sahte0 bakiye yok.

## Çıktılar
- `lib/features/expenses/domain/finance_record.dart`
- `lib/features/expenses/domain/finance_engine.dart`
- `lib/features/expenses/data/finance_guard_plan.dart`
- `lib/features/expenses/data/firestore_finance_repository.dart`
- `lib/features/expenses/application/finance_view_model.dart`
- `lib/features/expenses/presentation/`
- `lib/app/finance_workspace.dart`
- `firebase/firestore.rules`
- `test/finance_module_test.dart`
- `test/finance_ui_test.dart`
- `test/expenses_tab_test.dart`
- `test/household_finance_feedback_test.dart`
- `tool/check_finance_rules.py`

## Kapsam dışı
Fiziksel para/history silme, owner'a para tarafı ayrıcalığı, otomatik borç tahakkuku, banka transferi.
