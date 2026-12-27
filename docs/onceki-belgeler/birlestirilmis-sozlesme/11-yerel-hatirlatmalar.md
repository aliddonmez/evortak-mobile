# FL-11 — Görev ve fatura yerel alarmları

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Cihazda doğru kişiye zamanlı alarm kur ve uzak hesap tercihiyle OS iznini ayır.

## Bağlam
Gereksinim:UR-10; K-10-01/03; DR-06. Önkoşul:FL-02/03/06/07; fatura planı FL-13/16 ile bağlanır. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

E07 ayrı hatırlatma ayar sayfası; Bugün zilinden bildirim merkezi varsa merkezin altındaki “Bu cihazdaki görev / fatura alarmları”, inbox yoksa doğrudan alarm ayarı. Varsayılan bu hesap+bu cihaz için kapalı; guest ayrı. “Bu hesap için bu cihazda hatırlat”, gerçek hazır/izin/hata/planlanan sayı ve iOS ayarlarına git. Sadece kullanıcının açma eylemi OS izni ister. Yerel UserNotifications köprüsü; yeni ücretli SDK yok.
Plan: açık/geçerli/gelecek tarihli kişisel görevler ve UID assignedTo veya claimedBy olan ortak işler. Tarihsiz/geçmiş/done/ilgisiz işler yok. Tekrarın yalnız mevcut next occurrence kaydı; hayali gelecek tekrarlar kurulmaz. Faturada actor=payer, paid/cancelled/draft false ve due gelecekte; Türkiye UTC+03 sabit10.00 vade ve bir gün önce; geçmiş alarmlar yığılmaz. Her iki tür birleşik tarih+benzersiz alan:id anahtarı sırası, en yakın60 istek.
Tamamlama/silme/ertele/claim/kuruma ödeme/iptal/scope veya yeni kayıt planı yeniler; izin reddi task/gider kaydını engellemez. UID/home generation değişince uygulamanın kendi bekleyen+teslim edilmiş alarm içeriği temizlenir; başka kanallar silinmez. Resume izin/plan yenilenir. Hesap görünürlük tercihi remote değişince cihaz anahtarı veya OS izni kendiliğinden açılmaz. Önceden kurulan alarm app arka plandayken gelebilir; kapalıyken başka cihazın değişikliğini anında alma/push garantisi yok.

## Sıralı küçük promptlar

### P-FL-11.1 — Saf planlayıcı

```text
TaskReminder ve iki saf plan fonksiyonu üret; uygun alıcı/tarih ve birleşik60 sınırını tek koordinasyonda uygula. Fatura Türkiye takvim tarihinden UTC07.00 anını kullanır; görev yerel cihaz takvim anını korur.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-11 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-11.2 — Native yerel bildirim repository

```text
UserNotifications MethodChannel adaptöründe status/izin/schedule/cancel/settings portunu uygula. Yalnız açık kullanıcı açma eylemi OS izni ister. Namespace anahtar ve generation ile eski plan yeni scope'u değiştiremez; yalnız uygulamanın kendi pending/delivered içerikleri temizlenir.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-11 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-11.3 — Hatırlatma koordinatörü ve E07

```text
Hesap+cihaz varsayılan kapalı tercihini saklayan VM task/finance kaynaklarıyla planı yenilesin; resume OS durumunu okusun. E07 anahtar/izin/hata/gerçek planlanan sayı/OS ayar linkini ve merkezdeki yerel alarm girişini bağla. İzin reddi görev kaydını engellemesin, bulut kategorisi OS açmasın.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-11 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-11.4 — Plan testleri ve gerçek OS kabulü

```text
Sahte native portla alıcı/tarih/60/iptal/scope yarışlarını test et. Ayrı gerçek telefonda3dk sonraki kişisel görev arka planda gelsin, önceden tamamlanan ikinci görev gelmesin. Ödeyen fatura için gerçek Türkiye10.00 teslimini ayrıca bekle; yalnız planlanan sayıyı gerçek OS teslimi sayma.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-11 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-11.1:** Başkasının sorumluluğunda/claim'inde olmayan ortak görev veya başkasının faturası alarm kurmaz.
- **AC-FL-11.2:** Tamamlanan görev/ödenen fatura alarmı kaldırılır; şablon veya boş taslak alarm değildir.
- **AC-FL-11.3:** Varsayılan kapalı, açık eylemle OS izni; red iş kaydını engellemez; başka cihaz tercihi yerel izni açmaz.
- **AC-FL-11.4:** Aynı anahtar çift bildirim üretmez;60 en yakın, UID/home kaybı eski içerik ve geç planı temizler.

## Çıktılar
- `lib/features/reminders/`
- `lib/app/task_reminder_workspace.dart`
- `lib/features/expenses/domain/bill_reminder_plan.dart`
- `ios/Runner/`
- `test/task_reminders_test.dart`
- Gerçek iOS cihaz gözlem kaydı ve platform entegrasyonu.

## Kapsam dışı
FCM/APNs uzaktan push, background sürekli Dart, görev başına ayrı reminderEnabled alanı, ödemeyi bildirimle otomatik onay.
