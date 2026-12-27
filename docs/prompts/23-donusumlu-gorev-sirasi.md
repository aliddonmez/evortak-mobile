# EV-23 — Dönüşümlü görev sırası

22 Aralık 2026 · v1.0 · Koddan önce sözleşme. UR-04/05/12, K-05-01…04, KD-07…11 ve DR-06. Öğretmen PDD şartları öncelikli; Swift TaskRotation salt okunur referans. Kullanıcı DEV-024 otomatik ağ kabulünü geçti bildirdi. Mevcut TaskRules.nextTurn yeniden kullanılır, yeni ayrı algoritma kurulmaz.

### P-EV-23.1 — Sıra domain ve form sözleşmesi
Yalnız tarihli günlük/haftalık ortak görevde 2–50 benzersiz aktif üye sırası, geçerli index ve order[index]==assignedTo kabul et. Tamamlayan farklı olsa da planlanan index bir ilerler ve sarar; claim/erteleme ilerletmez. Eski formda sıra/index değişmişse stale ret. Undo önceki planlanan sıra/index'i geri getirir; child başlık/tarih/tekrar tercihleri korunur. Tekrar kapatılmışsa rotation temizlenir; bağımsız silmede komşu bağlantı ve rotation birlikte tutarlı kalır. Eski üye içeren kayıt geçmiş olarak okunur, completion için açık görevin sırası aktif üyelerle düzeltilir; kendiliğinden kullanıcı atlanmaz. AC-EV-23.1/2/3/4.

### P-EV-23.2 — Eski wire ve güvenli backend
Nullable optional rotationMemberIds/rotationIndex alanları; eski kayıtlar null okunur, malformed şema ret. Parent completion'da sıra/index sabit, child aynı order ve index+1, assignedTo yeni planlanan kişi; iki yönlü zincir ve revision atomikliği korunur. Backend list2…50/unique/active/index/assignee/repeat kapısını doğrular; atlanan kişi, sahte index, dış üye ve stale packet ret. Undo/delete cleanup tekrar kapatılınca rotation'ı temizler. Eski alanı olmayan belgelerde claim/release/completion yeni null alanlar yüzünden bozulmaz. AC-EV-23.1/2/3/5.

### P-EV-23.3 — Swift uyumlu küçük mevcut form
TaskEditor tarih+repeat açıkken Dönüşümlü sıra seçeneği; modalda sıraya üye ekle/çıkar/yukarı-aşağı ve Tamam/Vazgeç. Vazgeç formu değiştirmez; kayıt ancak Kaydet/Ekle ile gider. Sorumlu picker rotation listesiyle sınırlı ve index uyumlu; tekrar/tarih kapanınca rotation açıkça temizlenir. Kartta mevcut kişi etiketlerine ek planlanan sıra okunur. Widget SDK veya domain algoritması içermez; mevcut tasarım korunur, modal yeni bağımsız ekran sayılmaz. AC-EV-23.4/6.

### P-EV-23.4 — Hedefli kanıt ve yayın hazırlığı
Yalnız görev/domain/codec/editor/repeat/rotation ile ilgili testleri ve doğrudan demo task rules kontrollerini çalıştır; tüm uygulama regresyonunu otomatik başlatma. Analiz, normal imzalı native ve kişisel JSON koruma kontrolü; yeni production rules yayını somut kaynak/test sonucu hazırken açık yayın onayına sunulur. Yeni manuel kabul ayrı; gerçek iki cihaz yarış 8 bekleyeni kapanmaz. AC-EV-23.1…7.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-23.1 | 2–50 farklı aktif kişi+repeat/index/assignee tutarlı; farklı yapan planlanan sırayı bir ilerletir, wrap korunur |
| AC-EV-23.2 | Backend yanlış child/index/order/actor/üye ve eski revision'ı reddeder; tek atomik successor |
| AC-EV-23.3 | Undo/delete/tekrar kapatma links+rotation tutarlı; tamamlanmış child undo ret |
| AC-EV-23.4 | Claim/erteleme index'i ilerletmez; sıra değişmiş eski form reddedilir; eski üye completion öncesi açıkça düzeltilir |
| AC-EV-23.5 | Eski wire/null ek alanlar ve kişisel kayıt/DEV-024 retry korunur |
| AC-EV-23.6 | Modal üye seçimi/sıralama/iptal ve mevcut kart görünümü işlevsel, tek kişiyle kayıt yok |
| AC-EV-23.7 | Hedefli test/native/kişisel koruma kanıtı, yayın ve yeni manuel kabul ayrı; 15+15 şişirilmez |

Çıktılar: mevcut task domain/VM/codec/editor/page, küçük rotation picker, task rules, ilgili hedefli test ve PDD/kanıt. Yeni paket veya toplu göç yok; saat dilimi AK-06 politikası değiştirilmez. Finans ve bildirim ayrı kapsam; Swift canlı kaynakları değiştirilmez.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Dönüşümlü görev sırası.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-23.1, P-EV-23.2, P-EV-23.3, P-EV-23.4. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-23.1, AC-EV-23.2, AC-EV-23.3, AC-EV-23.4, AC-EV-23.5, AC-EV-23.6, AC-EV-23.7. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-025](../dogrulama/DEV-025.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-21 sonrası dönüşümlü sırada 2–50 tekil etkin üye gerekir. Başkası tamamlasa da sıra yalnız bir kez ilerler.

**Bağlam** · K-05-01 · K-05-02 · K-05-03 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-025](kayitlar/DEV-025-donusumlu-gorev-sirasi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-23.1 | [task_rules.dart](../../lib/features/tasks/domain/task_rules.dart), [home_task.dart](../../lib/features/tasks/domain/home_task.dart) |
| P-EV-23.2 | [shared_task_rules.dart](../../lib/features/tasks/domain/shared_task_rules.dart), [firestore.rules 823](../../firebase/firestore.rules#L823) |
| P-EV-23.3 | [task_rotation_picker.dart](../../lib/features/tasks/presentation/task_rotation_picker.dart) |
| P-EV-23.4 | [task_rotation_test.dart](../../test/task_rotation_test.dart), [check_task_rotation_rules.py](../../tool/check_task_rotation_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-025](../dogrulama/DEV-025.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Sıradan ayrılan üyeyi yeni göreve atama. İkiden az uygun üyede dönüşümü zorla sürdürme.
