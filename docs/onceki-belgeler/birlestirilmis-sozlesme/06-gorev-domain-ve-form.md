# FL-06 — Görev kuralları, tekrar ve sıralı sorumluluk

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Kişisel ve ortak görevlerin saf kurallarını ve E01/E02 akışını belirgin biçimde kur.

## Bağlam
Gereksinim:UR-04/05; K-04-01…04/K-05-01…04; DR-06. Önkoşul:FL-00…04; ortak repository FL-07 ile bağlanır. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

HomeTask final alanları:id, title, personal, timing?, done, completedAt?, nextTaskId?, previousTaskId?, assignedTo?, claimedBy?, completedBy?, completedByName?, completionId?, rotationMemberIds?, rotationIndex?. TaskTiming dueDate DateTime ve repetition daily/weekly/null. Başlık trim1…500 UTF16; güvenli tekil id; kişisel ortak actor/rotation alanları kullanmaz. Backend tarihleri Timestamp, yerel JSON tarihleri ISO; eski optional alan yokluğu null, sahte yapan/history üretilmez.
Günlük/haftalık sonraki tarih planlanan saatten takvimde+1/+7 gün adımla tamamlamadan kesin ileri ilk tarih; completion anından yeni saat kurma. Gecikmiş bir iş için aradaki günlerin görevlerini doldurma yok; tek child. Ortak child.previousTaskId parent, parent.nextTaskId child. Tamamlanan kayıt düzenlenemez. Erteleme aynı id/sorumlu/sırayı korur. Tamamlama herhangi güncel üye olabilir; assignedTo planlanan, claimedBy geçici, completedBy gerçek actor. Completion claim temizler, child'a eski claim/yapan taşınmaz. Claim null→self; bırakma yalnız self→null; başkasını devralma yok.
Sıra yalnız tarihli günlük/haftalık ortak işte2…50 tekil aktif UID; index geçerli ve assignedTo=order[index]. Tamamlayan kim olursa olsun sonraki index=(eski+1)%uzunluk. Claim/erteleme ilerletmez. Eski inaktif UID geçmişte okunur, açık tamamlamadan önce kullanıcı düzeltir; sessiz atlama yok.
Undo: açık child tek atomik sonuçta kaldırılır, parent açılır ve eski planlanan sıra döner. Child tamamlandıysa ret; hata eylem yerinde. Child'da kullanıcı değiştirdiği başlık/tarih/tekrar veya açıkça kaldırdığı tarih korunur; değişmeyen otomatik tarih parent eski planına döner. Tekrar kapandıysa rotation temizlenir. Seçili görev silinince yalnız o görev silinir, komşu next/previous bağ ve gerekirse tekrar/sıra temizlenir, history kalır.
E01 Bugün: Merhaba+gerçek ad/kısa açıklama, ev veya kişisel alan etiketi, zil/rozet; Evimiz/Bana özel segmenti; gerçek bekleyen/tamamlanan sayıları, belirgin Yeni görev; bekleyen tarih artan/tarihsiz sonda, tamamlanan completedAt azalan. Bugün başlığı listeyi gizlice yalnız bugüne filtrelemez. Kartta daire tamamlama, başlık, sorumlu/üstlenen/yapan, tarih/tekrar/sıra, Ayrıntılar ve menü. E02 form başlık, tarih/saat aç-kapa, tekrar Tek sefer/Her gün/Her hafta; ortak nullable Sorumlu ve Dönüşümlü sıra picker. Picker aktif adlar, üye ekle/çıkar/yukarı-aşağı, Tamam/Vazgeç; kayıt Ekle/Kaydet ile. Mevcut görev kaynak değiştirilerek başka alana taşınmaz.

## Sıralı küçük promptlar

### P-FL-06.1 — Görev modeli ve alan codec sözleşmesi

```text
HomeTask/TaskTiming immutable modellerini yukarıdaki alan/tür/null/sınırlarla oluştur. Mutable üye listesini kopyala, sentinel edit temizleme/koyma ayrımı yap; kişisel JSON ile ortak wire dönüşümünü modelden ayır. Completed edit ve hatalı başlık/sıra girdisinin anlamlı domain hatasını tanımla.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-06 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-06.2 — Takvim ve planlanan sıra

```text
HomeTask/TaskTiming/TaskRules oluştur; sınır ve takvim hesabı saf Dart. Gecikmiş tarihten tek ileri occurrence, sıra wrap ve geçerli üye doğrulaması. Optional null temizleme ile eski değeri koruma ayrımını edit API'sinde açık yap.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-06 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-06.3 — Tamamlama, undo ve claim

```text
Tek liste dönüşümüyle parent/child, assignment/claim/actor ve undo kurallarını uygula. Kişisel dosya ve ortak wire farklılığını codec sorumluluğunda tut. completed child veya stale beklenen kayıt sessiz değiştirilmesin; onarılamayan girdi FormatException ile korunsun.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-06 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-06.4 — Görev ViewModel işlemleri

```text
TaskViewModel add/edit/delete/toggle/claim/release/ertele işlemlerini port ve tek liste dönüşümüyle koordine et. Busy/pending/loaded=false yazı kapısı ve stale beklenen kayıt karşılaştırması; başarılı save öncesi başarı yok. Sorumlu/üstlenen/gerçek yapan ve sonraki görev/sıra saf domain'den gelir.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-06 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-06.5 — E01/E02 ve sıra seçicisi

```text
Yukarıdaki Bugün kartları, alan segmenti/gerçek sayaç/zil ve görev formunu FL-01 bileşenleriyle bağla. Nullable tarih/tekrar/sorumlu ve sıra picker ekle/çıkar/yukarı-aşağı, Tamam/Vazgeç gerçek form tercihidir. Domain algoritmasını View'da tekrar etme; işlem hatası aynı eylemde görünür, kaydetme başarısızsa form ve girişler kalır.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-06 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-06.6 — Somut kural/UI testleri

```text
1Aralık09:30 günlük iş17Aralık10:00 tamamlanınca18Aralık09:30 tek child bekle; Ali sırası Saner tamamlayınca yapanSaner/sonrakiSaner; undo child değişiklikleri korunur, done-child ret; claim/ertele sıra sabit. Form iptal/boş başlık/stale kayıt,320 px/2x ve hata sonrası yeniden kaydı test et.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-06 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-06.1:** Gecikmiş günlük/haftalık completion yalnız bir sonraki gelecekteki kaydı üretir; planlanan saat korunur.
- **AC-FL-06.2:** Ali→Saner sırasında Saner Ali işini yaparsa gerçek yapanSaner, sonraki sorumluSaner; wrap doğru.
- **AC-FL-06.3:** Açık child undo ile kaldırılır; değiştirilmiş child tercihleri parent'a korunur; done child undo reddi görünür.
- **AC-FL-06.4:** Claim/release kendine ait ve completion ayrı; tarihi ertelemek yeni occurrence veya sıra ilerlemesi yapmaz.
- **AC-FL-06.5:** Boş/aşırı başlık, inaktif/tek/tekrarlı sıra veya tutarsız index kaydedilmez; completed edit ret.

## Çıktılar
- `lib/features/tasks/domain/`
- `lib/features/tasks/application/task_view_model.dart`
- `lib/features/tasks/presentation/`
- `test/task_rules_test.dart`
- `test/task_rotation_test.dart`
- `test/task_participation_test.dart`
- `test/personal_flows_test.dart`

## Kapsam dışı
Aylık görev tekrarları, otomatik inaktif kişi atlama, görev fotoğrafı, olmayan geçmişi oluşturma.
