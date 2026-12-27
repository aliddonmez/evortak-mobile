# EV-34 — Görev ayrıntısı ve gerçek gerçekleşme geçmişi

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

23 Aralık 2026 · v1.1 · İlk sözleşme v1.0 koddan önce, state-marker v1.1 ilgili değişiklikten önce, DEV-036. DR-02/03/04/05/06/07/08 ve UR-04/05/12; AGENTS, KALAN-PLAN Faz 1, öğretmen PDD örneği ve PROTOTIP-REFERANSI görev ayrıntısı/tamamlama akışı esas. Kart/Blaze/fiş ve sonraki modüller kapsam dışı.

### P-EV-34.1 — Gerçekleşme domain ve veri sözleşmesi
`taskCompletions/{event}` immutable tamamlanma snapshot'ı; kimlik `taskId_revision`, görev ID/başlık/sorumlu/üstlenen/gerçek yapan/ad/tarih/tekrar/sıra, server completedAt, nullable undoneAt/undoneBy, createdRevision/revision. Yeni tamamlanan task optional completionId taşır. Geri alma aynı event'i yalnız undo alanlarıyla işaretler; tekrar tamamlama farklı revision ile yeni event. Görev fiziksel silinse de event silinmez. Legacy task'ta pointer yoksa gerçek mevcut metadata ayrı gösterilir, geçmiş uydurulmaz. Kişisel JSON şeması değişmez. AC-EV-34.1/2.

### P-EV-34.2 — Backend atomiklik ve yetki
Mevcut tasks/_state revision batch mekanizması korunur. Repository değişen görev için history yazılarını aynı batch'e ekler; shopping default hook no-op. Tamamlama yeni event ve task pointer olmadan kabul edilmez. History create yalnız aynı geçişin gerçek actor/server zamanı/önceki snapshot ile; undo yalnız bağlı task aynı revision'da geri alınırsa. History silme/serbest düzenleme/uydurma actor/tarih yasak; güncel ev verified üyeliği read/write kapısı. Eski client yeni tamamlamayı geçmişsiz yazamaz; legacy undo desteklenir. AC-EV-34.3/4/5.

### P-EV-34.3 — History repository ve ViewModel
TaskHistoryRepository capability portu; Firestore adaptörü taskId eşitlik sorgusunda o görevin tüm olaylarını, ev geçmişi girişinde son 100 olayı sunar. Sıralama domain/VM'de; genel listede sınır açık. Cache/pending metadata başarıdan ayrılır, pending server tarih bilinmiyorsa etiketlenir. Bozuk history hata verir, boş/başarı gibi gösterilmez. TaskDetailViewModel görev+history durumunu bağlar; dispose ve UID/home değişimi eski veriyi gizler. AC-EV-34.6/7.

### P-EV-34.4 — İşlevli ayrı detay ekranı
Mevcut hızlı tamamla/undo korunur; kartta Ayrıntılar ve ortak alanda Görev geçmişi girişi. Detayda gerçek sorumlu/üstlenen/yapan, tarih/tekrar/sıra, mevcut görev eylemleri, history ve eksik legacy geçmiş açıklaması. Silme onaylı, history kalır; silinen görevin olaylarından detay tekrar açılır. Kişiselde yalnız gerçek mevcut yerel metadata; backend geçmişi varmış gibi gösterilmez. Loading/error/empty/bulunamadı/iptal/pending, 320/2x ve isCurrent guard. AC-EV-34.8/9.

### P-EV-34.5 — Katman ve geriye uyum testleri
Domain/wire plan, codec legacy/pending/bozuk kayıt, VM scope/dispose/stream hata ve widget eylem/320-2x testleri. Backend gerçek complete/undo/recomplete/delete/tekrar/sıra/yarış, eksik/forged history, ilgisiz ev/ayrılmış/unverified/guest, immutable snapshot ve stale/duplicate doğrudan test. Eski görev güvenlik fixture'ları yeni atomik wire'a açık helper ile uyarlanır; history eksikliği testleri ham REST kullanır. Görev yazısı/rules ortak altyapıyı etkilediğinden ilgili görev/backend regresyonu ve paylaşılan repository'nin shopping testleri gerekir; değişmeyen finans tam paketi rutin tekrar yok. AC-EV-34.10.

### P-EV-34.6 — Modül sonu gerçek kanıt ve kabul
Analiz, normal imzalı iOS/Keychain, kaldırmadan güncelleme, kişisel dosya hash koruma; yalnız Flutter rules yayını ve gerçek sonuç doğrulanınca 8 yapı/12 ekran envanteri. Modül/şema/yetki/ekran/PDD/kabul belgeleri birlikte güncellenir. Tek Ali yönetici/Saner-Mert üye manuel paketi ver ve kullanıcı sonucunu bekle; sonraki modüle geçme. Çalıştırılmayan manuel/OS testi bekler. AC-EV-34.10.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-34.1 | Gerçek yapan ile sorumlu/üstlenen snapshot ayrılır; geçersiz veri reddedilir |
| AC-EV-34.2 | Legacy pointer yokken uydurma history yok; kişisel JSON ve gerçek kayıtlar korunur |
| AC-EV-34.3 | Yeni complete task+history+revision atomik; eksik veya sahte snapshot ret |
| AC-EV-34.4 | Undo aynı history'yi işaretler, re-complete yeni event; stale/duplicate/yarış çoğaltmaz |
| AC-EV-34.5 | History keyfi update/delete ve yetkisiz ev erişimi ret; task silme geçmişi silmez |
| AC-EV-34.6 | Liste/pending/cache/hata doğru; bozuk geçmiş boş sayılmaz |
| AC-EV-34.7 | UID/ev kaybı ve dispose sonrası eski detay/history görünmez veya yazılmaz |
| AC-EV-34.8 | Ayrı route mevcut eylemler ve geçmişle çalışır; silinen görev geçmişten açılır |
| AC-EV-34.9 | İptal veri yazmaz; 320/2x ve hata/empty/legacy durumları kullanılabilir |
| AC-EV-34.10 | Hedefli gerçek test/rules/native/veri/belge kanıtı; tek manuel paket; sonraki modül yok |

Çıktı sınırı: tasks domain/data/application/presentation, generic repository hook, ilgili rules/test/tool ve teslim belgeleri. Finans/üyelik politikası, yeni ücretli servis, commit/push veya gerçek kullanıcı verisi silme kapsam dışı. [Gerçek görev](kayitlar/DEV-036-gorev-ayrintisi-gecmis.md), [sonuç](../dogrulama/DEV-036.md).

## v1.1 — Atomik state marker, ilgili değişiklikten önce
Dönüşümlü görev değerlendirme bütçesi için tasks/_state optional historyTaskId taşır. Yeni complete veya pointer'lı undo işleminde bu marker ilgili task olmalı; state belgesinin kendi allow kontrolü task+history'nin aynı revision/server actor/time bağını doğrular. Böylece pahalı kontrol her task ifadesine eklenmez. History create/update kendi immutable snapshot/yetki kontrolünü korur. Bir batch en çok bir complete/undo geçişi taşır (mevcut toggle API'si zaten tek görev); tekrar child/undo child silme aynı batch'te kalır. Bulk onarım yalnız açık görevleri düzenler ve marker gerektirmez. Eski iki alanlı state okunur; shopping state değişmez. Marker teknik metadatadır, yeni yapı sayılmaz. Fixture helper current wire'a marker ekler; ham eksik/forged marker testleri zorunlu.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Görev ayrıntısı ve gerçek gerçekleşme geçmişi.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-34.1, P-EV-34.2, P-EV-34.3, P-EV-34.4, P-EV-34.5, P-EV-34.6. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-34.1, AC-EV-34.2, AC-EV-34.3, AC-EV-34.4, AC-EV-34.5, AC-EV-34.6, AC-EV-34.7, AC-EV-34.8, AC-EV-34.9, AC-EV-34.10. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-036](../dogrulama/DEV-036.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-21 ve EV-23 üzerine gerçekleşme kaydını görevle atomik yaz. Silinen görev için geçmiş korunur ve eylemler kapanır.

**Bağlam** · K-04-02 · K-04-04 · K-05-04 · K-05-06 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-036](kayitlar/DEV-036-gorev-ayrintisi-gecmis.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-34.1 | [task_completion.dart](../../lib/features/tasks/domain/task_completion.dart) |
| P-EV-34.2 | [firestore.rules 792](../../firebase/firestore.rules#L792) |
| P-EV-34.3 | [task_history_repository.dart](../../lib/features/tasks/domain/task_history_repository.dart), [task_detail_view_model.dart](../../lib/features/tasks/application/task_detail_view_model.dart) |
| P-EV-34.4 | [task_detail_page.dart](../../lib/features/tasks/presentation/task_detail_page.dart) |
| P-EV-34.5 | [task_history_detail_test.dart](../../test/task_history_detail_test.dart), [task_history_repository_test.dart](../../test/task_history_repository_test.dart) |
| P-EV-34.6 | [check_task_history_rules.py](../../tool/check_task_history_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-036](../dogrulama/DEV-036.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Görev silindiğinde gerçekleşme geçmişini silme. Geri almada yapan kişinin kimliğini değiştirme.
