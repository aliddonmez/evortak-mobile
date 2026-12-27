# EvOrtak — Flutter prompt, kabul, kod ve test izlenebilirliği

Sürüm: 2.2 · 20 Aralık 2026 · DEV-018 güncel denetimi. 39 lib/84 test/93 AC; geçmiş ekler tarihleriyle korunur. Güncel Flutter sözleşmelerinin tekil eşleştirmesi. Mevcut P/AC kimlikleri korundu; başlangıç EV-00 ve eksik ayrıntı kriterleri eklendi. Swift referansının henüz taşınmamış kısımları ayrıca sınıflandırılır.

## Kanıtın anlamı

- **Test:** Aşağıdaki gerçek test tanımının ilgili assertion'ı. DEV-014 güncel koşumunda eski 52 + yeni 19 = 71/71 geçti; ayrı demo rules harness 52/52 geçti.
- **Kaynak incelemesi:** Kodda davranış incelendi; otomatik veya canlı test değildir.
- **Manuel bildirim:** Kişisel kabul ve dokuz hesap testi kullanıcı bildirimi; asistanın bu tur yeni bir gerçek hesap testi yaptığı iddiası değildir.
- **Plan/engel/referans:** Çalışan Flutter uygulamasının kanıtı değildir.

Kaynak/test başlıkları sırf etiket için değiştirilmedi. Öğretmenin P/AC önek yöntemi burada dış eşleştirmeyle uygulanır: aşağıdaki kimlikler gerçek dosya ve satırlara gider. Yeni davranış değişikliklerinde uygun P/AC açıklaması ayrıca eklenir.

## Alt prompt → Flutter çıktı yolları

Her kümenin Çıktılar bölümü izin verilen dosyaları ve testleri listeler. P metni somut alan/işlem/sınırı belirtir; bu tablo dosya sorumluluğunu açıklar.

| Küme ve alt promptlar | Gerçek kod çıktıları | Durum |
|---|---|---|
| [EV-00](../prompts/00-flutter-proje-baslangici.md) — P-EV-00.1, P-EV-00.2, P-EV-00.3, P-EV-00.4 | [pubspec.yaml](../../pubspec.yaml), [main.dart](../../lib/main.dart), [evortak_app.dart](../../lib/app/evortak_app.dart) | Flutter uygulama kapsamı |
| [EV-01](../prompts/01-mimari.md) — P-EV-01.1, P-EV-01.2 | [main.dart](../../lib/main.dart), [firebase_startup.dart](../../lib/app/firebase_startup.dart), [personal_workspace.dart](../../lib/app/personal_workspace.dart) | Flutter uygulama kapsamı |
| [EV-02](../prompts/02-gorev-domain.md) — P-EV-02.1, P-EV-02.2, P-EV-02.3, P-EV-02.4 | [home_task.dart](../../lib/features/tasks/domain/home_task.dart), [task_rules.dart](../../lib/features/tasks/domain/task_rules.dart), [task_view_model.dart](../../lib/features/tasks/application/task_view_model.dart), [shopping_item.dart](../../lib/features/shopping/domain/shopping_item.dart) | Flutter uygulama kapsamı |
| [EV-03](../prompts/03-yerel-veri.md) — P-EV-03.1, P-EV-03.2, P-EV-03.3 | [json_file_repository.dart](../../lib/core/data/json_file_repository.dart), [record_view_model.dart](../../lib/core/application/record_view_model.dart), [personal_workspace.dart](../../lib/app/personal_workspace.dart), [session_app.dart](../../lib/app/session_app.dart) | Flutter uygulama kapsamı |
| [EV-04](../prompts/04-gorev-arayuzu.md) — P-EV-04.1, P-EV-04.2, P-EV-04.3 | [task_view_model.dart](../../lib/features/tasks/application/task_view_model.dart), [task_editor.dart](../../lib/features/tasks/presentation/task_editor.dart), [task_page.dart](../../lib/features/tasks/presentation/task_page.dart), [record_page.dart](../../lib/core/presentation/record_page.dart) | Flutter uygulama kapsamı |
| [EV-05](../prompts/05-alisveris.md) — P-EV-05.1, P-EV-05.2, P-EV-05.3 | [shopping_item.dart](../../lib/features/shopping/domain/shopping_item.dart), [shopping_view_model.dart](../../lib/features/shopping/application/shopping_view_model.dart), [shopping_page.dart](../../lib/features/shopping/presentation/shopping_page.dart) | Flutter uygulama kapsamı |
| [EV-06](../prompts/06-gorsel-uyum.md) — P-EV-06.1, P-EV-06.2 | [swift_style.dart](../../lib/app/swift_style.dart), [evortak_app.dart](../../lib/app/evortak_app.dart), [account_page.dart](../../lib/features/account/presentation/account_page.dart) | Flutter uygulama kapsamı |
| [EV-07](../prompts/07-firebase-ortami.md) — P-EV-07.1, P-EV-07.2 | [firebase_runtime.dart](../../lib/core/data/firebase_runtime.dart), [firebase_startup.dart](../../lib/app/firebase_startup.dart), [firebase_auth_repository.dart](../../lib/features/account/data/firebase_auth_repository.dart) | Flutter uygulama kapsamı |
| [EV-08](../prompts/08-hesap.md) — P-EV-08.1, P-EV-08.2, P-EV-08.3, P-EV-08.4, P-EV-08.5, P-EV-08.6 | [account.dart](../../lib/features/account/domain/account.dart), [auth_repository.dart](../../lib/features/account/domain/auth_repository.dart), [firebase_auth_repository.dart](../../lib/features/account/data/firebase_auth_repository.dart), [device_email_history.dart](../../lib/features/account/data/device_email_history.dart), [account_view_model.dart](../../lib/features/account/application/account_view_model.dart), [account_page.dart](../../lib/features/account/presentation/account_page.dart) | Flutter uygulama kapsamı |
| [EV-09](../prompts/09-ev-backend.md) — P-EV-09.1, P-EV-09.2 | Tasarım belgesi; Flutter ev/backend kodu yok | Belge/plan/engel; uygulandı sayılmaz |
| [EV-10](../prompts/10-test-kalite.md) — P-EV-10.1, P-EV-10.2 | Bu belge, kabul matrisi ve doğrulama kayıtları | Belge/plan/engel; uygulandı sayılmaz |
| [EV-11](../prompts/11-eposta-markasi.md) — P-EV-11.1, P-EV-11.2 | DEV-010; konsol şablon değişimi engelli | Belge/plan/engel; uygulandı sayılmaz |
| [EV-12](../prompts/12-swift-ev-davet.md) — P-EV-12.1, P-EV-12.2, P-EV-12.3 | Swift ev/davet referansı; Flutter dosyası yok | Belge/plan/engel; uygulandı sayılmaz |
| [EV-13](../prompts/13-swift-ortak-veri.md) — P-EV-13.1, P-EV-13.2, P-EV-13.3 | Swift ortak veri referansı; Flutter adaptörü yok | Belge/plan/engel; uygulandı sayılmaz |
| [EV-14](../prompts/14-swift-hatirlatma.md) — P-EV-14.1, P-EV-14.2 | Swift yerel hatırlatma referansı; Flutter planlayıcısı yok | Belge/plan/engel; uygulandı sayılmaz |

## Her AC için somut kanıt ve sınır

| Kriter | Beklenti | Gerçek test / kontrol | Kapsam sınırı |
|---|---|---|---|
| [AC-EV-00.1](../prompts/00-flutter-proje-baslangici.md) | Paket adı evortak_mobile, ürün adı EvOrtak; iOS/Android iskeleti mevcut; ilk çalışma kanıtı iOS'a ait. | Test koşumu yok / aşağıdaki kontrol türü | Kaynak/kurulum incelemesi + DEV-001 iOS tarihsel kanıtı; Android koşumu yok. |
| [AC-EV-00.2](../prompts/00-flutter-proje-baslangici.md) | Kişisel veri erişim paketleri ve test araçları kilit dosyasında izlenebilir; Auth sonradan eklenen faz olarak ayrılır. | Test koşumu yok / aşağıdaki kontrol türü | pubspec/lock ve DEV-007/009 değişim kayıtları incelendi; ilk faza Auth geriye taşınmadı. |
| [AC-EV-00.3](../prompts/00-flutter-proje-baslangici.md) | Katmanlar ayrı; ilk görev/alışveriş kabuğu ve ViewModel girişleri var; güncel Hesabım sonradan eklenmiş üçüncü sekme. | [T-PF-02](../../test/personal_flows_test.dart#L53), [T-AP-02](../../test/account_page_test.dart#L84) | Güncel kabuk/folder/constructor incelemesi ve widget alt akışları; ilk fazın iki sekmesi DEV-001/002 bağlamıdır. |
| [AC-EV-00.4](../prompts/00-flutter-proje-baslangici.md) | İlk ve güncel doğrulama kanıtları kendi tarih/kapsamıyla kayıtlı; test koşulmadan geçti denmez. | Test koşumu yok / aşağıdaki kontrol türü | DEV-001 (22 test) → DEV-009 (52 test) gerçek geçmişi; yeni uygulama koşumu yapılmadı. |
| [AC-EV-01.1](../prompts/01-mimari.md) | SDK beklenirken kişisel listeler henüz açılmaz; başarıda uygulama açılır. | [T-FS-01](../../test/firebase_startup_test.dart#L10) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-01.2](../prompts/01-mimari.md) | Başlangıç hatasında yeniden deneme sunulur; kişisel devam Auth oturumu açmaz. | [T-FS-02](../../test/firebase_startup_test.dart#L25), [T-FS-03](../../test/firebase_startup_test.dart#L50), [T-AV-14](../../test/account_view_model_test.dart#L235) | FS testleri retry/devam sunumunu; AV14 fallback VM davranışını kanıtlar. Builder(false)→adaptör seçimi main kaynak incelemesidir. |
| [AC-EV-01.3](../prompts/01-mimari.md) | View dosyaları somut veri kaynağını seçmez; bağımlılıklar başlangıçta bağlanır. | Test koşumu yok / aşağıdaki kontrol türü | main, LocalPersonalModels ve presentation import/işlem incelemesi; otomatik mimari testi değildir. |
| [AC-EV-02.1](../prompts/02-gorev-domain.md) | Erteleme kimliği ve sırayı korur, yeni tekrar üretmez. | [T-VM-03](../../test/view_models_test.dart#L39) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-02.2](../prompts/02-gorev-domain.md) | Tamamlama ve izinli geri alma tek açık tekrarı oluşturur/kaldırır. | [T-TR-04](../../test/task_rules_test.dart#L47) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-02.3](../prompts/02-gorev-domain.md) | Sonraki tekrar tamamlandıysa geri alma reddedilir. | [T-TR-05](../../test/task_rules_test.dart#L70) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-02.4](../prompts/02-gorev-domain.md) | Gerçek yapan planlanan sorumludan farklı olabilir; dönüşüm sırası planlanan sorumluya göre ilerler. | [T-TR-07](../../test/task_rules_test.dart#L114), [T-TR-08](../../test/task_rules_test.dart#L156) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-02.5](../prompts/02-gorev-domain.md) | Açık tekrarda kapatılan tarih/tekrar veya değiştirilen başlık geri alındığında korunur. | [T-VM-07](../../test/view_models_test.dart#L99), [T-VM-08](../../test/view_models_test.dart#L127), [T-LR-05](../../test/local_repository_test.dart#L73) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-02.6](../prompts/02-gorev-domain.md) | 1 Aralık 09:30 günlük iş 17 Aralık 10:00 tamamlanırsa sonraki tarih 18 Aralık 09:30; yıl sınırında haftalık takvim ve eşit an ileri adımı korunur. | [T-TR-01](../../test/task_rules_test.dart#L13), [T-TR-02](../../test/task_rules_test.dart#L24), [T-TR-03](../../test/task_rules_test.dart#L34) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-02.7](../prompts/02-gorev-domain.md) | Sonraki kaydı silmek önceki nextTaskId/tekrar bağını keser; geri alma kendiliğinden yeni tekrar üretmez. | [T-TR-06](../../test/task_rules_test.dart#L90) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-02.8](../prompts/02-gorev-domain.md) | Tekrarlı/eksik/aktif olmayan üyeli veya assignedTo ile tutarsız sıra reddedilir. | [T-TR-09](../../test/task_rules_test.dart#L166) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-02.9](../prompts/02-gorev-domain.md) | Üstlenme sorumlu/sırayı korur; başkası bırakamaz; kişisel görevi üstlenme reddedilir. | [T-TR-10](../../test/task_rules_test.dart#L193) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-02.10](../prompts/02-gorev-domain.md) | HomeTask/TaskTiming ve ShoppingItem alanları 04 sözlüğüyle eşleşir; mevcut dosya okuması kimlik, trim başlık ve repetition değerini korur. Tam alan round-trip ayrı kontrol kapsamıdır. | [T-LR-01](../../test/local_repository_test.dart#L22) | LR01 kimlik/trim başlık/repetition assertion içerir; bütün optional alanların tam round-trip testini içermez. Alanların geri kalanı model incelemesidir. |
| [AC-EV-03.1](../prompts/03-yerel-veri.md) | Dosyaya kaydedilen kayıt yeni repository örneğiyle yeniden okunabilir. | [T-LR-01](../../test/local_repository_test.dart#L22) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-03.2](../prompts/03-yerel-veri.md) | Bozuk veri ve desteklenmeyen sürüm hata verir; ana dosya yokken geçerli yedek okunabilir. | [T-LR-02](../../test/local_repository_test.dart#L41), [T-LR-03](../../test/local_repository_test.dart#L56), [T-LR-04](../../test/local_repository_test.dart#L62) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-03.3](../prompts/03-yerel-veri.md) | Yazma başarısızsa ViewModel kayıt ve tamamlanma durumunu değiştirmez. | [T-VM-01](../../test/view_models_test.dart#L10), [T-VM-06](../../test/view_models_test.dart#L84), [T-VM-09](../../test/view_models_test.dart#L159) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-03.4](../prompts/03-yerel-veri.md) | Gerçek dosyalarda guest, A, B ayrıdır; çıkış guest verisini geri açar. | [T-PW-01](../../test/personal_workspace_test.dart#L29) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-03.5](../prompts/03-yerel-veri.md) | Hesap değişiminde açık eski form yeni hesaba kayıt yazamaz. | [T-AP-03](../../test/account_page_test.dart#L132), [T-PW-01](../../test/personal_workspace_test.dart#L29) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-03.6](../prompts/03-yerel-veri.md) | Bozuk arşivde loaded=false olur, yeni save reddedilir ve bozuk ana dosyanın baytları değişmez. | [T-LR-02](../../test/local_repository_test.dart#L41) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-03.7](../prompts/03-yerel-veri.md) | A kaynağının gecikmiş okuması B seçimini geri getirmez; session stream hatasında modeller gizlenir. | [T-PW-02](../../test/personal_workspace_test.dart#L84) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-04.1](../prompts/04-gorev-arayuzu.md) | Boş başlık kaydedilmez; geçerli kişisel görev oluşturulur. | [T-VM-04](../../test/view_models_test.dart#L60), [T-PF-02](../../test/personal_flows_test.dart#L53) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-04.2](../prompts/04-gorev-arayuzu.md) | Tamamlanan görev düzenlenemez; izinli geri alma sonrası düzenlenebilir. | [T-VM-02](../../test/view_models_test.dart#L26) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-04.3](../prompts/04-gorev-arayuzu.md) | Geri alma reddi ve kaydetme hatası kullanıcıya görünür; yeniden deneme mümkündür. | [T-PF-03](../../test/personal_flows_test.dart#L114), [T-PF-05](../../test/personal_flows_test.dart#L200) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-04.4](../prompts/04-gorev-arayuzu.md) | Görev formu dar ekranda kullanılabilir; görev klavye/iptal kapsamı otomatik assertion ile ayrıca ayrılır. | [T-PF-02](../../test/personal_flows_test.dart#L53) | T-PF-02 görevde 320 genişliği kapsar. Görev editörünün klavye/iptal davranışı kaynak ve genel kullanıcı bildirimi; T-PF-01 yalnız ürün formu klavye testidir. |
| [AC-EV-04.5](../prompts/04-gorev-arayuzu.md) | Bekleyen görevler tarih artan/tarihsiz sonda, tamamlananlar completedAt azalan sıralanır. | Test koşumu yok / aşağıdaki kontrol türü | TaskViewModel pending/completed getter kaynak incelemesi. Tarihsizler/eşit tarih/sıralama için doğrudan otomatik assertion yok. |
| [AC-EV-04.6](../prompts/04-gorev-arayuzu.md) | Görev formunda Vazgeç kaydetme çağırmadan kapanır; görev silme onayı iptali değişiklik yapmaz. | Test koşumu yok / aşağıdaki kontrol türü | TaskEditor Vazgeç ve RecordActions silme onayı kaynak incelemesi; kişisel manuel kabul genel kullanıcı bildirimi. Bu iki görev iptal yolu için özel widget assertion yok. |
| [AC-EV-05.1](../prompts/05-alisveris.md) | Alındı/yine lazım geçişi kimlik ve miktarı korur. | [T-VM-05](../../test/view_models_test.dart#L70), [T-PF-02](../../test/personal_flows_test.dart#L53) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-05.2](../prompts/05-alisveris.md) | Klavye açıkken ürün formu genişler; iptal kayıt oluşturmaz. | [T-PF-01](../../test/personal_flows_test.dart#L12) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-05.3](../prompts/05-alisveris.md) | Kişisel ürünler ortak sekmede gösterilmez. | [T-PF-04](../../test/personal_flows_test.dart#L148) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-05.4](../prompts/05-alisveris.md) | Boş veya 200 UTF-16 birimini aşan miktar yazılmaz; alındı kaydının save hatasında önceki purchased korunur. | [T-VM-06](../../test/view_models_test.dart#L84) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-05.5](../prompts/05-alisveris.md) | Ürün edit aynı kimlik/purchased bilgisini korur; silme onayı seçili kaydı kaldırır ve iptal dokunmaz. | Test koşumu yok / aşağıdaki kontrol türü | ShoppingViewModel.saveItem/delete ve RecordActions kaynak incelemesi; kişisel manuel kabul kullanıcı bildirimi. Ürün edit/delete onay yolları için ayrı otomatik assertion yok. |
| [AC-EV-06.1](../prompts/06-gorsel-uyum.md) | Kişisel/ortak görünüm geçişinde kişisel kayıtlar ortak içerikte görünmez. | [T-PF-04](../../test/personal_flows_test.dart#L148) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-06.2](../prompts/06-gorsel-uyum.md) | Hesap formu dar ekranda açılır ve sekmeler/form doğrulaması çalışır. | [T-AP-01](../../test/account_page_test.dart#L17) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-06.3](../prompts/06-gorsel-uyum.md) | Görsel eşlik yalnız gerçek referans ve cihaz kanıtıyla kabul edilir. | Test koşumu yok / aşağıdaki kontrol türü | Tam piksel eşlik ve bütün koşullu görünümler tamamlanmadı. Cam alt çubuk ve tarih seçici farkları 05 belgesinde açık. |
| [AC-EV-06.4](../prompts/06-gorsel-uyum.md) | Güncel kabuk Türkçe, Bugün/Alışveriş/Hesabım sekmeleri ve IndexedStack kullanır; aynı kaynağın sekme geçişi ViewModel kayıtlarını sıfırlamaz. | [T-PF-02](../../test/personal_flows_test.dart#L53), [T-AP-01](../../test/account_page_test.dart#L17), [T-AP-02](../../test/account_page_test.dart#L84) | Sekme ve kayıt sonrası görünürlük widget alt akışları + EvOrtakApp IndexedStack kaynak incelemesi; bütün sekme durumlarını kapsayan bağımsız test iddiası yok. |
| [AC-EV-07.1](../prompts/07-firebase-ortami.md) | SDK hatası yeniden deneme veya açıkça kişisel devam durumuna gider. | [T-FS-02](../../test/firebase_startup_test.dart#L25), [T-FS-03](../../test/firebase_startup_test.dart#L50) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-07.2](../prompts/07-firebase-ortami.md) | iOS çalışma zamanı için normal imzalı derleme/başlangıç kanıtı bulunur. | Test koşumu yok / aşağıdaki kontrol türü | DEV-009 normal imza, entitlements, kurulum, Core başlangıcı ve dosya koruma kaydı. Bugün native build/cihaz koşumu yapılmadı. |
| [AC-EV-07.3](../prompts/07-firebase-ortami.md) | Android ve online CRUD doğrulanmadı olarak ayrı kalır. | Test koşumu yok / aşağıdaki kontrol türü | DR/Android/Firestore kapsamı kaynak ve belge incelemesiyle açık tutuldu; uygulama testi değildir. |
| [AC-EV-07.4](../prompts/07-firebase-ortami.md) | Core ve Auth adaptörü yalnız beklenen Flutter proje kimliğiyle bağlanır; SDK seçenekleri ve plist yerel kurulum gerektirir. | Test koşumu yok / aşağıdaki kontrol türü | initializeFirebase/FirebaseAuthRepository proje kontrolü kaynakta var. Fake initialize hatası gerçek SDK yanlış-hedef entegrasyon testine eşit değildir. |
| [AC-EV-08.1](../prompts/08-hesap.md) | Boş/geçersiz/eşleşmeyen kayıt girdileri backend çağırmaz; Unicode karakter sayımı korunur. | [T-AV-01](../../test/account_view_model_test.dart#L24), [T-AV-03](../../test/account_view_model_test.dart#L71), [T-AP-01](../../test/account_page_test.dart#L17) | AV01 geçersiz e-posta/kısa ve eşleşmeyen parola; AV03 Unicode sınırı; AP01 form reddi. Her boş parola/regex sınır girdisi ayrı test edilmiş sayılmaz. |
| [AC-EV-08.2](../prompts/08-hesap.md) | İstek beklerken ikinci giriş gönderilmez; başarısız çıkış mevcut hesabı korur. | [T-AV-06](../../test/account_view_model_test.dart#L116) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-08.3](../prompts/08-hesap.md) | Geç gelen hesap sonucu ve yenileme hatası farklı hesabın durumunu değiştirmez. | [T-AV-07](../../test/account_view_model_test.dart#L139), [T-AV-09](../../test/account_view_model_test.dart#L159), [T-AV-12](../../test/account_view_model_test.dart#L212) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-08.4](../prompts/08-hesap.md) | Formlar, doğrulama ve çıkış iptali widget testleriyle kapsanır. | [T-AP-01](../../test/account_page_test.dart#L17), [T-AP-02](../../test/account_page_test.dart#L84), [T-AP-04](../../test/account_page_test.dart#L180) | AP01 kayıt/mod/sekme/parola; AP02 kayıt mesajı; AP04 doğrulama/çıkış/iptal. Bütün ağ/SDK durumları fake widget testinde yok. |
| [AC-EV-08.5](../prompts/08-hesap.md) | Canlı kayıt/doğrulama/yeniden açılış/yanlış parola/sıfırlama/iki hesap kabulü ayrı tamamlanır. | Test koşumu yok / aşağıdaki kontrol türü | 20 Aralık dokuz test kullanıcı bildirimiyle geçti: verified/restore/reset/ikinci hesap dahil. Asistanın yeni cihaz koşumu değildir. |
| [AC-EV-08.6](../prompts/08-hesap.md) | Kayıt başarılı ama doğrulama gönderimi hatalıysa hesap korunur; yeniden gönderme ve refresh ile güncelleme mümkündür. | [T-AV-04](../../test/account_view_model_test.dart#L81), [T-AV-05](../../test/account_view_model_test.dart#L101) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-08.7](../prompts/08-hesap.md) | Boş sıfırlama adresi backend çağırmaz; uygun hesap varlığını ifşa etmeyen yanıt gösterilir. | [T-AV-08](../../test/account_view_model_test.dart#L150) | AV08 VM/fake genel mesajı kapsar; gerçek SDK ve gerçek sıfırlama bağlantısı H-05 ile ayrıca kabul edilecek. |
| [AC-EV-08.8](../prompts/08-hesap.md) | En çok 5 adres case-insensitive tekildir; geçmişten silme hesabı silmez; bozuk geçmiş Auth engellemez ve üzerine yazılmaz. | [T-AV-10](../../test/account_view_model_test.dart#L174), [T-AV-11](../../test/account_view_model_test.dart#L196) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-08.9](../prompts/08-hesap.md) | E-posta trim edilir; parola boşluk/büyük harfleriyle aynen adaptöre iletilir. | [T-AV-02](../../test/account_view_model_test.dart#L54) | İlgili assertion mevcut; yalnız belirtilen yerel/fake/widget alt kapsamı. Sunucu/cihaz kabulünü genişletmez. |
| [AC-EV-08.10](../prompts/08-hesap.md) | keychain-error mesajı güvenli oturum/imzalama hatasıdır; yanlış parola metni değildir. | [T-AV-13](../../test/account_view_model_test.dart#L228) | AV13 saf hata mesaj eşlemesi; gerçek Keychain çalışma zamanı önceki native kanıtla ayrıdır. |
| [AC-EV-09.1](../prompts/09-ev-backend.md) | Başka eve doğrudan okuma/yazma ve kendine rol yükseltme backend tarafından reddedilir. | Test koşumu yok / aşağıdaki kontrol türü | Plan: Flutter backend kodu/testi yok. |
| [AC-EV-09.2](../prompts/09-ev-backend.md) | Ev ve kurucu üyeliği birlikte oluşur; eşzamanlı davette en fazla bir kabul oluşur. | Test koşumu yok / aşağıdaki kontrol türü | Plan: Flutter backend kodu/testi yok. |
| [AC-EV-09.3](../prompts/09-ev-backend.md) | Üyelik kaybında erişim kalkar; offline davet/ödeme başarı sayılmaz. | Test koşumu yok / aşağıdaki kontrol türü | Plan: Flutter backend kodu/testi yok. |
| [AC-EV-10.1](../prompts/10-test-kalite.md) | Her yeni davranışın kabul kriteri, kod yolu ve gerçek doğrulama kaydı ilişkilidir. | Test koşumu yok / aşağıdaki kontrol türü | DEV-013 belge/kimlik/bağlantı kontrolü; uygulama testi değil. |
| [AC-EV-10.2](../prompts/10-test-kalite.md) | Test listesi ile test sonucu ayrıdır; 52 eski test yeni çalıştırılmış gibi sunulmaz. | Test koşumu yok / aşağıdaki kontrol türü | DEV-013 belge/kimlik/bağlantı kontrolü; uygulama testi değil. |
| [AC-EV-10.3](../prompts/10-test-kalite.md) | Planlı/engelli/kısmi/tamam durumları ve kalan backend işleri görünür kalır. | Test koşumu yok / aşağıdaki kontrol türü | DEV-013 belge/kimlik/bağlantı kontrolü; uygulama testi değil. |
| [AC-EV-11.1](../prompts/11-eposta-markasi.md) | Gelen yeni mailde görünen gönderici ve konu onaylanan marka metni olur. | Test koşumu yok / aşağıdaki kontrol türü | Engelli: konsol ayarı ve yeni marka maili uygulanmadı. |
| [AC-EV-11.2](../prompts/11-eposta-markasi.md) | Doğrulama bağlantısı ilgili hesabı doğrular; başka hesabı etkilemez. | Test koşumu yok / aşağıdaki kontrol türü | Engelli: konsol ayarı ve yeni marka maili uygulanmadı. |
| [AC-EV-12.1](../prompts/12-swift-ev-davet.md) | Ev oluşturma yarım ev/üyelik bırakmaz; mevcut üye ikinci ev açamaz. | Test koşumu yok / aşağıdaki kontrol türü | Swift kaynak/tarihsel not; Flutter kabulü yok. |
| [AC-EV-12.2](../prompts/12-swift-ev-davet.md) | Üye yalnız kendi adını değiştirir; e-postalar evde paylaşılmaz. | Test koşumu yok / aşağıdaki kontrol türü | Swift kaynak/tarihsel not; Flutter kabulü yok. |
| [AC-EV-12.3](../prompts/12-swift-ev-davet.md) | Önizleme daveti tüketmez; expired/revoked/accepted kabul edilmez. | Test koşumu yok / aşağıdaki kontrol türü | Swift kaynak/tarihsel not; Flutter kabulü yok. |
| [AC-EV-12.4](../prompts/12-swift-ev-davet.md) | İki eşzamanlı kabulde bir başarı olur; diğerinde yeni üyelik oluşmaz. | Test koşumu yok / aşağıdaki kontrol türü | Swift kaynak/tarihsel not; Flutter kabulü yok. |
| [AC-EV-13.1](../prompts/13-swift-ortak-veri.md) | Aynı evdeki üye diğerinin kişisel verisini okuyamaz. | Test koşumu yok / aşağıdaki kontrol türü | Swift kaynak/tarihsel not; Flutter kabulü yok. |
| [AC-EV-13.2](../prompts/13-swift-ortak-veri.md) | Görev ve alışveriş revisionları bağımsız; eski sürüm yazısı yeni veriyi ezmez. | Test koşumu yok / aşağıdaki kontrol türü | Swift kaynak/tarihsel not; Flutter kabulü yok. |
| [AC-EV-13.3](../prompts/13-swift-ortak-veri.md) | Ev değişince eski feed veya editör yeni eve kayıt taşımaz. | Test koşumu yok / aşağıdaki kontrol türü | Swift kaynak/tarihsel not; Flutter kabulü yok. |
| [AC-EV-13.4](../prompts/13-swift-ortak-veri.md) | A sırasını B yaparsa yapan B, sonraki sıra B; üstlenme/erteleme sırayı ilerletmez. | Test koşumu yok / aşağıdaki kontrol türü | Swift kaynak/tarihsel not; Flutter kabulü yok. |
| [AC-EV-13.5](../prompts/13-swift-ortak-veri.md) | Sonraki tamamlanmışsa geri alma reddedilir; açık sonraki tek paketle kaldırılır. | Test koşumu yok / aşağıdaki kontrol türü | Swift kaynak/tarihsel not; Flutter kabulü yok. |
| [AC-EV-14.1](../prompts/14-swift-hatirlatma.md) | Yalnız uygun ve ilgili kullanıcıya ait görev planlanır. | Test koşumu yok / aşağıdaki kontrol türü | Swift kaynak seçimi; Flutter bildirimi yok. |
| [AC-EV-14.2](../prompts/14-swift-hatirlatma.md) | Bildirim izni reddedildiğinde görev akışı sürer, planlandı iddiası yapılmaz. | Test koşumu yok / aşağıdaki kontrol türü | Swift kaynak seçimi; Flutter bildirimi yok. |
| [AC-EV-14.3](../prompts/14-swift-hatirlatma.md) | Tamamlanan/silinen veya kapsamdan çıkan görevin bekleyen hatırlatması kaldırılır. | Test koşumu yok / aşağıdaki kontrol türü | Swift kaynak seçimi; Flutter bildirimi yok. |

## İlk 52 testin değişmeyen gerçek tanımları — DEV-009 tabanı

T kimlikleri yalnız belge eşleştirmesidir; test adları veya kodu değiştirilmedi.

| Test | Gerçek ad / başlangıç satırı | İlişkili AC |
|---|---|---|
| [T-TR-01](../../test/task_rules_test.dart#L13) | gecikmiş günlük tekrar planlanan yerel saati korur ve geçmişi atlar | AC-EV-02.6 |
| [T-TR-02](../../test/task_rules_test.dart#L24) | haftalık tekrar planlanan haftanın gününü ve yıl geçişini korur | AC-EV-02.6 |
| [T-TR-03](../../test/task_rules_test.dart#L34) | sonraki saat tam tamamlanma anına eşitse bir sonraki tekrara geçer | AC-EV-02.6 |
| [T-TR-04](../../test/task_rules_test.dart#L47) | tamamlama ve geri alma tek açık tekrarı üretir/kaldırır | AC-EV-02.2 |
| [T-TR-05](../../test/task_rules_test.dart#L70) | sonraki tekrar tamamlanmışsa önceki tamamlama geri alınamaz | AC-EV-02.3 |
| [T-TR-06](../../test/task_rules_test.dart#L90) | sonraki tekrarı silmek geçmiş bağı keser, geri alma tekrar üretmez | AC-EV-02.7 |
| [T-TR-07](../../test/task_rules_test.dart#L114) | dönüşüm yapan kişiden bağımsız ilerler; yeni tekrara üstlenen taşınmaz | AC-EV-02.4 |
| [T-TR-08](../../test/task_rules_test.dart#L156) | son üyeden sonra sıra başa döner | AC-EV-02.4 |
| [T-TR-09](../../test/task_rules_test.dart#L166) | tekrarlı, eski üyeli veya tutarsız atamalı sıra reddedilir | AC-EV-02.8 |
| [T-TR-10](../../test/task_rules_test.dart#L193) | üstlenme sorumluyu/sırayı korur ve yalnız üstlenen bırakabilir | AC-EV-02.9 |
| [T-LR-01](../../test/local_repository_test.dart#L22) | yeni uygulama oturumu yazılmış görevi aynı kimlik ve tarihle okur | AC-EV-02.10, AC-EV-03.1 |
| [T-LR-02](../../test/local_repository_test.dart#L41) | bozuk arşiv boş sayılmaz, yazma kapalı kalır ve dosya korunur | AC-EV-03.2, AC-EV-03.6 |
| [T-LR-03](../../test/local_repository_test.dart#L56) | desteklenmeyen şema sürümü sessizce açılmaz | AC-EV-03.2 |
| [T-LR-04](../../test/local_repository_test.dart#L62) | yarım kalan atomik yazıda ana dosya yoksa önceki yedek okunur | AC-EV-03.2 |
| [T-LR-05](../../test/local_repository_test.dart#L73) | tarihsiz yapılan tekrar geri alındıktan sonra yeniden açıldığında tarihsiz kalır | AC-EV-02.5 |
| [T-VM-01](../../test/view_models_test.dart#L10) | yazma hatasında görev ve tamamlanma durumu değişmez | AC-EV-03.3 |
| [T-VM-02](../../test/view_models_test.dart#L26) | tamamlanan görev düzenlenemez; geri alınınca düzenlenebilir | AC-EV-04.2 |
| [T-VM-03](../../test/view_models_test.dart#L39) | erteleme aynı kimliği korur ve tekrar üretmez | AC-EV-02.1 |
| [T-VM-04](../../test/view_models_test.dart#L60) | boş başlık ve UTF-16 sınırını aşan değerler kaydedilmez | AC-EV-04.1 |
| [T-VM-05](../../test/view_models_test.dart#L70) | alışveriş alındı/yine lazım kimlik ve miktarı korur | AC-EV-05.1 |
| [T-VM-06](../../test/view_models_test.dart#L84) | alışveriş miktarı boş veya çok uzunsa yazılmaz; hata eski kaydı korur | AC-EV-03.3, AC-EV-05.4 |
| [T-VM-07](../../test/view_models_test.dart#L99) | açık haftalık tekrarda kapatılan tarih önceki tamamlama geri alınca dönmez | AC-EV-02.5 |
| [T-VM-08](../../test/view_models_test.dart#L127) | açık tekrardaki yeni başlık tarih ve tekrar tercihi geri almada korunur | AC-EV-02.5 |
| [T-VM-09](../../test/view_models_test.dart#L159) | düzenlenmiş tekrarın geri alınması kaydedilemezse iki kayıt da korunur | AC-EV-03.3 |
| [T-PF-01](../../test/personal_flows_test.dart#L12) | ürün formu klavyede genişler ve iptal kayıt oluşturmaz | AC-EV-05.2 |
| [T-PF-02](../../test/personal_flows_test.dart#L53) | 320 pikselde görev oluşturma, tamamlama ve alışveriş miktarı akışı | AC-EV-04.1, AC-EV-04.4, AC-EV-05.1, AC-EV-06.4, AC-EV-00.3 |
| [T-PF-03](../../test/personal_flows_test.dart#L114) | okuma hatasında yeniden deneme listeyi açar; yazma hatası formu kapatmaz | AC-EV-04.3 |
| [T-PF-04](../../test/personal_flows_test.dart#L148) | Evimiz seçimi kişisel veriyi paylaşılmış gibi göstermez ve yazmayı açmaz | AC-EV-05.3, AC-EV-06.1 |
| [T-PF-05](../../test/personal_flows_test.dart#L200) | geri alma reddi ana ekranda hemen görünür ve yeni forma taşınmaz | AC-EV-04.3 |
| [T-FS-01](../../test/firebase_startup_test.dart#L10) | SDK hazırlanırken listeler açılmaz, başarıda devam eder | AC-EV-01.1 |
| [T-FS-02](../../test/firebase_startup_test.dart#L25) | Firebase hatası yeniden denenir; yerel veri hatası olarak sunulmaz | AC-EV-01.2, AC-EV-07.1 |
| [T-FS-03](../../test/firebase_startup_test.dart#L50) | küçük ekranda SDK hatasına rağmen kişisel listelere devam edilir | AC-EV-01.2, AC-EV-07.1 |
| [T-AV-01](../../test/account_view_model_test.dart#L24) | restore olayından sonra hazır; boş/geçersiz/eşleşmeyen şifre backend çağırmaz | AC-EV-08.1 |
| [T-AV-02](../../test/account_view_model_test.dart#L54) | e-posta trim edilir; şifre boşluk ve büyük harfleriyle aynen iletilir | AC-EV-08.9 |
| [T-AV-03](../../test/account_view_model_test.dart#L71) | Unicode birleşik karakterler Swift gibi sayılır | AC-EV-08.1 |
| [T-AV-04](../../test/account_view_model_test.dart#L81) | kayıt olur ama doğrulama e-postası gönderilemezse oturum korunur | AC-EV-08.6 |
| [T-AV-05](../../test/account_view_model_test.dart#L101) | başarılı kayıt doğrulama gönderir; refresh doğrulanmayı yeniler | AC-EV-08.6 |
| [T-AV-06](../../test/account_view_model_test.dart#L116) | eşzamanlı ikinci giriş gönderilmez; başarısız çıkış hesabı gizlice kapatmaz | AC-EV-08.2 |
| [T-AV-07](../../test/account_view_model_test.dart#L139) | sessiz refresh hatası doğrulanmış gibi göstermez; manuel refresh hatayı açıklar | AC-EV-08.3 |
| [T-AV-08](../../test/account_view_model_test.dart#L150) | sıfırlama hesap varlığını ifşa etmeyen mesaj verir; boş adres gönderilmez | AC-EV-08.7 |
| [T-AV-09](../../test/account_view_model_test.dart#L159) | oturum stream hatası eski hesabı kaldırır; retry güncel durumu geri okur | AC-EV-08.3 |
| [T-AV-10](../../test/account_view_model_test.dart#L174) | geçmiş son beş hesabı tekilleştirir; kaldırma hesap silmez | AC-EV-08.8 |
| [T-AV-11](../../test/account_view_model_test.dart#L196) | bozuk e-posta geçmişi auth engellemez ve üzerine yazılmaz | AC-EV-08.8 |
| [T-AV-12](../../test/account_view_model_test.dart#L212) | A yenilemesinin geç gelen hatası B hesabına mesaj taşımaz | AC-EV-08.3 |
| [T-AV-13](../../test/account_view_model_test.dart#L228) | güvenli oturum hatası yanlış şifre sayılmaz | AC-EV-08.10 |
| [T-AV-14](../../test/account_view_model_test.dart#L235) | Core fallback auth açmaz; misafir restore mümkündür | AC-EV-01.2 |
| [T-AP-01](../../test/account_page_test.dart#L17) | 320 pikselde Hesabım kayıt validasyonu; mod ve sekme değişimi şifreyi siler | AC-EV-06.2, AC-EV-06.4, AC-EV-08.1, AC-EV-08.4 |
| [T-AP-02](../../test/account_page_test.dart#L84) | kayıt sonrası hesap sekmesi korunur ve doğrulama mesajı kaybolmaz | AC-EV-06.4, AC-EV-08.4, AC-EV-00.3 |
| [T-AP-03](../../test/account_page_test.dart#L132) | hesap değişince açık görev editörü ve önceki hesap listesi kapanır | AC-EV-03.5 |
| [T-AP-04](../../test/account_page_test.dart#L180) | doğrulama ve çıkış onayı; iptal oturumu korur | AC-EV-08.4 |
| [T-PW-01](../../test/personal_workspace_test.dart#L29) | gerçek dosyalarda guest, A ve B kaynakları ayrı kalır; çıkış guest verisini geri açar | AC-EV-03.4, AC-EV-03.5 |
| [T-PW-02](../../test/personal_workspace_test.dart#L84) | geç gelen A okuması B verisini veya kaynak seçimini geri döndürmez | AC-EV-03.7 |

## İlk 26 lib dosyasının kapsamı — sonraki 13 dosya aşağıdaki eklerde

| Kaynak | P-EV sözleşmesi |
|---|---|
| [app/evortak_app.dart](../../lib/app/evortak_app.dart) | P-EV-00.3, 06.1 |
| [app/firebase_startup.dart](../../lib/app/firebase_startup.dart) | P-EV-01.2, 07.2 |
| [app/personal_workspace.dart](../../lib/app/personal_workspace.dart) | P-EV-03.2, 08.5 |
| [app/session_app.dart](../../lib/app/session_app.dart) | P-EV-03.2, 08.5 |
| [app/swift_style.dart](../../lib/app/swift_style.dart) | P-EV-06.1/2 |
| [core/application/record_view_model.dart](../../lib/core/application/record_view_model.dart) | P-EV-03.1 |
| [core/data/firebase_runtime.dart](../../lib/core/data/firebase_runtime.dart) | P-EV-07.2 |
| [core/data/json_file_repository.dart](../../lib/core/data/json_file_repository.dart) | P-EV-03.1 |
| [core/data/record_repository.dart](../../lib/core/data/record_repository.dart) | P-EV-03.1 |
| [core/presentation/record_page.dart](../../lib/core/presentation/record_page.dart) | P-EV-04.2 |
| [features/account/application/account_view_model.dart](../../lib/features/account/application/account_view_model.dart) | P-EV-08.3/4 |
| [features/account/data/device_email_history.dart](../../lib/features/account/data/device_email_history.dart) | P-EV-08.4 |
| [features/account/data/firebase_auth_repository.dart](../../lib/features/account/data/firebase_auth_repository.dart) | P-EV-08.2 |
| [features/account/domain/account.dart](../../lib/features/account/domain/account.dart) | P-EV-08.1 |
| [features/account/domain/auth_repository.dart](../../lib/features/account/domain/auth_repository.dart) | P-EV-08.2 |
| [features/account/presentation/account_page.dart](../../lib/features/account/presentation/account_page.dart) | P-EV-08.5 |
| [features/shopping/application/shopping_view_model.dart](../../lib/features/shopping/application/shopping_view_model.dart) | P-EV-05.1 |
| [features/shopping/domain/shopping_item.dart](../../lib/features/shopping/domain/shopping_item.dart) | P-EV-02.4, 05.1 |
| [features/shopping/presentation/shopping_page.dart](../../lib/features/shopping/presentation/shopping_page.dart) | P-EV-05.2 |
| [features/tasks/application/task_view_model.dart](../../lib/features/tasks/application/task_view_model.dart) | P-EV-04.1 |
| [features/tasks/domain/home_task.dart](../../lib/features/tasks/domain/home_task.dart) | P-EV-02.1/4 |
| [features/tasks/domain/task_rules.dart](../../lib/features/tasks/domain/task_rules.dart) | P-EV-02.2/3 |
| [features/tasks/presentation/task_editor.dart](../../lib/features/tasks/presentation/task_editor.dart) | P-EV-04.1 |
| [features/tasks/presentation/task_page.dart](../../lib/features/tasks/presentation/task_page.dart) | P-EV-04.2 |
| `firebase_options.dart` — temiz checkout’ta kullanıcı ortamında üretilir; içeriği teslim belgesine alınmaz | P-EV-07.1 — yerel üretilen yapılandırma, Git/teslim dışında |
| [main.dart](../../lib/main.dart) | P-EV-00.3, 01.1/2, 07.2 |

## Açık doğrulama noktaları

Tam alan JSON round-trip, görev formu klavye/iptalinin özel assertion'ları, liste sıralama sınırları, ürün edit/delete onay yolları ve main kök dizin açılış hatası ayrı otomatik test kapsamı değildir. İlgili kaynak ve genel manuel kanıt açıkça ayrıldı. Bunlar belge boşluğu değil kabul kanıtının gerçek sınırlarıdır; riskli davranış değişikliğinde hedefli testle tamamlanır.

Dokuz hesap testi kullanıcı bildirimiyle tamamlandı. Gerçek SDK hedef reddi, yeni ev/davet iki hesap kabulü (cloud kurulum/yayını DEV-015 ile tamam), ortak CRUD/rol/çakışma, 15 online yapı ve 15 ekran halen açık. [51 K kabul matrisi](KABUL-MATRISI.md) ve [şart uygunluk incelemesi](SARTLARA-UYGUNLUK.md) tam teslim durumunu gösterir. Eski sonuçlar [DEV-009](../dogrulama/DEV-009.md), bu belgenin kontrolü [DEV-013](../dogrulama/DEV-013.md).

## EV-15 yeni fazın tam eşleştirmesi — DEV-014

DEV-014 aşamasında toplam **38 lib dosyası** (biri yerel üretilen Firebase seçenek dosyası) ve **71 test**. Yukarıdaki 26 dosyalık başlangıç envanterine aşağıdaki 12 yeni dosya eklenir. Main/SessionApp/EvOrtakApp/AccountPage ayrıca P-EV-15.3/4/5 entegrasyonuyla güncellendi. Eski 52 test dosyası korunur. Yeni destek fixture'ı [fake_household.dart](../../test/support/fake_household.dart); üretim veri adaptörü değildir.

| Yeni kaynak | P-EV sorumluluğu |
|---|---|
| [lib/app/household_workspace.dart](../../lib/app/household_workspace.dart) | P-EV-15.3: preserve personal storage; replace the complete home/invite scope. |
| [lib/app/invitation_inbox.dart](../../lib/app/invitation_inbox.dart) | P-EV-15.5: a received link is untrusted input, held in memory until explicit use. |
| [lib/features/household/application/household_view_model.dart](../../lib/features/household/application/household_view_model.dart) | P-EV-15.3: stale reads and disposed account scopes cannot restore old data. |
| [lib/features/household/application/invitation_view_model.dart](../../lib/features/household/application/invitation_view_model.dart) | P-EV-15.3/5: no implicit acceptance, persistent tokens or cross-account results. |
| [lib/features/household/data/firestore_household_context.dart](../../lib/features/household/data/firestore_household_context.dart) | P-EV-15.2: all SDK calls stay bound to one identity and Flutter project. |
| [lib/features/household/data/firestore_household_repository.dart](../../lib/features/household/data/firestore_household_repository.dart) | P-EV-15.2/3: server-authoritative membership and atomic household creation. |
| [lib/features/household/data/firestore_invitation_repository.dart](../../lib/features/household/data/firestore_invitation_repository.dart) | P-EV-15.2: viewing is read-only; acceptance is a single online transaction. |
| [lib/features/household/data/native_invitation_actions.dart](../../lib/features/household/data/native_invitation_actions.dart) | P-EV-15.5: invoked only by an explicit user copy/share action. |
| [lib/features/household/domain/household.dart](../../lib/features/household/domain/household.dart) | P-EV-15.1: SDK-independent household, alias and invitation contracts. |
| [lib/features/household/domain/household_repository.dart](../../lib/features/household/domain/household_repository.dart) | P-EV-15.1: household and invitation lifecycles have separate ports. |
| [lib/features/household/presentation/household_page.dart](../../lib/features/household/presentation/household_page.dart) | P-EV-15.4: Swift's grouped household form, with explicit invitation consent. |
| [lib/features/household/presentation/invitation_list.dart](../../lib/features/household/presentation/invitation_list.dart) | P-EV-15.4/5: copy and OS share are distinct explicit user actions. |

| Yeni gerçek test kaynağı/satırı | Test tanımı |
|---|---|
| [test/household_domain_test.dart:6](../../test/household_domain_test.dart#L6) | AC-EV-15.1 ev ve ad sınırları UTF-16 ile doğrulanır, üyeler değişmez |
| [test/household_domain_test.dart:37](../../test/household_domain_test.dart#L37) | AC-EV-15.2 yalnız Flutter şeması ve tam 64 küçük hex davet kabul edilir |
| [test/household_domain_test.dart:71](../../test/household_domain_test.dart#L71) | AC-EV-15.2 süre bitişine eşit an ve iptal edilmiş davet kullanılamaz |
| [test/household_domain_test.dart:93](../../test/household_domain_test.dart#L93) | AC-EV-15.9 bekleyen davet bellekte kalır, yeni davet yanlışlıkla temizlenmez |
| [test/household_view_models_test.dart:15](../../test/household_view_models_test.dart#L15) | AC-EV-15.1 doğrulanmamış hesap ve geçersiz ev/ad veri kaynağına yazmaz |
| [test/household_view_models_test.dart:42](../../test/household_view_models_test.dart#L42) | AC-EV-15.7 geç ev okuması üyelik kaybını geri açmaz, retry izlemeyi yeniler |
| [test/household_view_models_test.dart:66](../../test/household_view_models_test.dart#L66) | AC-EV-15.7 eski üye isimleri yeni eve taşınmaz |
| [test/household_view_models_test.dart:88](../../test/household_view_models_test.dart#L88) | AC-EV-15.7 çift ev oluşturma gönderilmez, hata sonrası kayıt varmış görünmez |
| [test/household_view_models_test.dart:107](../../test/household_view_models_test.dart#L107) | AC-EV-15.2 önizleme kabul etmez ve değiştirilen linkin geç sonucu açılmaz |
| [test/household_view_models_test.dart:128](../../test/household_view_models_test.dart#L128) | AC-EV-15.5 onayda gösterilen davet değişmişse yeni davet kabul edilmez |
| [test/household_view_models_test.dart:153](../../test/household_view_models_test.dart#L153) | AC-EV-15.9 kopyala/paylaş ayrı ve iptal başarısı teslim diye sunulmaz |
| [test/household_view_models_test.dart:186](../../test/household_view_models_test.dart#L186) | AC-EV-15.7 A hesabının gecikmiş işlemi B workspace durumunu açmaz |
| [test/household_page_test.dart:73](../../test/household_page_test.dart#L73) | AC-EV-15.8 320 pikselde evsiz oluşturma ve owner bilgileri |
| [test/household_page_test.dart:101](../../test/household_page_test.dart#L101) | AC-EV-15.2/8 önizleme ve katılım iptali hiçbir kabul yazmaz |
| [test/household_page_test.dart:128](../../test/household_page_test.dart#L128) | AC-EV-15.8/9 owner kopyala paylaş ve iptal onayı ayrı çalışır |
| [test/household_page_test.dart:160](../../test/household_page_test.dart#L160) | AC-EV-15.8 sıradan üyeye owner davet menüsü açılmaz |
| [test/household_page_test.dart:181](../../test/household_page_test.dart#L181) | AC-EV-15.8 okuma hatası evsiz başarı sayılmaz ve retry çalışır |
| [test/household_page_test.dart:197](../../test/household_page_test.dart#L197) | AC-EV-15.9 bekleyen native link preview açar ama otomatik kabul etmez |
| [test/household_page_test.dart:210](../../test/household_page_test.dart#L210) | AC-EV-15.7/9 native davet Hesabım açar, doğrulama bekler ve UID değişimi eski ev route kapatır |

| AC | Gerçek kanıt / sınır |
|---|---|
| AC-EV-15.1 | household_domain: ad/ev sınırları + immutable; household_view_models: doğrulanmamış/invalid çağrı yok |
| AC-EV-15.2 | household_domain sıkı link/expiry; VM geç preview; page preview/iptal; demo preview tüketmiyor |
| AC-EV-15.3 | FirestoreHouseholdRepository.create incelemesi; demo tam/yarım create, verified ve ikinci ev ret |
| AC-EV-15.4 | demo owner/member/outsider/sahte owner create/revoke; page owner görünürlüğü |
| AC-EV-15.5 | FirestoreInvitationRepository.accept incelemesi; demo üçlü commit, expiry/revoke/reuse, aynı anda iki kabul tek kazanan |
| AC-EV-15.6 | demo üyelik read, kendi/başka ad ve email alanı ret; members üyelik filtreli kaynak incelemesi |
| AC-EV-15.7 | VM geç ev/üye okuması, üyelik kaybı/retry, busy, UID workspace değişimi; native-link widget eski route kapatma |
| AC-EV-15.8 | 7 household_page widget testi: 320 genişlik, create, preview/cancel, owner/member, isim, hata/retry, link/UID |
| AC-EV-15.9 | Inbox bellek/clearMatching; VM ayrı copy/share; page açık onay/iptal; iOS/Android scheme ve app_links scene source incelemesi. Gerçek native share hedefi/soğuk link canlı kabulü bekliyor |
| AC-EV-15.10 | 71/71 regresyon, analyze temiz, normal iOS build/imza/Keychain ve dört kişisel dosya hash koruması. DEV-015 cloud kurulumu/yayın geçti; iki hesap canlı kabulü bekliyor |

Rules kaynağı [firestore.rules](../../firebase/firestore.rules), ayrı [config](../../firebase.rules.json) ve [demo-only harness](../../tool/check_household_rules.py). Native kayıtlar [Info.plist](../../ios/Runner/Info.plist), [AndroidManifest](../../android/app/src/main/AndroidManifest.xml); Android build çalıştırılmadı. Tüm gerçek sonuçlar [DEV-014](../dogrulama/DEV-014.md). Emulator kontrolleri Flutter test sayısına eklenmez.


## EV-15 operasyonel yayın kanıtı — DEV-015

P-EV-15.6 / AC-EV-15.10: [gerçek görev](../prompts/kayitlar/DEV-015-firestore-frankfurt-yayini.md) → [doğrulama](../dogrulama/DEV-015.md). Kullanıcı onayı sonrası default Standard Frankfurt ücretsiz kota kurulumu ve ev/davet kuralları yayını tamam; billing kapalı, kaynak SHA eşit, kimliksiz canlı read 403. Kod/test sayıları değişmedi. Gerçek iki hesap kabulü ayrı bekliyor.

## EV-16 — güncel yönetim ve bağlantı düzeltmeleri

DEV-016 aşamasında toplam **39 lib / 80 test / 17 küme / 53 prompt / 90 AC**. Yeni kaynak [request_deadline.dart](../../lib/core/data/request_deadline.dart); diğer değişimler EV-15 household domain/port/context/repository/VM/UI dosyaları ve [rules](../../firebase/firestore.rules). Kişisel görev/alışveriş JSON modelleri değişmedi.

| Yeni gerçek test | Sözleşme |
|---|---|
| [test/household_management_test.dart:13](../../test/household_management_test.dart#L13) | AC-EV-16.1 aynı ev yenilenirken ve isim snapshotı beklenirken ad kaybolmaz |
| [test/household_management_test.dart:39](../../test/household_management_test.dart#L39) | AC-EV-16.2 geçici bağlantı hatası son evi korur ve retry yeniden abone olur |
| [test/household_management_test.dart:61](../../test/household_management_test.dart#L61) | AC-EV-16.2 bekleme sınırlıdır; geç sonuç iptal edilmiş veya başarı diye sunulmaz |
| [test/household_management_test.dart:73](../../test/household_management_test.dart#L73) | AC-EV-16.3/4 owner çıkarma ve kapatma, üye/kendi çıkarma ret ve hata koruması |
| [test/household_management_test.dart:109](../../test/household_management_test.dart#L109) | AC-EV-16.5 aktif geçmiş silinmez; hata listeyi korur; pasif davet silinir |
| [test/household_management_test.dart:139](../../test/household_management_test.dart#L139) | AC-EV-16.1 ev değişince geç gelen davet listesi geri dönmez |
| [test/household_page_test.dart:284](../../test/household_page_test.dart#L284) | AC-EV-16.6 ev silme ve üye çıkarma açık onaylı, Vazgeç yazmaz |
| [test/household_page_test.dart:313](../../test/household_page_test.dart#L313) | AC-EV-16.6 bitmiş davet geçmişi kaldırma ayrı onaylıdır |

| AC | Kod/kanıt |
|---|---|
| AC-EV-16.1 | HouseholdVM._receive/load aynı ev ad koruma, repository watch metadata dedup; management aynı ev/geç davet testleri |
| AC-EV-16.2 | requestWithDeadline + context.run/verify; management timeout/late result/retry; gerçek offline→online kullanıcı tekrarı bekliyor |
| AC-EV-16.3 | deleteHome port/VM/UI + rules closed marker/self cleanup; demo owner/üye/yarım kapatma/eski davet/yeni ev kontrolleri |
| AC-EV-16.4 | removeMember transaction + rules üçlü değişim; owner/üye/kendi/yarım geçiş demo kontrolleri ve VM/widget |
| AC-EV-16.5 | removeHistory repo/VM/UI + rules; aktif/üye ret ve revoked/accepted remove demo; VM hata liste koruma |
| AC-EV-16.6 | HouseholdPage._manage ve InvitationList ayrı onayları; iki yeni widget testi |
| AC-EV-16.7 | [DEV-016](../dogrulama/DEV-016.md) gerçek analiz/test/native/hash/yayın; manuel bulgular passed diye çevrilmedi |

Ek AC-EV-16.1 yarış testi: [AC-EV-16.1 kabul cevabından önce üyelik snapshotı gelirken davet temizlenir](../../test/household_page_test.dart#L340); üyelik snapshotı kabul yanıtından önce gelirse bekleyen davet temizlenir. Toplam dokuz yeni test vardır.

## DEV-017 — EV-16 v1.1 / P-EV-16.5 eşleştirmesi

DEV-017 v1.1 aşamasında toplam **39 lib / 84 Flutter testi / 17 küme / 54 prompt / 93 AC**. Yeni dosya yok; HouseholdRepository.leaveHome → HouseholdVM.leaveHome → FirestoreHouseholdRepository.leaveHome üçlü transaction → rules leaving/member-list/current/profile sınırı. HouseholdPage._memberRow ad/eylemi aynı satırda sunar, _leave ayrı açık onay alır. FakeHousehold ayrılma gecikmesi/hata için yalnız test adaptörüdür.

| Gerçek test kaynağı | Kriter |
|---|---|
| [test/household_management_test.dart:154](../../test/household_management_test.dart#L154) | AC-EV-16.9/10 üye kendi ayrılır, owner ayrılmaz; hata ve çift istek korunur |
| [test/household_page_test.dart:361](../../test/household_page_test.dart#L361) | AC-EV-16.8 kişi adı ve çıkar eylemi aynı satırda sağda |
| [test/household_page_test.dart:373](../../test/household_page_test.dart#L373) | AC-EV-16.8 320 genişlik uzun ad ve iki kat metin taşmaz |
| [test/household_page_test.dart:397](../../test/household_page_test.dart#L397) | AC-EV-16.10 üye ayrılma Vazgeç yazmaz ve açık onayla evsiz olur |

AC-EV-16.8: aynı satır/sağ eylem, 320/2x/uzun ad testleri. AC-EV-16.9: VM owner ret ve 25 yeni demo leave kontrolü (114 toplam). AC-EV-16.10: busy/hata/owner koruma ve widget iptal/onay; kişisel dosya hashleri, yeni davet/yeni ev demo. [Gerçek sonuç](../dogrulama/DEV-017.md). Canlı üyelik ayrılma kabulü kullanıcıdan beklenir; asistan gerçek üyelik silmedi.

## DEV-018 — tek güncel toplam ve sürüm eşleştirmesi

**39 lib / 84 Flutter testi / 17 küme / 58 güncel prompt / 93 AC / 114 demo rules kontrolü.** Her kaynak yolu ve gerçek test adı otomatik envanterle bulundu; hiçbir kaynak/test eşleştirmesi eksik değil. Test adı/kaynak başlığı eski P-16.5 etiketi v1.1 gerçek üretimini anlatır; kod bu doküman denetiminde değiştirilmedi.

| Güncel küçük prompt | Aynı mevcut kod / gerçek kanıt | Sürüm sınırı |
|---|---|---|
| P-EV-16.5 | HouseholdPage._memberRow; satır/320/2x widget testleri | Eski v1.1 geniş P-16.5'in UI satırı |
| P-EV-16.6 | HouseholdRepository/FirestoreHouseholdRepository.leaveHome; rules leaving; 25 leave demo kontrolü | Mevcut backend; bu tur yeniden üretilmedi |
| P-EV-16.7 | HouseholdVM.leaveHome; management busy/hata/owner testi | Mevcut VM; kaynak eski P-16.5 üretim etiketi korunur |
| P-EV-16.8 | HouseholdPage._leave; onay/iptal widget | Mevcut UI onayı; yeni geçmiş yürütme iddiası yok |
| P-EV-16.9 | Mevcut 84 suite/114 demo; DEV-017 normal iOS; DEV-018 yeniden read-only kontrol | Bu denetim native/deploy/gerçek üyelik silme yapmadı |

UR-11/K-11-03 sıradan üye ayrılmasıdır; UR-12 offline/eşitlemedir. K-11-01 borç, K-11-02 devir ve K-11-04 geçmiş arşiv henüz uygulanmaz. Başlangıç 52, EV-15 19, DEV-016 9, DEV-017 4 = **84** test; farklı aşamaların toplam koşum sayısı toplanmaz. [Güncel kanıt](../dogrulama/DEV-018.md).

## DEV-019 — EV-17 güncel kaynak/test eşleştirmesi

| Prompt / AC | Gerçek kaynak | Kanıt |
|---|---|---|
| P-17.1 / AC-17.1 | [SharedShoppingBatch](../../lib/features/shopping/domain/shared_shopping.dart) | [Saf paket testi](../../test/shared_shopping_test.dart); mevcut ürün VM regresyonu |
| P-17.2 / AC-17.2/4 | [FirestoreShoppingRepository](../../lib/features/shopping/data/firestore_shopping_repository.dart), [rules](../../firebase/firestore.rules) | [Demo harness](../../tool/check_shopping_rules.py): şema, yetki, atomik ret, stale revision, yarış |
| P-17.3 / AC-17.3/5 | [Port](../../lib/core/data/record_repository.dart), [RecordVM](../../lib/core/application/record_view_model.dart), [workspace](../../lib/app/shared_shopping_workspace.dart), [main](../../lib/main.dart), [SessionApp](../../lib/app/session_app.dart), [kabuk](../../lib/app/evortak_app.dart) | [Canlı fake VM ve workspace testleri](../../test/shared_shopping_test.dart) |
| P-17.4 / AC-17.5/6 | [ShoppingPage/editor](../../lib/features/shopping/presentation/shopping_page.dart), [SwiftStyle cancelLabel](../../lib/app/swift_style.dart), [RecordPage recovery](../../lib/core/presentation/record_page.dart) | [Guest gate / ortak ekleme / alındı / kişisel korunumu / erişim kaybı widget testleri](../../test/shared_shopping_test.dart) |
| P-17.5 / AC-17.1…6 | Yukarıdaki testler ve mevcut regresyon | [Gerçek sonuç](../dogrulama/DEV-019.md); [canlı manuel liste](../dogrulama/ORTAK-ALISVERIS-MANUEL-TESTLER.md) henüz passed değil |

Önceki 39 lib/84 test/93 AC envanteri DEV-018 anına aittir; DEV-019 3 yeni lib dosyası ve 9 test/6 AC ekler: güncel **42 yerel lib dosyası (41 teslim kaynağı) / 93 Flutter testi / 99 AC**. Yerel firebase_options.dart Git dışı yapılandırma olduğu için 42 yerel lib dosyasından yalnız 41 teslim kaynağı sayılır; önceki 39 yerel dosya envanteri de bu üretilen dosyayı içeriyordu. Eski DEV dosyaları değiştirilmedi.


## DEV-020 — EV-18 kaynak/kanıt

| P / AC | Kaynak | Kontrol |
|---|---|---|
| P-18.1 / AC-18.1/2 | [TaskVM](../../lib/features/tasks/application/task_view_model.dart), [SharedTaskRules](../../lib/features/tasks/domain/shared_task_rules.dart), [gerçek/sunum adı](../../lib/features/household/domain/household.dart) | [shared_task_test](../../test/shared_task_test.dart): CRUD, actor/undo, kişisel tekrar korunumu, ileri alan ret, placeholder adı |
| P-18.2 / AC-18.3/4 | [Ortak Firestore adaptörü](../../lib/features/household/data/firestore_record_repository.dart), [task codec](../../lib/features/tasks/data/firestore_task_repository.dart), [shopping codec](../../lib/features/shopping/data/firestore_shopping_repository.dart) | Timestamp/pending codec, canlı task VM ve eski alışveriş regresyonu; revision sabitlemesi kaynak incelemesi, backend stale/race demo |
| P-18.3 / AC-18.2/3/5 | [rules](../../firebase/firestore.rules) | [demo harness](../../tool/check_task_rules.py): yetki, şema, sahte actor/ad/time, atomiklik, completion yarışı |
| P-18.4 / AC-18.4/6 | [ortak workspace](../../lib/app/household_record_workspace.dart), [task wrapper](../../lib/app/shared_task_workspace.dart), [TaskPage](../../lib/features/tasks/presentation/task_page.dart), [TaskEditor](../../lib/features/tasks/presentation/task_editor.dart), main/session/kabuk bağlama | [shared_task_test](../../test/shared_task_test.dart): UID/home, gate, ortak kart complete/undo/yapan, alan/tekrar seçimi |
| P-18.5 / AC-18.7 | [gerçek sonuç](../dogrulama/DEV-020.md) | Otomatik/native/yayın ile [manuel kabul](../dogrulama/ORTAK-GOREV-MANUEL-TESTLER.md) ayrı |

Güncel 19 küme/68 prompt/106 AC; 47 yerel lib (46 teslim + Git dışı firebase_options.dart). Önceki envanter sayıları kendi aşamalarına aittir. Eski DEV metinleri değişmez.


## DEV-021 — EV-19 kaynak/test izi

| P / AC | Kaynak | Kanıt |
|---|---|---|
| P-19.1 / AC-19.1/2/4/5/6 | [HomeTask](../../lib/features/tasks/domain/home_task.dart), [TaskRules](../../lib/features/tasks/domain/task_rules.dart), [SharedTaskRules](../../lib/features/tasks/domain/shared_task_rules.dart), [TaskVM](../../lib/features/tasks/application/task_view_model.dart) | [task_participation_test](../../test/task_participation_test.dart): assign/clear/personal/foreign, claim/release/other complete/undo, stale editor/membership/busy |
| P-19.2 / AC-19.1/3 | [Task codec](../../lib/features/tasks/data/firestore_task_repository.dart), [required/optional keys](../../lib/features/household/data/firestore_record_repository.dart) | Eski/yeni anahtarlar ve decode; bilinmeyen/eksik alan ret; eski shopping regresyonu |
| P-19.3 / AC-19.2/3/4/5 | [rules](../../firebase/firestore.rules) | [demo participation harness](../../tool/check_task_participation_rules.py), güncellenen eski task foreign-assignee ret fixture'ı |
| P-19.4 / AC-19.6 | [TaskEditor](../../lib/features/tasks/presentation/task_editor.dart), [TaskPage](../../lib/features/tasks/presentation/task_page.dart), [main member names](../../lib/main.dart) | Picker cancel/selection, claim does not complete, foreign buttons, actor labels and 320/2x widget |
| P-19.5 / AC-19.7 | [gerçek sonuç](../dogrulama/DEV-021.md) | 112 Flutter/228 demo; normal native ve kişisel veri kanıtı; [yeni manuel liste](../dogrulama/GOREV-ATAMA-MANUEL-TESTLER.md) ayrı bekler |

Güncel toplam 20 küme/73 prompt/113 AC. Lib dosya sayısı 47 yerel/46 teslim olarak aynı kaldı; yeni koleksiyon/bağımsız ekran eklenmedi. Yeni test dosyasında 9 anlamlı test eski 103'e eklendi. Önceki DEV ve kullanıcı kabul kayıtları tarihsel olarak korunur.

## DEV-022 — EV-20 kaynak/test izi
| P / AC | Kaynak | Gerçek kanıt |
|---|---|---|
| P-20.1 / AC-20.1/2/3 | [RecordVM](../../lib/core/application/record_view_model.dart), [port](../../lib/core/data/record_repository.dart) | [offline_recovery_test](../../test/offline_recovery_test.dart): pending refresh, no duplicate save, timeout/late ack/ret, missing metadata |
| P-20.2 / AC-20.2/4 | [Firestore adapter](../../lib/features/household/data/firestore_record_repository.dart), [reset](../../lib/features/household/data/firestore_connection_recovery.dart), [coordinator](../../lib/app/network_recovery_coordinator.dart), [native port](../../lib/core/data/native_network_status.dart), [iOS](../../ios/Runner/AppDelegate.swift), [binding](../../lib/main.dart) | Current scope, distinct hint, dispose; [local SDK harness](../../tool/offline_sdk_check.dart), native sonuç ayrı |
| P-20.3 / AC-20.1/5 | [RecordPage/notice](../../lib/core/presentation/record_page.dart), [TaskEditor](../../lib/features/tasks/presentation/task_editor.dart), [TaskPage](../../lib/features/tasks/presentation/task_page.dart), [shopping/editor](../../lib/features/shopping/presentation/shopping_page.dart) | Pending widget retry/pull çalışır; ikinci mutation kapalı |
| P-20.4 / AC-20.6 | [DEV-022](../dogrulama/DEV-022.md) | Fake/native/emulator ve kullanıcı fiziksel ağ kabulü birbirinden ayrı |

21 küme/77 prompt/119 AC. 50 yerel lib / 49 teslim kaynağı; yeni ekran veya online şema yolu eklenmedi. Kaynak/güvenlik gereksinimleri değişmedi.

## DEV-023 — EV-21 kaynak/test izi
| P / AC | Kaynak | Kanıt |
|---|---|---|
| P-21.1 / AC-21.1/2/3/5 | [HomeTask](../../lib/features/tasks/domain/home_task.dart), [TaskRules](../../lib/features/tasks/domain/task_rules.dart), [SharedTaskRules](../../lib/features/tasks/domain/shared_task_rules.dart), [TaskVM](../../lib/features/tasks/application/task_view_model.dart) | [Yeni tekrar testleri](../../test/shared_task_repeat_test.dart): geciken günlük/haftalık tek child, actor/assignee, undo/edit/delete/claim/erteleme |
| P-21.2 / AC-21.2/3/4/5 | [Codec](../../lib/features/tasks/data/firestore_task_repository.dart), [rules](../../firebase/firestore.rules) | Eski wire/roundtrip/invalid interval; [demo harness](../../tool/check_task_repeat_rules.py): reciprocal batch, eksik/çift child, undo/delete/race ve eski 228 regresyon |
| P-21.3 / AC-21.6 | [TaskEditor](../../lib/features/tasks/presentation/task_editor.dart), mevcut [TaskPage tekrar etiketi](../../lib/features/tasks/presentation/task_page.dart) | Yeni picker cancel ve [güncellenen eski testler](../../test/shared_task_test.dart) |
| P-21.4 / AC-21.7 | [DEV-023](../dogrulama/DEV-023.md) | Otomatik/native ve [yeni manuel kabul](../dogrulama/ORTAK-TEKRAR-MANUEL-TESTLER.md) ayrı; production yayın onayda engelli |

Güncel 22 küme/81 prompt/126 AC. Yeni bağımsız ekran veya online yol sayılmadı; lib 50/49 aynı.

## DEV-024 — EV-22 kaynak/test izi
| P / AC | Kaynak | Kanıt |
|---|---|---|
| P-22.1 / AC-22.1/2/3 | [coordinator](../../lib/app/network_recovery_coordinator.dart) | [automatic_recovery_test](../../test/automatic_recovery_test.dart): erken/kaçan sinyal, pending follow-up, ACK/ret durma, scope/dispose |
| P-22.2 / AC-22.3/4 | [main lifecycle/workspace bağlama](../../lib/main.dart), [RecordVM automatic progress](../../lib/core/application/record_view_model.dart) | Background/resumed + single-flight + otomatik spinner yok; mevcut offline VM/widget regresyonları |
| P-22.3 / AC-22.5 | [DEV-024](../dogrulama/DEV-024.md) | Gerçek analiz/test/native/kişisel hash ve kullanıcı yeni radio kabulü ayrı |

Güncel 23 küme/84 prompt/131 AC; yeni ekran veya online yol eklenmedi.

## DEV-025 — EV-23 kaynak/test izi
| P / AC | Kaynak | Kanıt |
|---|---|---|
| P-23.1 / AC-23.1/3/4 | [TaskRules](../../lib/features/tasks/domain/task_rules.dart), [SharedTaskRules](../../lib/features/tasks/domain/shared_task_rules.dart), [HomeTask](../../lib/features/tasks/domain/home_task.dart), [TaskVM](../../lib/features/tasks/application/task_view_model.dart) | [task_rotation_test](../../test/task_rotation_test.dart): actor/wrap/undo/delete/invalid/stale/departure |
| P-23.2 / AC-23.1/2/3/5 | [codec](../../lib/features/tasks/data/firestore_task_repository.dart), [rules](../../firebase/firestore.rules) | Eski wire roundtrip ve [task-only demo](../../tool/check_task_rotation_rules.py) 41 shape/transition/legacy/membership/race kontrolü |
| P-23.3 / AC-23.6 | [picker](../../lib/features/tasks/presentation/task_rotation_picker.dart), [editor](../../lib/features/tasks/presentation/task_editor.dart), [card](../../lib/features/tasks/presentation/task_page.dart), [ortak header](../../lib/app/swift_style.dart) | Picker cancel/reorder/one-member ve 320/2x; ilgili görev+alışveriş regresyonu |
| P-23.4 / AC-23.7 | [DEV-025](../dogrulama/DEV-025.md) | Hedefli test kapsamı, native/veri ve canlı yayın onayı/manuel kabul ayrımı |

24 küme/88 prompt/138 AC, 51/50 lib. Modal/alan yeni bağımsız ekran veya online yol sayılmadı.

## DEV-026 — EV-24 kaynak/test izi
| P / AC | Kaynak | Kanıt |
|---|---|---|
| P-24.1 / AC-24.1/4 | [TaskRules](../../lib/features/tasks/domain/task_rules.dart), [TaskVM](../../lib/features/tasks/application/task_view_model.dart) | [departed_task_member_test](../../test/departed_task_member_test.dart): aktif/ayrılmış/future order/private/history ve güncel üyelik |
| P-24.2 / AC-24.2/3/4 | [TaskPage](../../lib/features/tasks/presentation/task_page.dart), [TaskEditor](../../lib/features/tasks/presentation/task_editor.dart) | Mevcut form repair/cancel/no completion, tek aktif üye açık disable/null assignee, 320/2x |
| P-24.3 / AC-24.5 | [DEV-026](../dogrulama/DEV-026.md) | Yalnız ilgili sıra/atama regresyonu, native/kişisel kayıt ve yeni manuel kabul ayrımı; rules yayını yok |

25 küme/91 prompt/143 AC; kaynak sayısı 51/50 ve online yol altı olarak aynı kaldı.

## DEV-027 — EV-25 kaynak/test izi
| P / AC | Kaynak | Kanıt |
|---|---|---|
| P-25.1 / AC-25.1/2/3 | [Account/Rules](../../lib/features/account/domain/account.dart), [Auth port](../../lib/features/account/domain/auth_repository.dart), [SDK](../../lib/features/account/data/firebase_auth_repository.dart) | [account_name_test](../../test/account_name_test.dart): invalid/Unicode/legacy/saklama; SDK current UID/profile update ve hata signOut pinleme kaynak kontrolü |
| P-25.2 / AC-25.2/3/4 | [AccountVM](../../lib/features/account/application/account_view_model.dart), [AccountPage](../../lib/features/account/presentation/account_page.dart), [NameEditor](../../lib/features/account/presentation/account_name_editor.dart) | Busy/error/timeout/late UID/dispose; form save/cancel/validation/narrow/current identity; workspace aynı |
| P-25.3 / AC-25.5 | [DEV-027](../dogrulama/DEV-027.md), [FakeAuth](../../test/support/fake_auth.dart) | Yeni 10 + ilgili hesap/workspace 20 hedefli test; native/veri ve manuel sınır ayrı |

26 küme/94 prompt/148 AC; yeni K-01-05 kullanıcı isteğidir, öğretmenin özgün koşulları değiştirilmiş gibi sunulmaz.

## DEV-028 — EV-26 kaynak/test izi
| P / AC | Kaynak | Kanıt |
|---|---|---|
| P-26.1 / AC-26.1/2/3 | [ShoppingRules](../../lib/features/shopping/domain/shopping_rules.dart), [Item](../../lib/features/shopping/domain/shopping_item.dart), [batch](../../lib/features/shopping/domain/shared_shopping.dart), [VM](../../lib/features/shopping/application/shopping_view_model.dart), [codec](../../lib/features/shopping/data/firestore_shopping_repository.dart) | [7 yeni test](../../test/shopping_participation_test.dart), ilgili eski alışveriş/VM/JSON regresyonu |
| P-26.2 / AC-26.2/4 | [rules](../../firebase/firestore.rules), [page/editor](../../lib/features/shopping/presentation/shopping_page.dart), [composition](../../lib/main.dart) | [34 shopping-only demo](../../tool/check_shopping_participation_rules.py), actor/ayrı tap/320 ve stale editor |
| P-26.3 / AC-26.5 | [DEV-028](../dogrulama/DEV-028.md) | Hedefli/native/veri/yayın ve yeni manuel ayrımı |

27 küme/97 prompt/153 AC; 53/52 lib. Yeni online yol/bağımsız ekran yok.

## DEV-029 — EV-27 izi
| P / AC | Kaynak | Kanıt |
|---|---|---|
| P-27.1 / AC-27.1/2/3 | [repair domain](../../lib/features/tasks/domain/departed_task_repair.dart) | [bulk_task_repair_test](../../test/bulk_task_repair_test.dart): filtre/reindex/wrap/limit/korunma |
| P-27.2 / AC-27.3/4/5 | [TaskVM](../../lib/features/tasks/application/task_view_model.dart), [preview](../../lib/features/tasks/presentation/task_bulk_repair_editor.dart), [TaskPage](../../lib/features/tasks/presentation/task_page.dart) | Tek save/stale/membership/scope/pending/rollback, modal cancel/apply/320 ve entry |
| P-27.3 / AC-27.6 | [bulk demo](../../tool/check_bulk_task_repair_rules.py), [DEV-029](../dogrulama/DEV-029.md) | 38 hedefli Flutter/18 bulk-only demo; native/veri ve yeni manuel ayrı |

28 küme/100 prompt/159 AC; yeni UI modalı ekran sayımına katılmadı.


## DEV-030 — EV-28 izi

| Prompt / AC | Gerçek kaynak | Kanıt |
|---|---|---|
| P-28.1 / AC-28.1/2 | [saf plan](../../lib/features/reminders/domain/task_reminder_plan.dart) | [hatırlatma testleri](../../test/task_reminders_test.dart): filtre/tarih/sıra/60/successor |
| P-28.2 / AC-28.2/3/4 | [port](../../lib/features/reminders/domain/reminder_repository.dart), [native adaptör](../../lib/features/reminders/data/native_reminder_repository.dart), [VM](../../lib/features/reminders/application/task_reminder_view_model.dart), [kaynak bağlama](../../lib/app/task_reminder_workspace.dart), [iOS](../../ios/Runner/AppDelegate.swift), [main](../../lib/main.dart) | Aynı hedefli test dosyası: ret/tercih/scope yarışları/kapat/güncelle/gerçek model/resume; native build, OS kabulü ayrı |
| P-28.2 / AC-28.5 | [ayar](../../lib/features/reminders/presentation/task_reminder_settings.dart), [TaskPage](../../lib/features/tasks/presentation/task_page.dart), [editör açıklaması](../../lib/features/tasks/presentation/task_editor.dart), [SessionApp](../../lib/app/session_app.dart), [EvOrtakApp](../../lib/app/evortak_app.dart) | 320/2x ve mevcut zil→ayar→aç/kapat; kişisel akış/UID kontrolleri |
| P-28.3 / AC-28.6 | [DEV-030](../dogrulama/DEV-030.md) | 25 farklı hedefli Flutter; analiz/normal iOS/veri ve gerçek manuel sınır |

29 küme/103 prompt/165 AC. Yeni cihaz tercihi Firestore koleksiyonu, ayar modalı bağımsız final ekranı sayılmadı.


## DEV-031 — EV-29 izi

| Prompt / AC | Kaynak | Gerçek kanıt |
|---|---|---|
| P-29.1 / AC-29.1/2/3 | [Para/pay domain](../../lib/features/expenses/domain/expense_split.dart) | [Yeni testler](../../test/expense_planner_test.dart): kesin parse/sınır/sıra/100/900/invariant/immutable |
| P-29.2 / AC-29.4/5 | [VM](../../lib/features/expenses/application/expense_planner_view_model.dart), [sayfa](../../lib/features/expenses/presentation/expense_planner_page.dart), [Evim girişi](../../lib/features/household/presentation/household_page.dart) | Aynı yeni dosya: draft/üye/scope/verified/özel toplam/320-2x/giriş-geri; [mevcut Evim](../../test/household_page_test.dart) 13 ilgili test |
| P-29.3 / AC-29.6 | [DEV-031](../dogrulama/DEV-031.md), [modül](../modules/masraf-paylastirma.md) | 28 farklı hedefli Flutter; analiz/native/veri ve manuel sınır |

30 küme/106 prompt/171 AC. Kalıcı finans backend/borç yok; önizleme 15 online yapı sayımını artırmaz.


## DEV-032 — EV-30 izi

| Prompt / AC | Kaynak | Kanıt |
|---|---|---|
| P-30.1 / AC-30.1/2/3 | [Masraflar](../../lib/features/expenses/presentation/expenses_page.dart), [AppTab/gezinme](../../lib/app/evortak_app.dart), [SessionApp davet](../../lib/app/session_app.dart) | [Altı yeni test](../../test/expenses_tab_test.dart): sıra/hesap/ev/UID/loading/320-2x |
| P-30.2 / AC-30.4 | [Hesap](../../test/account_page_test.dart), [tek davet/UID testi](../../test/household_page_test.dart), [DEV-032](../dogrulama/DEV-032.md) | 11 farklı hedefli kontrol; para/backend tekrarı yok; analiz/native/veri ve manuel ayrı |

31 küme/108 prompt/175 AC. Demo finans yerine çalışan hesaplama girişi aktarıldı.


## DEV-033 — EV-31 tam finans, fiş ertelendi

| Prompt / AC | Kaynak / kanıt | Gerçek durum |
|---|---|---|
| P-31.1 / AC-31.1…4 | [PaymentLedger](../../lib/features/expenses/domain/payment_ledger.dart), [12 domain testi](../../test/payment_ledger_test.dart) | Testli bakiye/rezerv/taraf/reversal |
| P-31.2 / AC-31.5/6 | [FinanceEngine](../../lib/features/expenses/domain/finance_engine.dart), [FinanceRecord](../../lib/features/expenses/domain/finance_record.dart), [finans testleri](../../test/finance_module_test.dart) | Gider/fatura/ay sonu/iptal/geçmiş |
| P-31.3 / AC-31.7/8 | [Repository port](../../lib/features/expenses/domain/finance_repository.dart), [Firestore adaptör](../../lib/features/expenses/data/firestore_finance_repository.dart), [guard wire plan](../../lib/features/expenses/data/finance_guard_plan.dart), [rules](../../firebase/firestore.rules), [üretici](../../tool/generate_finance_rules.py), [fixture](../../tool/generate_finance_fixtures.dart), [doğrudan test](../../tool/check_finance_rules.py), [üyelik adaptörü](../../lib/features/household/data/firestore_household_repository.dart) | 69 finans demo testi; yanlış aktör/pay/guard/proof/yarış ve 12 farklı kişiye yeniden paylaşım |
| P-31.4 / AC-31.9 | [VM](../../lib/features/expenses/application/finance_view_model.dart), [scope](../../lib/app/finance_workspace.dart), [liste paneli](../../lib/features/expenses/presentation/finance_panel.dart), [form](../../lib/features/expenses/presentation/expense_editor.dart), [detay](../../lib/features/expenses/presentation/expense_detail_page.dart), [ana sayfa](../../lib/features/expenses/presentation/expenses_page.dart), [composition](../../lib/main.dart), [session](../../lib/app/session_app.dart), [kabuk](../../lib/app/evortak_app.dart) | VM/widget/320-2x kanıtlı; gerçek hesap manuel kabulü bekler |
| P-31.5 / AC-31.10/11 | [Fatura planı](../../lib/features/expenses/domain/bill_reminder_plan.dart), [alarm workspace](../../lib/app/task_reminder_workspace.dart), [native](../../ios/Runner/AppDelegate.swift), [hatırlatma modeli](../../lib/features/reminders/domain/task_reminder_plan.dart), [ayar](../../lib/features/reminders/presentation/task_reminder_settings.dart) | Fatura yerel alarm kod/testli; gerçek OS kabulü bekler. Fiş açık kullanıcı ertelemesi |
| P-31.6 / AC-31.12 | [Sonuç](../dogrulama/DEV-033.md), [regresyon runner](../../tool/check_finance_regression.py), [manuel kabul](../dogrulama/MASRAFLAR-MANUEL-TESTLER.md) | 246 tam Flutter, son wire değişimi sonrası 43 hedefli; 352 mevcut backend regresyon; native/veri koruma |

32 küme/114 prompt/187 AC. Kontrol kapsamı sonuç kaydında; 187 AC'nin tamamı geçti veya final tamamlandı demek değildir. [Önizleme VM](../../lib/features/expenses/application/expense_planner_view_model.dart) gerçek formda 12 kişi sınırını da uygular; bağımsız eski hesaplayıcı kalıcılık yazmaz.

## DEV-034 — EV-32 kalan plan, yalnız belge

| Prompt / AC | Gerçek çıktı / kontrol | Durum |
|---|---|---|
| P-EV-32.1 / AC-EV-32.1 | [HTML değerlendirmesi](PROTOTIP-REFERANSI.md), [mevcut/hedef envanter](KALAN-PLAN.md), kaynak incelemesi | Gerçek 7/11 ile plan 15/15 ayrıldı |
| P-EV-32.2 / AC-EV-32.2/3 | [KALAN-PLAN](KALAN-PLAN.md), [veri](04-veri-modeli.md), [ekran](05-ekranlar-ve-akislar.md), [yetki](06-yetkilendirme.md), [mimari](03-teknik-mimari.md) | 8 anlamlı yapı + 4 ekran hedefi, göç/test/kartsız kapıları; implementasyon değil |
| P-EV-32.3 / AC-EV-32.4 | [Güncel sıra](AKTARIM-PLANI.md), [karar](../modules/KARAR-KAYDI.md), [AGENTS](../../AGENTS.md), [sonuç](../dogrulama/DEV-034.md) | Belge bağlantı/sayım ve uygulama kaynağı koruma; Flutter/backend testi tekrarlanmadı |

33 küme/117 prompt/191 AC. Yeni dört AC plan belgesi kabulüdür; 15 yapı/15 ekranın veya bütün ürünün tamamlanma beyanı değildir.

## DEV-035 — EV-33 finans ret uyarısı

| Prompt / AC | Kaynak / kanıt | Gerçek durum |
|---|---|---|
| P-EV-33.1 / AC-EV-33.1 | [VM](../../lib/features/household/application/household_view_model.dart), [hedefli test](../../test/household_finance_feedback_test.dart) | İşlem açıklaması canlı okuma hatasından ayrı korunur |
| P-EV-33.2 / AC-EV-33.2/3 | [Evim ekranı](../../lib/features/household/presentation/household_page.dart), aynı test | Üç ret uyarısı, iptal/başarı/scope/320-2x |
| P-EV-33.3 / AC-EV-33.4 | [Sonuç](../dogrulama/DEV-035.md), [manuel paket](../dogrulama/MASRAFLAR-MANUEL-TESTLER.md) | 7 yeni hedefli + 28 mevcut ev kontrolü; native/veri; 12/13 bekliyor |

34 küme/120 prompt/195 AC. Uyarı yeni ekran değildir; gerçek 7/11 aynı.

## DEV-036 — EV-34 görev ayrıntısı ve gerçekleşme geçmişi

| Prompt / AC | Gerçek kaynak/kanıt | Durum |
|---|---|---|
| P-34.1 / AC-34.1/2 | [TaskCompletion](../../lib/features/tasks/domain/task_completion.dart), [HomeTask](../../lib/features/tasks/domain/home_task.dart), [TaskRules](../../lib/features/tasks/domain/task_rules.dart), [SharedTaskRules](../../lib/features/tasks/domain/shared_task_rules.dart) | Immutable olay, shared pointer, JSON/legacy koruma |
| P-34.2 / AC-34.3…5 | [Task adaptörü](../../lib/features/tasks/data/firestore_task_repository.dart), [generic batch kancası](../../lib/features/household/data/firestore_record_repository.dart), [rules](../../firebase/firestore.rules) | Atomik complete/undo/state-marker, history delete kapalı |
| P-34.3 / AC-34.6/7 | [port](../../lib/features/tasks/domain/task_history_repository.dart), [detay VM](../../lib/features/tasks/application/task_detail_view_model.dart), [Task VM](../../lib/features/tasks/application/task_view_model.dart) | Pending/cache/error/stale/scope |
| P-34.4 / AC-34.8/9 | [TaskDetailPage](../../lib/features/tasks/presentation/task_detail_page.dart), [TaskPage girişi](../../lib/features/tasks/presentation/task_page.dart) | E12 ayrı route; silinen kaydın geçmişi |
| P-34.5 / AC-34.10 | [domain/VM/widget](../../test/task_history_detail_test.dart), [gerçek adaptör](../../test/task_history_repository_test.dart), [raw history güvenliği](../../tool/check_task_history_rules.py), [legacy fixture helper](../../tool/task_history_fixtures.py), [ilgili backend runner](../../tool/check_task_history_regression.py) | Hedefli gerçek kanıt; fixture helper yetki bypass etmez |
| P-34.6 / AC-34.10 | [Sonuç](../dogrulama/DEV-036.md), [manuel paket](../dogrulama/GOREV-AYRINTISI-GECMIS-MANUEL-TESTLER.md) | Native/yayın/veri ve belge; kullanıcı kabulü bekler |

35 küme/126 prompt/205 AC. Yeni 8/12 envanteri gerçek şema/route'a dayanır; final tamamlandı beyanı değildir.

## DEV-037 — EV-35 gerçek görev isteği
| Prompt / AC | Kaynak ve kanıt |
|---|---|
| P-EV-35.1 / AC-EV-35.1 | test/task_wire_backend_test.dart → gerçek FirestoreTaskRepository.save batch; tool/task_wire_bridge.py → raw demo backend; önce 1000 ifade ret |
| P-EV-35.2 / AC-EV-35.2/3 | firebase/firestore.rules taskTransition; birleşik sıra/undo/rename/claim/save ve 396 ilgili backend kontrolü |
| P-EV-35.3 / AC-EV-35.4 | [DEV-037](../dogrulama/DEV-037.md), [JSON](../dogrulama/DEV-037-sonuclar.json); yayın/analiz gerçek, native gereksiz; aktif kaybolma nedeni ve canlı kabul açık |

## DEV-038 — EV-36 bildirim merkezi ve hesap tercihleri
| Prompt / AC | Gerçek kaynak | Kontrol / sınır |
|---|---|---|
| P-36.1 / AC-36.1/2 | notifications/domain models/plan | notification_test strict codec/recipient/determinism; gerçek source writer |
| P-36.2 / AC-36.3/4/5 | FirestoreNotificationRepository.addNotification; task/finance/invitation repository; rules notification functions/private user paths | check_notification_rules.py; task_wire_backend_test.dart (20 görevli bulk dahil); finance_notification_wire_test.dart (12 katılımcı/bütün payment sonuçları); 516 ilgili backend |
| P-36.3 / AC-36.6/7 | NotificationRepository/FirestoreNotificationRepository, NotificationViewModel/Workspace | notification_test.dart metadata/preferences/pagination/late link; notification_workspace_test.dart gerçek UID/verified/home/logout |
| P-36.4 / AC-36.8/9/10 | NotificationPage/TargetGuard; AccountPage, SessionApp/EvOrtakApp/main composition | 320/2x/iptal/link/guard ve account_page/task_reminders regresyonu; OS gerçeği manuel ayrı |
| P-36.5 / AC-36.5/10/11 | check_notification_regression.py/check_notification_wires.py; hedefli Flutter | [DEV-038 kanıtı](../dogrulama/DEV-038.md), [JSON](../dogrulama/DEV-038-sonuclar.json); yeni native/imza/yayın/veri koruma |
| P-36.6 / AC-36.12 | Veri/UI/yetki/UR/matris/envanter ve PDD güncellemeleri | [Tek Ali/Saner/Mert manuel paket](../dogrulama/BILDIRIM-MERKEZI-MANUEL-TESTLER.md); kullanıcı kabulü bekler, sonraki modül yok |

## DEV-039 — EV-37 hedefli hesap/bildirim UI
| P/AC | Kaynak | Gerçek kontrol |
|---|---|---|
| P-37.1 / AC-37.1/2 | AccountPage.inline name/Düzenle; aynı AccountNameEditor | account_name_test yeni uzun ad/320/2x/44pt ve mevcut save/iptal/UID |
| P-37.2 / AC-37.3/4 | NotificationEntry; TaskPage + EvOrtakApp; AccountPage | notification_entry_test zil/badge/ortak route/local alarm/guard/fallback/320-2x |
| P-37.3 / AC-37.5 | [Sonuç](../dogrulama/DEV-039.md) | 36 hedefli test/analiz/native/hash; backend aynı, yeni yapı/ekran yok |

## DEV-040 — EV-38 v1.1 karşılıklı yönetici devri

UR-11/K-11-02 ve DR-02/03/04/07/08 → [koddan önce 6 prompt/12 AC](../prompts/38-karsilikli-yonetici-devri.md) → aşağıdaki gerçek kaynak/test izi. v1.1 odak/epoch ayrıntıları ilgili koddan önce eklendi.

| Prompt / kabul | Kaynak | Doğrulama |
|---|---|---|
| P-38.1 / AC-38.1/2 | `lib/features/admin_transfers/domain/admin_transfer.dart`, `admin_transfer_repository.dart` | `test/admin_transfer_test.dart`: katı tür/alan, rol/hedef/nesil |
| P-38.2 / AC-38.3…6 | `lib/features/admin_transfers/data/firestore_admin_transfer_repository.dart`, `firebase/firestore.rules` adminCreating/adminDeciding/adminHomeChange | `tool/check_admin_transfer_rules.py` 84; `test/admin_transfer_wire_test.dart` gerçek transaction/finans/üyelik değişmezliği |
| P-38.3 / AC-38.7/8 | `lib/features/household/data/firestore_invitation_repository.dart`, `firestore_household_context.dart`, `domain/household.dart`, `presentation/household_page.dart` ve `invitation_list.dart`; `lib/features/notifications/domain/notification_models.dart`, `presentation/notification_page.dart`; `lib/app/evortak_app.dart`; rules currentInvitation/notificationAdmin | admin rules eski dönem/geri dönüş/alıcı; admin wire güncel davet/tek bildirim; notification ve household widget hedefli testleri |
| P-38.4 / AC-38.9/10 | `lib/features/admin_transfers/application/admin_transfer_view_model.dart`, `presentation/admin_transfer_page.dart`; `lib/app/household_models.dart`, `lib/features/account/presentation/account_page.dart`, `lib/main.dart` | admin_transfer_test: cache/late/UID/ev kaybı/hata, 320/2x, gerçek Evim route, bildirimdeki source odak |
| P-38.5 / AC-38.11 | `tool/check_admin_transfer_regression.py`, `tool/check_admin_transfer_wires.py` ve yukarıdaki testler | 600 backend kontrolü; 3 gerçek Dart writer; 90 tekil hedefli Flutter testinin geçer sonuçları; analiz/native/hash ayrıntısı sonuçta |
| P-38.6 / AC-38.12 | [Tam sözleşme](../modules/yonetici-devri.md), [sonuç](../dogrulama/DEV-040.md), [tek manuel paket](../dogrulama/YONETICI-DEVRI-MANUEL-TESTLER.md) | Gerçek D11/E14: 11/14; kullanıcı kabulü beklenir; sonraki modül yok |

Güncel 39 küme/144 prompt/238 AC; 12 UR/56 K/8 DR. Sunumda öğretmen kabulü veya final 15/15 iddiası değildir.

## DEV-041 — EV-39 v1.2 finans V2

UR-07/08/10/11 ve DR-02/04/07/08 → koddan önce yedi küçük prompt/on sekiz AC → aşağıdaki gerçek kaynak/kanıt. İfade bütçesi/dönem tekrarı ayrıntıları ilgili değişiklikten önce v1.1/v1.2'ye eklendi.

| Prompt / kabul | Gerçek kaynak | Gerçek test |
|---|---|---|
| P-39.1 / AC-39.1…3 | `lib/features/expenses/domain/finance_lifecycle.dart`, `finance_record.dart`, `finance_engine.dart` | `test/finance_v2_test.dart`, `test/finance_module_test.dart`, `tool/check_finance_v2_rules.py` |
| P-39.2 / AC-39.4…7 | `lib/features/expenses/data/finance_migrator.dart`; rules migrationInit/Step/Activation/Payment/Correction, immutable archive | `test/finance_v2_wire_test.dart` gerçek migrator; `tool/check_finance_v2_rules.py` source değişimi sonrası abort/restart, tam cursor/immutable; `tool/check_finance_v2_boundary.py` 1500 adım |
| P-39.3 / AC-39.8…10 | `firestore_finance_repository.dart`, mevcut `finance_guard_plan.dart`/PaymentLedger; rules fPaymentLegacy/V2 + activePayment/Correction; notificationPayment canonical kaynağı | `test/finance_notification_wire_test.dart`, `test/finance_v2_wire_test.dart`; doğrudan raw yetki/atomiklik/rezerv yarışı |
| P-39.4 / AC-39.11/12 | BillTemplate + FinanceEngine template prepare, repository ensure/update/advance | V2 domain ve gerçek writer: eski gider eşitliği, creator ret, durdur/devam, 31→28→30/31, aynı dönem tekliği |
| P-39.5 / AC-39.13/14 | `finance_view_model.dart`, `presentation/finance_lifecycle_panel.dart`, `finance_panel.dart`, `expense_detail_page.dart`; `firebase/firestore.indexes.json` | `finance_v2_test.dart` scope/late/abort/320-2x/Vazgeç; gerçek group sorgu ve filtre writer testi; mevcut alarm/sekme regresyonu |
| P-39.6 / AC-39.15/16 | `tool/generate_finance_v2_boundary.dart`, `check_finance_v2_boundary.py`, `check_finance_v2_regression.py`, `check_finance_v2_wires.py` | [Tek gerçek sonuç](../dogrulama/DEV-041.md): yeni+etkilenen backend, 500/1000 sınır, 12→12 farklı kişi, 4 gerçek writer, 76 hedefli Flutter |
| P-39.7 / AC-39.17/18 | [Sürüm/göç sözleşmesi](../modules/finans-v2.md), [sonuç](../dogrulama/DEV-041.md), [manuel](../dogrulama/FINANS-V2-MANUEL-TESTLER.md) | Yayın/imza/Keychain/7 hash/gerçek 14-14; manuel ve push ayrı bekler |

Güncel **40 küme/151 prompt/256 AC**, 12 UR/56 K/8 DR. Teknik göç arşivi/marker, ekran içi kart/filtre veya hydrated model sayıyı doldurmak için eklenmedi.

DEV-042 / EV-40: P-40.1→finance_panel.dart (özet/kart/nav), P-40.2→finance_lifecycle_panel.dart (başlıklı gerçek filtreler/sakin kartlar), P-40.3→notification_page.dart (liste önce/ayar sonra), P-40.4→test/finance_ui_test.dart ve mevcut finance_v2/finance_module/expenses_tab/notification/notification_entry testleri, analiz/native/hash ve [sonuç](../dogrulama/DEV-042.md). AC-40.1…5; 41 küme/155 prompt/261 AC, 14/14 aynı.

## DEV-043 — EV-41 arşiv kaynak-test izi
| Prompt / kabul | Gerçek kaynak | Gerçek doğrulama |
|---|---|---|
| P-41.1 / AC-41.1/2 | `lib/features/archives/domain/home_archive.dart` | `test/home_archive_test.dart` katı model; `tool/check_archive_rules.py` eski closed grant ret |
| P-41.2 / AC-41.3/4 | `lib/features/archives/data/firestore_home_archive_repository.dart`; rules archivePath/Reader, householdArchives ve son-üye kapanış kapısı | 75 arşiv raw kontrolü; `test/home_archive_wire_test.dart` gerçek archive triple/idempotent |
| P-41.3 / AC-41.5/6 | Aynı repository kategori/V1-V2 okuma, seçili source read kuralları | raw tüm source read/write/delete ve UID list; gerçek writer iki finans sürümü/üyelik yokken read |
| P-41.4 / AC-41.7/8 | `home_archive_view_model.dart`, `home_archive_page.dart`; household_workspace/main/account_page/household_page/evortak_app bağları | 8 yeni model/VM/widget: Hesabım route, no active home, UID/late, 320/2x, onay iptali; 24 mevcut hesap/ev testi |
| P-41.5 / AC-41.9/10 | `tool/check_archive_regression.py`, `check_archive_wires.py`, güncel docs ve native | [744 backend/5 gerçek writer/32 Flutter ve gerçek yayın durumu](../dogrulama/DEV-043.md) |

Koddan önce 5 prompt/10 AC; v1.1 last closure ayrıntısı ilgili koddan önce. Güncel 42 küme/160 prompt/271 AC; 12 UR/56 K/8 DR. Teknik envanter15/15; ilk inceleme sonrası açık kullanıcı onayı alındı ve canlı rules yayımlandı. Manuel/final kabul bekler.

## DEV-044 — EV-42 UI kaynak–test izi
| Prompt / AC | Gerçek kaynak | Doğrulama |
|---|---|---|
| P-42.1 / AC-42.1/2 | [Ortak stil](../../lib/app/swift_style.dart), [uygulama teması](../../lib/app/evortak_app.dart), [sunum bileşenleri](../../lib/core/presentation/experience_widgets.dart) | experience_ui: açık/koyu kontrast ≥4.5,320/2x; mevcut hesap/form/ev/finans/arşiv UI kontrolleri |
| P-42.2 / AC-42.3/4 | EvOrtakApp AppTab/_select/_homeArea ve mevcut HouseholdPage | experience_ui misafir ve hesap kaybı; expenses_tab davet+hesap yönü; household_page/account_page/home_archive kapsamı |
| P-42.3 / AC-42.5/6 | [Bugün](../../lib/features/tasks/presentation/task_page.dart), [alışveriş](../../lib/features/shopping/presentation/shopping_page.dart) | experience_ui gerçek gelecek görev sayımı/ekle iptali, alışveriş miktar/alındı/geri alma ve alarm durum/izin çağrısı; task_reminders/notification_entry/bulk_task_repair |
| P-42.4 / AC-42.7/8 | [Hesap](../../lib/features/account/presentation/account_page.dart), [Evim](../../lib/features/household/presentation/household_page.dart), [masraf](../../lib/features/expenses/presentation/expenses_page.dart) ve ortak stil | account_name/household_page/expenses_tab/finance_ui/finance_module/home_archive |
| P-42.5 / AC-42.9/10 | [Yeni test](../../test/experience_ui_test.dart), [EV-42](../prompts/42-genel-ui-deneyimi.md) ve belgeler | [105 tekil testin farklı koşuları,10 fixture görseli, analiz, imzalı native ve7 hash koruması](../dogrulama/DEV-044.md) |
Koddan önce5 prompt/10 AC;43/165/281. Gerçek kaynak/ekran15/15 aynı. Görsel kullanıcı kabulü ve sonraki final aşaması ayrı.

## DEV-045 — EV-43 kaynak–test izi
| Prompt / AC | Kaynak | Doğrulama |
|---|---|---|
| P-43.1 / AC-43.1/2 | [Evim](../../lib/features/household/presentation/household_page.dart), [kapsamlı alt görünüm](../../lib/features/household/presentation/household_section_page.dart), aynı InvitationList | home_sections_ui; household_page kopyala/paylaş/iptal/geçmiş/rol/ad/çıkar/ayrıl; home_archive onay iptali |
| P-43.2 / AC-43.3/4 | [Hesap](../../lib/features/account/presentation/account_page.dart); scope-bound alt route/homeID/owner guard | home_sections_ui profil/tercih/çıkış sırası, form validasyonu/yazmadan geri, rol/üyelik/hesap değişimi; account_page/name ve notification_entry |
| P-43.3 / AC-43.5/6 | [Yeni test](../../test/home_sections_ui_test.dart), güncel eski UI testleri ve [EV-43](../prompts/43-evim-hesabim-duzeni.md) | [53 tekil test/320-2x/4 fixture görsel/analiz/imzalı native/7 hash](../dogrulama/DEV-045.md) |
Koddan önce3P/6AC;44/168/287, teknik15/15 aynı. Kullanıcı görsel kabulü bekler.

## DEV-046 — EV-44 filtre/ayrıntı UI izi
| Prompt / AC | Gerçek kaynak | Gerçek kontrol |
|---|---|---|
| P-44.1 / AC-44.1/2 | [SheetChoiceField](../../lib/core/presentation/sheet_choice_field.dart), [finance panel](../../lib/features/expenses/presentation/finance_lifecycle_panel.dart) | detail_ui bütün11 gerçek filtre değeri/320-2x, Vazgeç-query, loading, home kaybı; mevcut finance_ui |
| P-44.2 / AC-44.3/4 | [Görev ayrıntısı](../../lib/features/tasks/presentation/task_detail_page.dart), [sunum bileşenleri](../../lib/core/presentation/detail_widgets.dart) | task_history_detail eski/silinmiş görev, doğru aktör, silme iptali/kapsam; detail_ui bilgi/ana eylem/iki tema |
| P-44.3 / AC-44.5/6 | [Masraf ayrıntısı](../../lib/features/expenses/presentation/expense_detail_page.dart), aynı finans domain/VM | detail_ui doğru kuruş/isim/alacaklı onayı iptali; finance_module/v2 yanlış taraf/geri çekme/geçmiş/metadata |
| P-44.4 / AC-44.7/8 | [Yeni UI testi](../../test/detail_ui_test.dart), güncel eski rol assertionları, [EV-44](../prompts/44-filtre-ayrinti-ui.md) | [56/56, analiz, imzalı native ve7 kişisel hash](../dogrulama/DEV-046.md), kullanıcı görsel kabulü ayrı |
45/172/295;12 UR/56 K/8 DR ve15/15 aynı.


## DEV-047 — Gider fişi
[EV-45](../prompts/45-gider-fisi.md): P45.1/AC1–3 → `expense_receipt.dart`, `firebase_receipt_repository.dart`, Firestore rules → domain/VM +`check_receipt_rules.py` atomik lifecycle/yarış. P45.2/AC4–6 → picker, quota+Storage rules →80 demo dosya/yetki/kota/arşiv. P45.3/AC7–8 → ReceiptViewModel/ReceiptPanel +expense/archive capability →11 fiş testinde iptal/late UID/320×2/read-only. P45.4/AC9–10 →327 etkilenen backend/38 mevcut Flutter kontrolü +analiz/iOS/belgeler; [tek gerçek sonuç](../dogrulama/DEV-047.md). Tam dosya kökü `lib/features/receipts/`; entegrasyon `features/expenses` ve `features/archives`. Canlı kurulum doğrulandı; fiş manuel kabulü ve eski iki cihaz/OS açıkları bekler.


## DEV-048 — Fiş görünürlüğü
[EV-46](../prompts/46-fis-gorunurlugu.md) P46.1/AC1–2 → ReceiptPanel/ExpenseDetailPage → receipt_module_test +receipt_visibility_test; P46.2/AC3–4 → ExpenseEditor/FinancePanel/startPicker → kayıt ACK/iptal/hata/late scope/String route tests. P46.3/AC5–6 → ReceiptBadgeSource/FirestoreFinanceRepository/ReceiptBadges +receipt list rules → tek abonelik/no downloads/28 demo sorgu kontrolleri. P46.4/AC7–8 →38 Flutter/80 eski fiş rules/analiz/imzalı iOS7 hash/canlı exact kaynak. [Tek sonuç](../dogrulama/DEV-048.md), [4 manuel](../dogrulama/FIS-UI-MANUEL-TESTLER.md).


## DEV-049 — Masraf belgesi ve inceleme
[EV-47](../prompts/47-masraf-belgesi.md) P47.1/AC1–3 → ExpenseDocument/GalleryReceiptPicker/file_selector/ExpensePDFInspection → expense_document_test +native Swift8. P47.2/AC4–6 → ReceiptPanel/DocumentViewerPage/ExpenseDocumentView → gerçek matrix pinch/çift dokunma/reset/native bytes/scope/320×2. P47.3/AC7–8 → additive MIME Firestore+Storage →40 PDF backend+80 eski ek;49 hedefli Flutter. P47.4/AC9–10 → normal imza/7 hash/canlı exact kaynak/belgeler. [Tek sonuç](../dogrulama/DEV-049.md), [4 manuel](../dogrulama/BELGE-MANUEL-TESTLER.md).


## DEV-050 — Belge kaldırma görünümü
EV-48 P48.1/AC1–2 → ReceiptPanel._remove → mevcut kaldırma iptal/onay testi1 geçti; P48.2/AC3–4 → analiz/normal imzalı iOS/kaldırmadan güncelleme/7 hash ve tek görsel kontrol. [Kanıt](../dogrulama/DEV-050.md); backend yayını/geniş regresyon yok.

DEV-050 v1.1 / AC48.5: köşeli kaldır menüsü yuvarlatıldı; mevcut2 hedefli kontrol geçti.49/186/328;16/15 aynı. [Kanıt](../dogrulama/DEV-050.md).

## DEV-051 — Çakışma sonrası canlı liste
P49.1/AC49.1–3 → RecordViewModel → record_stream_recovery_test4; P49.2/AC49.4–5 → offline/görev/alışveriş60 test, native ve tek manuel tekrar. [Kanıt](../dogrulama/DEV-051.md).
