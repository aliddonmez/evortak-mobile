# FL-12 — Tam kuruş ve bağımsız pay hesaplayıcı

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Para ve eşit/özel payı kayan nokta hatası olmadan hesapla; önizlemeyi borçtan ayır.

## Bağlam
Gereksinim:UR-07; K-07-01/02; DR-06. Önkoşul:FL-00/01/04. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

TRY tutar int kuruş, üst sınır9007199254740991. Dış boşluk trim; virgül veya nokta ile en fazla2 ondalık; binlik ayırıcı, işaret/üs/NaN/sonsuz ve üçüncü ondalık ret, sessiz yuvarlama yok. Total>0; özel kişi payı0 olabilir, negatif olamaz. Gruplanmış liste toplamında BigInt kullan; taşma/bozuk değer başarı sayılmaz. Eşit paylaşım div/mod, kalan kuruşlar ekranda gösterilen seçili katılımcı sırasının başından birer; özel paylar tam total, eksik/fazla/ilgisiz/tekrarlı kişi ret.
E08 ayrı Paylaşımı hesapla sayfası Masraflar/Evim aracından: gerçek aktif ev üyeleri mevcut sırada ilk seçili, toplam, eşit/özel seçimi, katılımcı seçimi ve özel paylar, Hesapla. Sonuç her kişinin adı/pay ve toplam; ekranda bunun kaydedilmiş gider/borç olmadığı açık. Girdi değişimi eski sonucu temizler; üyelik/sıra/ad değişimi sonucu geçersiz kılar. Yeni üye açık seçime sessiz eklenmez; ayrılan kişi seçilemez. UID/home kaybı sonuç/kişileri gizler.

## Sıralı küçük promptlar

### P-FL-12.1 — Saf para ve dağıtım

```text
TryMoney ve ExpenseSplit oluştur. Parse/format hesapları integer işlemleriyle; immutable sıralı paylar/cumulative toplamı üret. Aynı girdi aynı sıra aynı sonucu vermeli; UI hesabı tekrar etmesin.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-12 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-12.2 — Pay önizleme ViewModel

```text
Gerçek ev üyeleri/alan değişimini izleyen geçici önizleme VM'si oluştur. Kaynak sıra/üyelik/ad değişince sonucu sil; kullanıcı seçimleri yeni üyeyle kendiliğinden genişlemesin. Hesapla yalnız domain fonksiyonudur, repository gider yazısı yok.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-12 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-12.3 — E08 pay hesaplayıcı

```text
Yukarıdaki toplam/eşit-özel/katılımcı/özel pay/sonuç düzenini FL-01 form diliyle oluştur. Sonucun yalnız önizleme olduğunu göster; girdi değişimi eski sonucu kaldırır, hata girişleri korur, geri/iptal yazmaz.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-12 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-12.4 — Para sınır testleri

```text
100 TL üç kişi,1 kuruş üç kişi,900 TL özel500/200/200, toplam taşması/üç ondalık ve üye değişiminde stale önizlemeyi test et.320 px/2x, uzun isim ve klavye; backend kaydı yaratılmadığını doğrula.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-12 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-12.1:** 100,00 TL Ali/Saner/Mert→33,34/33,33/33,33; toplam tam100,00.
- **AC-FL-12.2:** 900 TL için500/200/200 kabul;499/200/200 veya negatif/ilgisiz pay ret; sıfır pay mümkün.
- **AC-FL-12.3:** 1,234/1.234/1e3 ve binlik ayırıcı reddi; tutar sessiz yuvarlanmaz.
- **AC-FL-12.4:** E08 Hesapla/geri/scope değişimi gider/borç yazmaz; stale sonuç gösterilmez.

## Çıktılar
- `lib/features/expenses/domain/expense_split.dart`
- `lib/features/expenses/application/expense_planner_view_model.dart`
- `lib/features/expenses/presentation/expense_planner_page.dart`
- `test/expense_planner_test.dart`

## Kapsam dışı
Banka ödemesi, faiz/kur/döviz, önizlemeden otomatik tahakkuk.
