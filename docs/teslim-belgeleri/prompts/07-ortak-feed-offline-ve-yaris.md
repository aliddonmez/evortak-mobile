# FL-07 — Ortak veri, offline kuyruk ve çakışma toparlanması

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Ortak görev/ürün listesinde sunucu tekilliğini ve geçici hata sonrası canlı toparlanmayı koru.

## Bağlam
Gereksinim:UR-03/04/05/06/12; DR-04/05/06. Önkoşul:FL-00…06. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

D05 households/{home}/tasks/{id}: id, title, done, completedAt Timestamp?, completedBy?, completedByName?, completionId?, dueAt Timestamp?, repetition daily/weekly/null, nextTaskId?, previousTaskId?, assignedTo?, claimedBy?, rotationMemberIds?, rotationIndex?,_revision int. personal field wire'a yazılmaz; client shared modeli personal=false. Bekleyen SDK snapshot'ında server completedAt null gelebilir; yalnız metadata.pending=true iken geçici kabul edilir, onaylı tamamlanmış kayıtta null reddedilir. completedByName gerçek actor'ın ev profil adı snapshot'ı veya null; keyfi başka isim değil. _state saklı teknik belge:schemaVersion1, revision pozitif int, optional historyTaskId String. D06 shopping de aynı koleksiyon mekanizmasını kullanır, kendi bağımsız _state yalnız schemaVersion/revision.
Her save ekranda görülen _revision tabanını herhangi await öncesi sabitler. Batch state+1, yalnız değişen belgelerde aynı yeni _revision, silinenler aynı state geçişi. Backend eski/eksik/yarım/alan sahte/çapraz ev yazı paketinin tamamını reddeder. Yeni snapshot'a sessiz rebase veya otomatik ikinci save yok. Completion tek parent+child+history bağlantısı getAfter ile; historyTaskId aynı görev, bir batch en çok bir complete/undo, toplu onarım sadece açık görevleri edit eder.
Live feed records/fromCache/pending/error taşır. Cache onay değildir; offline supported write SDK'nın kalıcı kuyruğudur. Pending süresince ikinci yazı kapalı.15 sn sonra sonsuz foreground çizgi yerine “Değişiklik cihazda bekliyor. Sunucu onayı henüz gelmedi.” mesajı; load/pull/retry mevcut in-flight kuyruğa bağlanır. Timeout iptal değildir; Kapat kuyruk yazısını geri almaz.
Ağ iOS NWPathMonitor salt sinyal; resumed ve online ipucu hızlandırır; aktif/pending modelde5→10→15 sn sınırlı tekrar reconnect. Aynı DB disable/enable single-flight, finally enable, mevcut yazı sonucunu bekle/server oku. Sinyal kaçsa takip sürer; background/dispose/ACK/ret/UID-home kaybında durur. Bağlantı var işareti backend onayı değildir.
Eşzamanlı local overlay geçici tutarsız parent/child snapshot yapabilir. Codec sıkı kalır; böyle FormatException'da geçersiz liste UI'dan gizlenir fakat canlı abonelik kalıcı kapatılmaz. Sonraki geçerli rollback/server feed loaded/pending'i toparlar; yalnız eski okuma hatası temizlenir, ayrı yazı reddi korunur. Gerçek SDK dinleme hatasında yeni abonelik/retry mümkün. Bu sözleşmede kısa geçici hata ekranı başarı değildir, kalıcı kilitlenme kabul edilmez.

## Sıralı küçük promptlar

### P-FL-07.1 — Revizyon repository ve backend

```text
LiveRecordRepository ve FirestoreRecordRepository<T> capability'lerini, iki tip codec'ini kur. Verified aynı home/member/current koşulu rules'ta; state exact+1 ve record schema/actor/zaman/parent-child geçişleri atomik. Arşiv erişimi FL-19'da yalnız read ekleyecek; burada recursive genel read açma.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-07 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-07.2 — Kuyruk ve yaşam döngüsü

```text
RecordViewModel ve coordinator'a metadata/15 sn/reconnect/backoff ayrımını ekle. Başlamış write kendi UID/home scope'unda kalsın; scope kaybında görünüm/route temizlensin. Geçersiz ara snapshot okuması listener'ı kapatmasın; terminal SDK hata yeni listen ile toparlansın. clearPersistence/queue purge veya otomatik yazı tekrarı kullanma.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-07 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-07.3 — Ret ve rollback testleri

```text
Gerçek task adapter→VM sınırında pending parent+local child, remote winner child ile tutarsız overlay, permission-denied, ardından geçerli tek winner feed sırasını üret. İkinci save yok, pending temiz, doğru child ve loaded=true bekle. Bozuk gerçek sunucu veri gizli/yazı kapalı, terminal listen restart, dispose geç olay ve görev/ürün offline yeniden açılışı test et.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-07 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-07.1:** Aynı revizyonda iki completion tek kazanan/tek history/tek child; kaybeden ret güncel sonucu ezmez.
- **AC-FL-07.2:** Offline kayıt onaylandı denmez;15 sn sonra sonsuz çizgi yok; internet geldiğinde elle retry zorunlu değil.
- **AC-FL-07.3:** Geçici parse/ret sonrası geçerli sunucu feed'i listeyi geri getirir; kalıcı loaded=false/pending ekranı kalmaz.
- **AC-FL-07.4:** UID/home kaybı eski listeyi/yazı sonucunu yeni scope'a taşımaz; kişisel JSON ve auth değişmez.
- **AC-FL-07.5:** Bozuk state/şema veya gerçek yetki kaybı boş başarı sayılmaz; retry yeni bir save üretmez.

## Çıktılar
- `lib/core/application/record_view_model.dart`
- `lib/features/household/data/firestore_record_repository.dart`
- `lib/features/household/data/firestore_connection_recovery.dart`
- `lib/app/network_recovery_coordinator.dart`
- `lib/app/shared_task_workspace.dart`
- `lib/app/shared_shopping_workspace.dart`
- `firebase/firestore.rules`
- `test/record_stream_recovery_test.dart`
- `test/offline_recovery_test.dart`
- `test/automatic_recovery_test.dart`
- `test/task_wire_backend_test.dart`
- `tool/check_task_rules.py`
- `tool/check_task_repeat_rules.py`
- `tool/check_task_rotation_rules.py`

## Kapsam dışı
Offline finans/davet/devir başarı kuyruğu; kullanıcı kuyruk temizleme; sınırsız arka plan Dart çalışması veya push garantisi.
