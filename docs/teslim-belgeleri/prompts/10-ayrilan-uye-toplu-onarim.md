# FL-10 — Ayrılan üyeye bağlı görevleri düzeltme

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
İnaktif sorumluyu görünür kılıp kullanıcı onayıyla tekil/toplu görev onarımı sağla.

## Bağlam
Gereksinim:UR-04/05; K-05-05; DR-06. Önkoşul:FL-04/06/07. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

Açık ortak görevde assignedTo veya sıradaki herhangi bir UID aktif kümede değilse uyarı; sıranın inaktif kişiye gelmesini bekleme. Kişisel/tamamlanmış geçmişte uyarı/otomatik onarım yok. Kart “Bu kişi artık evde değil” ve Sorumluyu değiştir/Sırayı düzenle ile mevcut E02'yi açar. Tek üye kaldıysa kullanıcı açıkça sırayı kapatıp ayrılan sorumluyu kaldırabilir. Uyarı tek başına yazmaz.
Toplu düğme yalnız ilgili açık ortak görev varsa; yeni aktif hedef seçimi ve önizleme. Sorumlu ayrılmışsa seçilen aktif kişi; sıra aktif UID'lere filtrelenir, mevcut aktif sorumlu/index korunur. Sorumlu da ayrılmışsa eski sıralamada ondan sonraki ilk aktif kişi seçilir; birden az/tek kişi kalırsa rotation kapanır ve aktif sorumlu korunur, ayrılmış sorumlu seçilmiş aktif hedefe atanır. Eski gerçek completed history, sağlam işler, claim ve kişisel kaynaklar değiştirilmez. En fazla100 etkilenen görev; üstünde sessiz parçalayıp kısmi yazma yok.
Önizleme VM scope token'ı, güncel üyeler, affected kimlik ve eski görev imzalarına bağlı; Uygula öncesi tekrar karşılaştır. Üyelik/görev/target değişirse yeni önizleme istenir. Tek save/state revision atomik tüm düzeltme; başka UID/home modalı uygulayamaz. Başlamış pending işlemde Kapat iptal değildir.

## Sıralı küçük promptlar

### P-FL-10.1 — Saf üyelik ve onarım planı

```text
TaskRules membership status ve DepartedTaskRepair oluştur. Yukarıdaki sıra filtreleme/reindex/tek kişi/aktif sorumluyu koruma kurallarını saf plan olarak döndür; sessiz completion veya üyeyi atlayıp sıra ilerletme yapma.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-10 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-10.2 — Önizleme ViewModel ve atomik uygulama

```text
Saf onarım planını VM scope/üyelik/ilgili görev imzalarına sabitle; Uygula öncesi yeniden doğrula. Bir save/state revizyonuyla en çok100 değişikliği atomik gönder; stale veya101 görevde açık ret. UID/home değişmiş preview yeni modele uygulanamaz.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-10 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-10.3 — Toplu onarım sheet'i

```text
Yalnız ilgili açık ortak görevler varken toplu düğme; aktif hedef seçimi, değişecek görev sayısı/yeni sorumlu-sıra preview, Uygula/Vazgeç oluştur. Tekil uyarı aynı E02'yi açar; uyarı/iptal kendi başına yazmaz. Pending Kapat iptal değildir;320px/2x korunur.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-10 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-10.4 — Sınır ve iptal testleri

```text
İnaktif gelecek sıra üyesi, ayrılan sorumlu, tek aktif kişi,100/101 affected, sonradan eklenen görev/üyelik farkı ve batch reddinde kısmi değişim yokluğunu test et. UI320/2x ve Vazgeç sıfır yazı, geç modal kapanışı güvenli.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-10 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-10.1:** İnaktif kişi uyarısı gelecekteki sırada da görünür; aktif/kişisel/done görev gereksiz uyarı almaz.
- **AC-FL-10.2:** Toplu onarım geçmişi ve sağlam görevleri korur,100 sınırında tek revision;101 açık ret.
- **AC-FL-10.3:** Üyelik/ilgili görev değiştiyse eski preview uygulanamaz; iptal ve uyarı kendi başına yazmaz.
- **AC-FL-10.4:** Tek aktif üyede sıra kapatılabilir; elle onay olmadan otomatik atlama/assignment değiştirme yok.

## Çıktılar
- `lib/features/tasks/domain/departed_task_repair.dart`
- `lib/features/tasks/presentation/task_bulk_repair_editor.dart`
- `lib/features/tasks/application/task_view_model.dart`
- `firebase/firestore.rules`
- `test/bulk_task_repair_test.dart`
- `test/departed_task_member_test.dart`
- `tool/check_bulk_task_repair_rules.py`

## Kapsam dışı
Üyeyi silmek, claim devralmak, geçmiş actor adını yeniden yazmak, arka planda onarım.
