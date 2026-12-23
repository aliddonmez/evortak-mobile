# Ortak günlük/haftalık tekrar — manuel testler

22 Aralık 2026 · EV-21 / DEV-023. **Kullanıcı sonucu: 1–7 geçti, iki açık cihaz gerektiren 8 bekliyor.** Otomatik yeniden bağlantı iyileştirmesi DEV-024 kapsamında ayrıca denenecek. Yalnız “Tekrar denemesi” adlı yeni test kayıtlarını kullan; eski gerçek görevlerini silme. A ve B aynı evin doğrulanmış üyeleri olsun. Tek cihazda hesap değiştirilebilir; 8 için iki açık cihaz gerekir.

1. **Ortak form / iptal:** A → Bugün → Evimiz → Yeni görev. “Tekrar denemesi günlük” yaz, Tarih ve saat belirle'yi aç. Tekrar → Her gün seç. Tekrar menüsünü yeniden açıp Vazgeç de: Her gün korunmalı. Sorumlu=A seçip ekle; kartta Her gün yazmalı.
2. **Günlük tamamla:** Görevin boş dairesine bas. Tamamlananlar'da yaptığın eski görev, Bekleyen'de aynı başlıklı yalnız bir sonraki görev olmalı. Saat korunmalı; geç bir tarihte tamamlandıysa geçmiş günler için çok sayıda görev oluşmamalı. B'ye geçince aynı iki kayıt görünmeli.
3. **Geri al:** Tamamlanan eski görevin dairesine bas. Eski görev açılmalı ve otomatik oluşan sonraki görev kalkmalı; tek açık kayıt kalmalı. Sorumlu değişmemeli.
4. **Açık tekrarı düzenle / geri al:** Görevi tekrar tamamla. Yeni açık görevi Düzenle; başlığı “Düzenlenen tekrar” yap, tarihini ileri al ve Tekrar=Her hafta seç. Kaydet. Eski tamamlananı geri al: tek açık görev kalmalı; değiştirdiğin başlık/tarih/Her hafta korunmalı.
5. **Sonraki de tamamlandıysa:** Açık görevi tamamla; yeni oluşan sonraki görevi de tamamla. İlk tamamlananı geri almaya çalış: uyarı gelmeli, kayıtlar değişmemeli. Önce en son tamamlananı geri alırsan önceki geri alma yeniden mümkün olmalı.
6. **Yalnız test kayıtlarında silme:** Tekrar zincirinin bir tamamlanan kaydını Sil ile onayla: sonraki görev kendiliğinden silinmemeli. Açık sonraki kaydı silersen önceki tamamlanan kart kalmalı ve artık ona bağlı yeni tekrar bulunmamalı. Silme onayında Vazgeç kayıtları korumalı.
7. **Offline + iki hesap:** Yeni bir Her hafta test görevi yükle. A'da interneti kapatıp tamamla: onay bekleniyor ve tek yeni açık görev görünmeli. A'da kalıp interneti aç; gerekirse Bağlantıyı yeniden dene. Uyarı kalkınca B'ye geç: tek tamamlanan+tek açık sonraki görev görünmeli. Uygulamayı kapat/aç: aynı durum korunmalı.
8. **Koşullu eşzamanlı tamamlama:** İki açık cihazda aynı açık tekrar görevini aynı anda tamamla. İlk kabul edilen korunmalı; kaybedende ret/güncel liste olmalı. İki cihazda da yalnız tek sonraki görev görünmeli. İkinci cihaz yoksa “8 bekliyor” yaz.

Sonuç biçimi: “1 geçti, 2 geçti, 3'te …, 8 bekliyor.” Dönüşümlü kişi sırası ve hatırlatmalar bu dilimde eklenmedi. Kişisel tekrar korunur; önceki offline atama 9 kabulü ve eski yarış bekleyenleri ayrı kayıttır.


22 Aralık 2026 — Kullanıcı “8 bekliyor, diğerleri geçti” bildirdi. 1–7 kabul edildi, 8 gerçek iki cihaz yarışı bekler. Ek talep: internet geri geldiğinde elle yeniden bağlan düğmesine gerek kalmaması. Bu yeni iyileştirme önceki manuel sonuçlarla geçti sayılmaz.
