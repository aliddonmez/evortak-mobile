# FL-08 — Görev ayrıntısı ve gerçek gerçekleşme geçmişi

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Görev değişse/silinse de tutulmuş gerçek tamamlanma olayını ayrı ayrıntıda göster.

## Bağlam
Gereksinim:UR-04/05; K-05-06; DR-02/03/04. Önkoşul:FL-06/07. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

D08 households/{home}/taskCompletions/{eventID}, id=taskId_revision; tam alanlar id, taskId, title, assignedTo?, claimedBy?, completedBy, completedByName?, dueAt?, repetition?, rotationMemberIds?, rotationIndex?, completedAt, undoneAt?, undoneBy?, createdRevision, revision. due/completed/undo Firestore Timestamp, revision int. Create başlık ve planlanan actor alanları önceki görevden, yapan gerçek auth UID ve optional gerçek profil snapshot'ından; completedAt server request.time. Snapshot alanları immutable. Undo yalnız undoneAt/undoneBy/revision değiştirir, tekrar completion yeni eventID yaratır; history fiziksel silinmez. Eski kayıtta completionId yoksa bulunmayan olay/isim/tarih uydurma yok.
E12 görev kartındaki Ayrıntılar→ayrı sayfa: üst durum ve güçlü başlık; Sorumluluk kartı (Sorumlu/Üstlenen/Gerçek yapan), Plan kartı (tarih/tekrar/sıra), İşlemler kartı, gerçek geçmiş. History başlık ve yapan adını kayıttaki haliyle, diğer üye adlarını güncel eşlemeyle gösterdiğini açıkla. Ortak Görev geçmişi girişinde evde son100 olay, taskId seçilince o görevin saklanan tüm olayları. Silinmiş görevde history gösterilir ama düzenleme/completion eylemi yok; “Görev artık mevcut değil” açıklaması. Kişisel ayrıntıda yalnız yerel mevcut metadata; gerçek backend history varmış gibi görünmez.

## Sıralı küçük promptlar

### P-FL-08.1 — Atomik history yazısı ve rules

```text
Task repository completion/undo batch'ine history create/update ve parent completionId/state historyTaskId'yi ekle. History eksik, sahte actor/time/snapshot, serbest edit/delete, farklı home ve partial batch'i rules reddetsin. Legacy undo pointer yoksa sahte history yaratma.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-08 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-08.2 — History portu ve detay VM

```text
watch/loadHistory capability, katı codec, server sorgu ve pending/cache metadata; ev listesi completedAt desc limit100, taskId eşitlik tam geçmiş. TaskDetailViewModel görev+history bağlasın, scoped dispose/late sonuçları engellesin. Silinen göreve geçmişten dönülebilsin.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-08 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-08.3 — E12 ayrıntı arayüzü

```text
E12'yi güçlü başlık/durum, Sorumluluk, Plan, İşlemler ve gerçek Geçmiş kartlarıyla ayrı route olarak bağla. Silinen task'ta yalnız saklanan history ve kayıp kayıt açıklaması; kişiselde backend history iddiası yok. Ayrıntıdan tamamla/undo/claim/silme onayı aynı VM'ye gider; loading/error/legacy/320px/2x gerçek.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-08 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-08.4 — History bütünlüğü doğrulaması

```text
Rename→complete→undo→recomplete→delete senaryosunda snapshot başlığı ve event kimlikleri korunsun. Gerçek task adapter batch'i helper eklemeden demo rules'a gönder; eksik/forged history, lateUID, malformed ve completed-child undo retlerini test et. Silinmiş görev geçmişten açılabilsin.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-08 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-08.1:** Yeni completion görev+state+history aynı atomik geçiş; eksik history veya sahte actor backend reddi.
- **AC-FL-08.2:** Undo aynı olayı işaretler, recomplete yeni olay; görev adı değişimi/silme eski olayı değiştirmez.
- **AC-FL-08.3:** Eski tamamlanmış görevde history yoksa eksik geçmiş açıklaması vardır; uydurma kayıt yok.
- **AC-FL-08.4:** Ayrı route erişilir; taskId geçmişi tüm saklanan olayları, genel liste son100 sınırını dürüst gösterir.

## Çıktılar
- `lib/features/tasks/domain/task_completion.dart`
- `lib/features/tasks/domain/task_history_repository.dart`
- `lib/features/tasks/data/firestore_task_repository.dart`
- `lib/features/tasks/application/task_detail_view_model.dart`
- `lib/features/tasks/presentation/task_detail_page.dart`
- `firebase/firestore.rules`
- `test/task_history_repository_test.dart`
- `test/task_history_detail_test.dart`
- `test/task_wire_backend_test.dart`
- `tool/check_task_history_rules.py`

## Kapsam dışı
Geçmiş import ederek var olmayan olay üretme, task delete ile history kaskadı, bir geçmiş alt kartını ayrı ekran sayma.
