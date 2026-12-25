# FL-02 — Kişisel kalıcılık ve hesap kapsamı

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Guest/hesap kişisel görev ve ürünlerini kayıpsız ve ayrı sakla.

## Bağlam
Gereksinim:UR-01/04/06/12; DR-06. Önkoşul:FL-00/01. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

RecordRepository<T>: async load/save; ayrı live/recoverable yetenekleri ortak backend fazında gelir. JSON dosyası {version:1, records:[Map…]}; root application support/guest ve accounts/<base64url UID>, her alanda tasks-v1.json/shopping-v1.json. UID kodlama şifreleme değildir. DeviceEmailHistory aynı sürümde recent-emails-v1.json; en çok5 trim/case-insensitive tekil adres, son kullanılan önce. Parola/token saklanmaz.
Kişisel HomeTask JSON: id, title, personal:true, dueDate ISO8601 veya null, repetition daily/weekly/null, done, completedAt ISO/null, nextTaskId, assignedTo, claimedBy, completedBy, completedByName, rotationMemberIds, rotationIndex nullable. completionId/previousTaskId ortak wire alanıdır; eski yerel şema buna zorlanmaz. Kişisel ShoppingItem yalnız id, name, quantity, purchased. Her kayıt kimliği tekil, bozuk/tür/sürüm uyuşmazlığı boş liste sayılmaz.

## Sıralı küçük promptlar

### P-FL-02.1 — Atomik dosya deposu

```text
JsonFileRepository codec portlarını oluştur. Ana dosya varsa onu oku, yoksa .bak, ikisi yoksa ilk boş açılış. Bozuk mevcut ana dosyada sessiz yedek/boş dönüş yok. .tmp flush→eski ana .bak→.tmp ana; son rename hatasında eski dosyayı geri getir. Başarılı commit sonrası yedek temizleme hatasını kayıt başarısızlığı gibi sunma.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-02 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-02.2 — Kayıt ViewModel durumu

```text
RecordViewModel loaded/busy/error/records yönetsin; yerel save başarılı olmadan görünür kaydı değiştirmesin. Okuma hatasında yazma kapansın. Ortak live metadata yeteneği sonradan FL-07 ile eklenecek; yerel save sözleşmesi aynı kalsın.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-02 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-02.3 — Kişisel UID kaynağı ve adres geçmişi

```text
LocalPersonalModels/PersonalWorkspace guest veya hazır UID için görev/ürün modellerini birlikte seçsin; eski scope dispose edilsin, geç Future yeni scope'u geri getirmesin. E-posta geçmişi en çok5 tekil adres, bozuk okuma Auth'u engellemeden yazmayı durdursun. Guest ve hesap verileri otomatik taşınmasın.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-02 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-02.4 — Gerçek geçici dosya testleri

```text
Sentetik temp dosyalarda yeniden açılış, bozuk ana, bilinmeyen sürüm, ana yokken yedek, başarısız rename/VM rollback testleri kur. İki UID ve guest'in ayrı dosyalarını, açık formdaki geç sonucu ve adres geçmişinin5 sınırını doğrula; gerçek cihaz dosyalarını fixture yapma.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-02 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-02.1:** A kaydı B/guest listesine görünmez; çıkışta guest eski kayıtları geri gelir, otomatik aktarım yok.
- **AC-FL-02.2:** Bozuk ana baytları değişmeden korunur ve loaded=false; kaydet kapalı, açık hata/yenile vardır.
- **AC-FL-02.3:** Yazma reddi eski görünür done/purchased ve dosyayı korur; yeni repository aynı başarılı kaydı okur.
- **AC-FL-02.4:** Geçmişten adres silmek hesabı silmez; geç A sonucu B ekranını değiştirmez.

## Çıktılar
- `lib/core/data/json_file_repository.dart`
- `lib/core/application/record_view_model.dart`
- `lib/app/personal_workspace.dart`
- `lib/features/account/data/`
- `test/local_repository_test.dart`
- `test/view_models_test.dart`
- `test/personal_workspace_test.dart`

## Kapsam dışı
Kişisel bulut senkronu, otomatik guest taşıma, gerçek veri temizleme, dosya yolunu güvenlik şifrelemesi sayma.
