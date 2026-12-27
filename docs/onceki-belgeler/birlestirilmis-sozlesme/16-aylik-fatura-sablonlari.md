# FL-16 — Bağımsız aylık fatura şablonları

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Şablonu giderden ayrı yaşam döngüsünde tut; yeni ayı açık eylemle boş hazırla.

## Bağlam
Gereksinim:UR-07/10; K-07-04/05. Önkoşul:FL-11…15. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

D15 households/{home}/billTemplates/{seriesID}, tam12 alan:id, creator, payer, title, category, anchor, active, revision, lastOp, lastYear, lastMonth, sourceID. İlgili String alanlar güvenli ID/trimtitle1…500; anchor1…31, active bool, revision>0, lastYear2000…2100, lastMonth1…12. Şablon tutar/pay/borç içermez. Aynı eski seriesID/sourceID korunur. Yalnız creator title/category/payer/anchor/active düzenler; owner ayrıcalığı yok. Payer güncel aktif üye olmalı; eski payer ayrıldıysa yeni dönem hazırlamadan düzeltme gerekir.
Detaydaki Sonraki ayı hazırla her çağrıda o giderin sonraki ayını hedefler; aynı eski giderden tekrar aynı dönemi açar. Şablon kartındaki Sonraki ayı boş hazırla son hazırlanmış dönemin sonraki ayı; ileri bağlantı tek yönlü. Yeni gider ID series_year_month deterministic; aynı dönem iki cihazda tek kayıt. Yeni ay total0/draft=true/paid=false; kullanıcı tutar/kişi girmeden borç/alarm yok.31 Ocak→28/29Şubat→31 Mart, orijinalanchor31 korunur.
Şablon durdurma/düzenleme eski dönem başlık/tutar/pay/vade/borcunu ve gerçek gider alarmını değiştirmez. Durdurulmuş şablonu eskiV1 monthly alanından dönem hazırlayarak aşma ret. Devam açık kullanıcı eylemi. E09 şablon kartları sakin başlık/kategori/vade/durum, Düzenle-durdur ve Sonraki ay; ayrıntı E11 kaynak giderden açılır, ayrı ekran diye sayılmaz.

## Sıralı küçük promptlar

### P-FL-16.1 — Şablon domain ve dönem planı

```text
BillTemplate immutable sıkı codec ve saf nextPeriod/ID/anchor clamp kur. Kaynak giderden canonical şablonun ilk kurulumu kimlikleri korusun; geçmiş aylara geri ilerleme veya sessiz otomatik borç yok.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-16 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-16.2 — Şablon repository ve yetki

```text
Creator-only edit/stop/resume ve tek dönem prepare transaction'ını gerçek şablon+gider/state kaynaklarıyla bağla. EskiV1 monthly bayrağı canonical template'i atlayamasın; aynı dönem duplicate oluşturulmasın. Borç/guard ve eski kimlikler korunur.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-16 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-16.3 — Şablon yönetimi arayüzü

```text
E09 şablon kartı ve E11 kaynak giderindeki iki Sonraki ay eylemini bağlamdaki ayrı anlamlarıyla bağla. Şablon edit/durdur sheet'i aktif kişi/kategori/anchor/active alanlarını sunar; iptal yazmaz. Ayrılmış payer veya kapalı template açık açıklama, geçmiş gider değişmez.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-16 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-16.4 — Ay sonu ve tekrar testi

```text
31 Ocak→Şubat→Mart ve leapyear; eski giderden aynı dönem tekrar, paralel hazırlama, durdur/edit sonrası eski gider değişmez, yeni boş taslak alarm/borç üretmez. Owner-not-creator/eski client bypass/ayrılmışpayer ret ve kapsam değişimi testleri yap.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-16 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-16.1:** Aynı series/yıl/ay tek gider; yeni ay eski tutarı kopyalamaz, total0draft/borçsuz.
- **AC-FL-16.2:** 31anchor Şubat clamp sonrası Mart31 geri gelir; dönem kimliği stable.
- **AC-FL-16.3:** Şablon stop/edit geçmiş gider veya onun alarmını değiştirmez; aktif olmayan şablon eski client ile aşılamaz.
- **AC-FL-16.4:** Payer ayrılmışsa yeni dönem ret; creator dışı owner bile şablon edit yapamaz.

## Çıktılar
- `lib/features/expenses/domain/finance_lifecycle.dart`
- `lib/features/expenses/data/firestore_finance_repository.dart`
- `lib/features/expenses/presentation/finance_lifecycle_panel.dart`
- `firebase/firestore.rules`
- `test/finance_v2_test.dart`
- `test/finance_ui_test.dart`
- `tool/check_finance_v2_rules.py`

## Kapsam dışı
Her ay otomatik tahakkuk, sabit tutarı kopyalama, şablonu ayrı para kaynağı sayma.
