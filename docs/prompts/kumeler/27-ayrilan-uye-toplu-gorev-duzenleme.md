# EV-27 — Ayrılan üyelerin açık görevlerini toplu düzenleme

22 Aralık 2026 · v1.0 · Koddan önce. Kullanıcı önerilen önizleme→Uygula toplu düzeltmeyi istedi. UR-04/05/12, yeni kullanıcı K-05-05, KD-10/DEV-026 ve DR-06. Öğretmen şart/PDD/mimari ve hedefli test tercihi korunur.

### P-EV-27.1 — Saf düzeltme planı
Yalnız açık ortak task'ta inaktif assignedTo veya rotation üyeleri etkilensin. Domain planı önce/sonra immutable liste üretir; tamamlanmış/kişisel/sağlam görev, başlık/tarih/repeat/claim/previous-next bağlantısı korunur, silme/tamamlama olmaz. Sıradan bütün inaktif kişiler çıkarılır: en az iki kişi kalırsa mevcut aktif sorumlu korunup index düzeltilir; mevcut kişi ayrılmışsa eski sıradaki bir sonraki aktif kişi alınır. Daha az kişi kalırsa rotation kapanır; aktif sorumlu korunur, ayrılan sorumlu seçilmiş güncel kişiye atanır. Sırasız ayrılan sorumlu da seçilene atanır. Tek paket için uygulama sınırı 100 değişen görev; sınırda sessiz parçalama veya kısmi yazma yok. AC-EV-27.1/2/3.

### P-EV-27.2 — Önizleme, stale ve atomik uygulama
TaskVM önizlemeyi kendi scope token'ına/current üye kümesine bağlar. Uygula öncesi güncel affected kümesi/önceki görev imzası/üyelik/target karşılaştırılsın; eklenen/silinen/değişen ilgili görev veya gözlenen üyelik farkı yeni önizleme gerektirsin. Tek RecordVM.change/repository save ile current liste+değişen kayıtlar, mevcut _state revision ve batch kullanılır; backend ret bütün paketi geri alır. UID/home değişiminde modal eski içeriği gizleyip apply kapatır. UI yalnız mevcut Evimiz'de ilgili görev varsa toplu düğme, kişi seçimi, görev sayısı/yeni sorumlu-sıra ve Uygula/Vazgeç; pending DEV-024 notice/retry korunur. Başlamış pakette Kapat iptal değildir. AC-EV-27.2/3/4/5.

### P-EV-27.3 — Hedefli kanıt ve normal güncelleme
Yeni domain/VM/widget plan ve atomic-failure/no-duplicate, stale tasks/membership/UID scope, cancel, 100 sınırı, 320/2x ile ilgili sıra/atama testleri. Yalnız yeni bulk task backend demo: çok kaydı tek revision düzeltme, stale/invalid target/başka ev/guest/member çıkışı ret ve paketin tamamının korunması; tüm uygulama/security suite tekrarı yok. Analiz, normal iOS/Keychain ve kişisel JSON korunumu. Rules/şema değişmiyorsa deploy yok; yeni Ali/Saner/Mert manuel kabulü ayrı. AC-EV-27.1…6.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-27.1 | Yalnız inaktif sorumlu/sıralı açık ortak görevler değişir; kişisel/geçmiş/sağlam görevler korunur |
| AC-EV-27.2 | Sıra filtreleme/reindex/sonraki aktif kişi ve küçük sıra kapatma doğru; seçili kişi aktif olmalı |
| AC-EV-27.3 | Önizleme/cancel yazmaz; tek save/revision atomik, ret kısmi başarı değildir, 100 sınırı aşılmaz |
| AC-EV-27.4 | İlgili görev/üyelik/target/scope stale ise yeni önizleme gerekir; eski modal başka UID/ev verisi yazamaz |
| AC-EV-27.5 | Mevcut kartlarda toplu düğme ve erişilebilir preview; pending/retry/close doğru, 320/2x taşmaz |
| AC-EV-27.6 | Hedefli otomatik/native/veri kanıtı ve yeni manuel kabul ayrı; 15+15 şişirilmez |

Çıktılar: küçük saf repair domain'i, TaskVM, TaskPage ve preview sheet, hedefli test/backend araçları/PDD. Yeni yetki/şema, otomatik üyelik silme, borç/finans davranışı veya arka planda kendiliğinden düzeltme yok. Üyelik güncellemesi henüz cihaza gelmemişse uygulama bunu biliyor sayılmaz; backend mevcut üyelik/revision yetkisini yine doğrular. Gözlenen üyelik değişimi apply öncesi reddedilir. Kullanıcının açık Uygula seçimi bu kayıtlarla sınırlı düzenleme iznidir.
