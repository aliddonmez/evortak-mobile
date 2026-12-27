# EvOrtak — Yerel hatırlatma — Swift referans sözleşmesi

Sürüm: 1.0 · 18 Aralık 2026 · Mevcut koddan geriye dönük tamamlanmış modül sözleşmesi. UR-10 kısmi; EV-14 tarihsel Swift referansı. Güncel Flutter ilk yerel dilimi [EV-28](../../prompts/28-gorev-hatirlatmalari.md) ve [DEV-030](../../dogrulama/DEV-030.md) içindedir; aşağıdaki Swift kaynak incelemesi geçmiş kanıtıdır.

## Kaynak ve davranış

Swift: Domain/TaskReminderPlan.swift, Services/LocalTaskReminders.swift, NotificationPresenter.swift, AppDelegate.swift ve Checks/TaskReminderCheck.swift. Yerel hatırlatma cihazın bildirim iznine ve planlanabilir görev tarihine bağlıdır. Görev verisindeki reminderEnabled alanı Flutter HomeTask'ta henüz bulunmaz.

Kişisel görev veya kullanıcının sorumlu/üstlenen olduğu ortak görev için plan oluşturulur; atanmamış ortak görev bütün üyelere hatırlatma üretmez. Kaynak güncellenince plan yenilenir. Tamamlanan/silinen veya artık uygun olmayan iş için bekleyen hatırlatma korunmamalıdır. İzin reddi görevin kaydedilmesini/tamamlanmasını engellemez; kullanıcıya bildirim durumu doğru gösterilir.

## Sınırlar ve kabul

Yerel notification planı uzaktan push değildir. Uygulama kapalıyken başka cihazın üstlenme değişikliğine tepki, APNs/FCM, fatura hatırlatma ve kullanıcıya özel bulut tercih koleksiyonu mevcut Swift'te tamamlanmış sayılmaz. Flutter zilinin pasif açıklaması gerçek bildirim izni/planı kanıtı değildir.

AC-EV-14.1: kişisel veya ilgili sorumlu/üstlenen için uygun plan; AC-EV-14.2: izin reddinde görev akışı sürer, başarı yanıltması yok; AC-EV-14.3: tamamlanmış/silinmiş/uygunsuz görev hatırlatması aktif kalmaz. Swift kontrol dosyası kaynak kanıtıdır; bu turda cihaz bildirimi veya Flutter testi çalıştırılmadı. Flutter aktarımında platform izni, saat dilimi, yeniden başlatma ve yerel/uzak güncelleme senaryoları ayrıca doğrulanacak.


[Veri modeli](../04-veri-modeli.md) · [Yetki](../06-yetkilendirme.md) · [Kabul matrisi](../KABUL-MATRISI.md) · [Belge kapsamı](../GERIYE-DONUK-TAMAMLAMA.md)

## Kesin plan seçimi

TaskReminderPlan.upcoming filtresi: !done, reminderEnabled==true, dueDate>now. Tarihe artan, eşit tarihte UUID metnine göre sıralar; varsayılan üst sınır 60'tır. Alıcı/üyelik filtresi bu saf tarih seçiminin ayrı çağıran katmanında uygulanır. Bu ayrım, takvim seçimi ile “kimin cihazı” kuralının aynı işlevdeymiş gibi anlatılmasını önler.

## Flutter ilk dilimi — DEV-030

Native iOS UserNotifications, saf Dart alıcı/tarih planı, repository portu ve ChangeNotifier ile bağlandı. Zil ayarı hesap+cihaz için varsayılan kapalıdır; ilk açmada izin istenir. İlk dilimde görev başına reminderEnabled eklenmedi: bütün uygun kişisel ve UID assignedTo/claimedBy ortak açık gelecek işler seçilir, en yakın 60 zamanlanır. Tarih/başlık/tamamlama/silme/claim ve scope değişince yenilenir. UID/ev değişimi eski bekleyen/teslim edilen kendi bildirimlerini temizler; UserDefaults hesabın tercihini saklar. K-10-01 cihaz kapsamında uygulanır; cihazlar arası tercih, K-10-02/03 ve uzaktan push açık kalır. İzin/köprü hatası görev yazısını engellemez. Aynı plan tekrar kurulmaz; resume izin kontrolünü yeniler, OS izin penceresi sürerken açma işlemini bozmaz.

Alan/yetki: görev/Firestore JSON şeması, roller ve rules aynı. UserDefaults anahtarında hesap kapsamı vardır; e-posta/parola/token saklanmaz. Bildirim içeriği görev başlığıdır; kilit ekranı önizlemesini kullanıcı iOS Ayarlar'dan yönetir. Bildirime dokununca uygulama açılır; görev detayına otomatik yönlendirme yok. Android bu köprüde desteklenmez; hizmet hatası açık gösterilir. Native manuel kabul [DEV-030](../../dogrulama/DEV-030.md).

DEV-035 açıklaması: ayara giriş Bugün → sağ üst zil; fatura yalnız ödeyene vade öncesi gün/vade günü Türkiye 10:00. Planlanan sayı ve gerçek OS gösterimi ayrı kabul; [açıklamalı 12. test](../../dogrulama/MASRAFLAR-MANUEL-TESTLER.md). Alarm kodu bu adımda değişmedi.
