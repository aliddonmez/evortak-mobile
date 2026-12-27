# EV-28 — Cihazda görev hatırlatmaları

22 Aralık 2026 · v1.0 · Koddan önce · UR-10/K-10-01 kısmi, EV-14 yerel referans, DR-06. Öğretmen küçük prompt/ölçülebilir AC, MVVM+Repository ve gerçek kanıt şartı korunur. Swift tarih/alıcı/60 sınırı referanstır; ilk Flutter dilimi görev başına alan yerine hesap+cihaz tercihi kullanır. Eski görev şeması değişmez.

### P-EV-28.1 — Saf plan
Açık, gelecekte tarihli kişisel ve mevcut UID assignedTo/claimedBy ortak görevleri seç. Atanmamış/başkasına ait/bitmiş/geçmiş/tarihsiz işleri dışla; tarih+anahtarla sırala, en yakın 60, alan çakışmasına dayanıklı anahtar. Tekrarda mevcut sonraki kayıt planlanır; bitmeyen görevin hayali tekrarları üretilmez. AC-EV-28.1/2.

### P-EV-28.2 — Yerel izin ve kaynak eşitleme
Repository arayüzü/native iOS UserNotifications köprüsü, ChangeNotifier koordinatör ve mevcut zil ayarı. Varsayılan kapalı hesap/guest ayrı cihaz tercihi; yalnız açık kullanıcı açma eylemi OS izni ister. Red/OS ayar değişimi/hata görev kaydını engellemez, planlandı diye gösterilmez. Görev değişimi/complete/delete/claim ve kaynak yüklenmesi planı yeniler. Hesap/ev geçişi native generation ile eski async sonucu geçersiz kılar, kendi bekleyen+teslim edilmiş bildirimlerini temizler. Başka kanalları silmez. Resume izin/planı tazeler. AC-EV-28.2/3/4/5.

### P-EV-28.3 — Hedefli kanıt ve belgeler
Domain/koordinatör fake repository/widget testleri: alıcı, tarih/sınır, ret, scope yarışları, kapatma, güncelleme ve hata. İlgili workspace testleri+analiz+normal imzalı iOS build/veri koruma. Gerçek OS izin/banner manuel kabulü ayrıdır. Paket/rules/Firestore şeması değişmez, tam regresyon gerekmez. AC-EV-28.6.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-28.1 | Yalnız uygun kişisel/ilgili ortak gelecek açık işler, tarih/anahtar sırası ve 60 sınırı |
| AC-EV-28.2 | Güncelleme/tamamlama/silme/claim/sonraki tekrar planı yeniler; tarihsiz/geçmiş iş bildirim üretmez |
| AC-EV-28.3 | İzin kullanıcı eylemiyle, varsayılan kapalı; hesap tercihi ayrı ve kalıcı, red görev işlemini engellemez |
| AC-EV-28.4 | UID/ev değişiminde eski bekleyen/teslim edilen içerik temizlenir; eski async plan yeni scope'a geçemez |
| AC-EV-28.5 | Zil ayarı durum/sayı/hata/OS ayarları ve dürüst yerel sınırı gösterir; küçük ekranda kullanılabilir |
| AC-EV-28.6 | Hedefli test/native kanıtı ile gerçek cihaz kabulü ayrılır, 15+15 sayısı şişirilmez |

Yerel kapsam: uygulama kapalıyken önceden kurulan alarm OS tarafından gösterilebilir; başka cihaz değişikliği ancak bu cihaz eşitlenince işlenir. Push/FCM/APNs, K-10-02/03 fatura/uzak olay ve bulut tercihleri tamamlanmış değildir. İlk dilimde görev başına aç/kapat yoktur; hesap tercihi tüm uygun görevlere uygulanır. Bildirime basınca uygulama açılır; otomatik kayıt detayına yönlendirme bu dilimde yoktur.

Apple referansı: [yerel plan ve iptal](https://developer.apple.com/documentation/usernotifications/scheduling-a-notification-locally-from-your-app), [bağlam içinde izin](https://developer.apple.com/documentation/usernotifications/asking-permission-to-use-notifications). [Gerçek sonuç](../dogrulama/DEV-030.md).

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Cihazda görev hatırlatmaları.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-28.1, P-EV-28.2, P-EV-28.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-28.1, AC-EV-28.2, AC-EV-28.3, AC-EV-28.4, AC-EV-28.5, AC-EV-28.6. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-030](../dogrulama/DEV-030.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-19 ve EV-23 görevlerinden yalnız uygun gelecek alarmlarını planla. EV-31 ile faturalar dahil en yakın 60 isteği koru.

**Bağlam** · K-10-03 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-030](kayitlar/DEV-030-gorev-hatirlatmalari.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-28.1 | [task_reminder_plan.dart](../../lib/features/reminders/domain/task_reminder_plan.dart) |
| P-EV-28.2 | [native_reminder_repository.dart](../../lib/features/reminders/data/native_reminder_repository.dart), [task_reminder_view_model.dart](../../lib/features/reminders/application/task_reminder_view_model.dart) |
| P-EV-28.3 | [task_reminders_test.dart](../../test/task_reminders_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-030](../dogrulama/DEV-030.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Tarihsiz veya bitmiş görev için bildirim üretme. İzin reddi görev kaydını engellemesin.
