# EV-35 — Görev tamamlama gerçek istek düzeltmesi

23 Aralık 2026 · v1.0 · DEV-037; düzeltme kodundan önce. EV-34, UR-05, DR-03/04/07/08, AGENTS ve öğretmen PDD sözleşmesi geçerli. Yeni modül/ekran/yapı yok; gerçek veri silinmez.

### P-EV-35.1 — Birleşik istek ve neden
Mert'in Ali sorumlu dönüşümlü görevi tamamlamasını gerçek TaskRules → FirestoreTaskRepository.save → batch çıktısı ile demo backend üzerinde üret. Fixture helper isteğe pointer/history eklemesin. Eski tamamlanmış kayıtların bulunduğu listeyi ve profil adını dahil et. Geçmiş görünmesi aktif görevin varlığını kanıtlamaz; canlı kayıt okunamazsa belirsizliği açık bırak. AC-EV-35.1.

### P-EV-35.2 — Dar düzeltme ve koruma
Yalnız yeniden üretilebilen nedeni düzelt. Sorumlu/üstlenen/gerçek yapan ayrımı, atomik history, tekrar/sıra, legacy ve yetki korunsun. Geri alma ve yeniden tamamlama aynı birleşik yoldan doğrulansın. Reddedilen işlem veri kaybı veya başarı gibi sunulmasın. AC-EV-35.2/3.

### P-EV-35.3 — Kanıt ve teslim
Etkilenen hedefli Flutter/backend testleri ve analiz; rules değişirse ilgili görev/yetki regresyonu, yayın ve normal imzalı veri koruyan iOS güncellemesi. Gerçek sonuç tek DEV kaydında; kullanıcıya küçük tekrar paketi, sonraki modül yok. AC-EV-35.4.

| Kabul | Ölçülebilir koşul |
|---|---|
| AC-EV-35.1 | Gerçek adaptörün tam batch'i helper ile değiştirilmeden demo backend'de denenir; önceki boşluk açık |
| AC-EV-35.2 | Mert Ali'nin sıralı görevini tamamlar; sonraki sıra ve gerçek yapan/history doğru; undo/recomplete atomik |
| AC-EV-35.3 | Legacy/ilgisiz kayıt ve yetki korunur; sahte/eksik history ve stale ret sürer |
| AC-EV-35.4 | Gerçek test/analiz/native/yayın durumu, veri koruma ve belirsiz aktif görev durumu dürüst kaydedilir |

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Görev tamamlama gerçek istek düzeltmesi.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-35.1, P-EV-35.2, P-EV-35.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-35.1, AC-EV-35.2, AC-EV-35.3, AC-EV-35.4. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-037](../dogrulama/DEV-037.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-34 sonrasında gerçek adaptörün ürettiği paketi denetle. Eski kayıtta eksik geçmişi uydurma.

**Bağlam** · K-05-06 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-037](kayitlar/DEV-037-gorev-gercek-istek-duzeltmesi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-35.1 | [task_wire_backend_test.dart](../../test/task_wire_backend_test.dart) |
| P-EV-35.2 | [firestore_task_repository.dart](../../lib/features/tasks/data/firestore_task_repository.dart), [firestore.rules 823](../../firebase/firestore.rules#L823) |
| P-EV-35.3 | [task_history_repository_test.dart](../../test/task_history_repository_test.dart), [check_task_history_rules.py](../../tool/check_task_history_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-037](../dogrulama/DEV-037.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Eksik geçmiş yazısını başarılı sayma. Geçmişsiz eski göreve sahte gerçekleşme oluşturma.
