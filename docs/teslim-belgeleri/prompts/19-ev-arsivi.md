# FL-19 — Son üyeye salt okunur ev arşivi

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Son kişinin borçsuz kapanışında geçmişi taşımadan dar bir okuma hakkı oluştur.

## Bağlam
Gereksinim:UR-11; K-11-04; DR-02/03/05. Önkoşul:FL-04/08/13…18. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

D12 householdArchives/{home}: tam8 alan homeID, name, archivedBy, authorizedReaderUID, reason String; schemaVersion1 int, createdAt/archivedAt Timestamp. reason=lastMember; ID=homeID, source name/createdAt snapshot; archivedBy=authorizedReaderUID=o anki auth UID. Immutable, delete/update yok. Önceden kapanmış eve otomatik arşiv hakkı yaratılmaz.
Archive online transaction: varsa aynı actor'un arşivini idempotent oku; yoksa active home/current/finance/state oku. Actor owner ve memberIDs tek başına, current home aynı, bütün finance counts0 şart. Home.deletedAt=request.time + currentmembership silme + arşiv create aynı transaction, rules iki yönlü doğrular. Eksik finance/state eski evde0, bozuk state 0 sayılamaz. Kaynak task/shopping/expense/history/template/payments/corrections/transfers/member profili taşınmaz/silinmez; son üye profili korunur. Normal ayrılmış eski üyeye arşiv erişimi açılmaz.
Read verifiedreader ve gerçek source closed/kapanış zamanı eşleşmesiyle: home, members, tasks, taskCompletions, shopping, expenses, financePayments/paymentCorrections, billTemplates, adminTransfers ve tekil gider belgesi. Genelrecursive teknik financeChecks/migrations/legacy/kullanıcı bildirimleri açılmaz. Kaynaklara closed home yazısı herkes için ret; arşiv okuyucu da edit/pay/claim/reopen yapamaz. Arşiv sorgusu authorizedReaderUID=authuid filtresiyle.
E15 Hesabım→Ev arşivleri, aktifev yokken de erişilir. Sayfa arşiv seçimi→aynı amaçta salt okunur kategori/görev/geçmiş/alışveriş/gider+canonical ödeme/düzeltme/şablon/devir listeleri, boş/hata/retry. Başka işlem sayfasına işlem yapacak route yok; mevcut belge viewer salt okunur kullanılabilir. Kaynak yoksa gerçek boş açıklama, silinmiş eski kaydı geri getirme yok. Arşiv kapanış onayı açıkça salt okunur, geri dönüşsüz ve son üyeye hak açıklaması taşır; Vazgeç yazmaz.

## Sıralı küçük promptlar

### P-FL-19.1 — Arşiv domain ve close transaction

```text
HomeArchive sıkı codec/port ve server atomik son üye kapanışını kur. Yalnız son üye/financegate/identity/duplicate korunsun; normal eski çok üyeli kapatma arşiv grant üretmez. Sonüyeli yeni kapatma arşiv belgesi olmadan kabul edilmesin.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-19 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-19.2 — Dar read rules ve kaynak repository

```text
Yalnız açıkça listelenen gerçek kaynaklar için verifiedgrant read ekle; kapalı ev mutasyonları reddedilmeye devam etsin. V1/V2 finans hydrate ve canonical geçmiş arşivde de tek para kaynağıyla okunsun; global query veya eski üye sızıntısı olmasın.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-19 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-19.3 — E15 arşiv arayüzü

```text
Hesabım entry ve page-owned VM ile arşiv seçimi/salt okunur kategorileri bağla. Hiç aktif ev yokken de kendi arşivi okunur; UID kaybı içeriği gizler. Kaynak yoksa gerçek boş durum; history/gider ve ekviewer read-only, işlem sayfalarına mutasyon yolu yok. Son kapanış açık onaylı; gerçek anaev otomatik kapatılmaz.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-19 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-19.4 — Arşiv izin ve atomiklik testleri

```text
Ayrı sentetik tek üyeli borçsuz evde borç/çok üye/forgedreader/partialclosure/parallel/oldclosedgrant retlerini doğrula. Arşiv sahibinin her kaynak read'i ve her write reddi; başka UID/eski ayrılan/globalquery reddi, scope/late/320px veV1/V2 kaynak tutarlılığını test et.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-19 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-19.1:** Borç/alacak/pending/correction varken veya birdençok üyede son üye arşivi ret; iptal yazmaz.
- **AC-FL-19.2:** Homeclose+membership delete+archive create atomik; eksikparça/uydurulmuş reader ret; tekrar tek grant.
- **AC-FL-19.3:** Yalnız son kapatan erişir; eski ayrılan/başka UID ve önceden kapanmış grantsiz ev read ret.
- **AC-FL-19.4:** Kaynak kimlik/geçmiş aynı, bütün kapalı ev write ret; E15 yalnız okur, yeniden aç/paylaş/dışaaktar yok.

## Çıktılar
- `lib/features/archives/`
- `lib/features/household/data/firestore_household_repository.dart`
- `firebase/firestore.rules`
- `test/home_archive_test.dart`
- `test/home_archive_wire_test.dart`
- `tool/check_archive_rules.py`

## Kapsam dışı
Kaynakları kopyalayıp arşiv koleksiyonlarına taşıma, tüm eski üyelere grant, eski evlere backfill, yeniden açma.
