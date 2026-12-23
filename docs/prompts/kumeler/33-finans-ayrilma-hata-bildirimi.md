# EV-33 — Finans nedeniyle reddedilen ev işlemini açık göster

22 Aralık 2026 · v1.0 · Koddan önce. Kullanıcı Masraflar manuel testinde borç varken ayrılma/çıkarma engelinin çalıştığını, ancak görünür hata çıkmadığını bildirdi. Test 12 açıklama istiyor; gerçek iki cihazlı 13 bekliyor. UR-11/K-11-01/03, DR-06/07/08; [finans sözleşmesi](../../modules/masraflar.md), [kalan plan](../../KALAN-PLAN.md). Öğretmen PDD/MVVM/kanıt kuralları ve HTML'nin açık geri bildirim yaklaşımı korunur.

### P-EV-33.1 — İşlem hata sonucunu canlı okumadan ayır
HouseholdViewModel başarısız işlemin gerçek kullanıcı mesajını korusun; aynı evin arka plan snapshot'ı ekran error alanını temizlese de işlem açıklaması kaybolmasın. Yeni işlem başladığında eski sonuç taşınmasın. Mevcut bool başarı sözleşmesi/üyelik/borç ve Repository yetkileri değişmesin. AC-EV-33.1.

### P-EV-33.2 — Reddedilen ayrılma/çıkarma/kapatmaya görünür uyarı
Evim'de açık onaydan sonra başarısız ayrılma, üye çıkarma ve ev silmede Cupertino uyarısı gerçek hata mesajını göstersin. Sayfanın altındaki satıra kaydırmak gerekmesin; Tamam ile kapanabilsin. Vazgeç/başarı uyarı açmasın; geç hata kapalı sayfaya veya değişmiş hesap/ev kaynağına gösterilmesin. UI borç/yetki kuralını tekrar uygulamasın. AC-EV-33.2/3.

### P-EV-33.3 — Dar kanıt ve manuel sonucu kaydet
VM sonucu/arka plan güncellemesi, üç hata uyarısı, iptal/başarı, kapatılmış scope ve dar büyük metin için hedefli kontroller; mevcut ev yönetimi regresyonu ve analiz. Backend/para şeması değişmediği için tüm uygulama/finans rules paketi tekrar koşulmaz. Normal imzalı iOS güncelleme/veri koruma; test 12'nin zil→ayar, ödeyen, gelecek vade 10:00 ve planlanan alarm sayısını açıkla. 12 ve 13'ü geçti sayma. AC-EV-33.4.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-33.1 | Başarısız işlem bool=false, gerçek açıklama korunur; sonraki canlı okuma hata açıklamasını değiştirmez, yeni işlem eski açıklamayı temizler |
| AC-EV-33.2 | Ayrılma/çıkarma/silme retlerinde görünür kapatılabilir uyarı; mevcut üyelik/kayıtlar aynı |
| AC-EV-33.3 | Vazgeç/başarı uyarı açmaz, geç hata kapalı/eski scope'a taşınmaz; 320/2x kullanılabilir |
| AC-EV-33.4 | Hedefli gerçek test/analiz/native/belge kanıtı; alarm ve iki cihaz manuel kabulü açık |

Çıktılar: HouseholdViewModel, HouseholdPage, hedefli feedback testi ve DEV-035 kayıtları. Rules, finans domain/repository/veri şeması, alarm zamanlama, paketler ve çalışma sırası değişmez. [Gerçek görev](../DEV-035-finans-ayrilma-hata-bildirimi.md) · [Sonuç](../../dogrulama/DEV-035.md).
