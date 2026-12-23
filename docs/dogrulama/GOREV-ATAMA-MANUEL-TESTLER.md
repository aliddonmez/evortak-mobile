# Görev atama / üstlenme — açıklamalı manuel kabul

21 Aralık 2026 · EV-19 / DEV-021. **Güncel: DEV-022 düzeltmesinden sonra 9. tekrar testi kullanıcı bildirimiyle geçti. İlk hata kaydı aşağıda korunur; diğer bildirilmemiş testler geçti sayılmaz.** A ve B doğrulanmış, aynı eve üye olsun. Ayrıldıysan önce yeni davetle katıl. Hesabım → Evim'de ikisi de görünen adını kaydetsin. İki cihaz kullanacaksan ikisinde de güncel sürüm olmalı. Tek cihazda çıkış/giriş yeterlidir; yalnız 10–11 için iki açık cihaz gerekir. Eski kişisel kayıtlarını silme.

1. **Kişisel alan:** A → Bugün → Bana özel → Yeni görev. Sorumlu seçicisi veya üstlenme düğmesi olmamalı. Mevcut kişisel görevlerin ve tekrar seçeneği korunmalı. Yeni test görevi eklemek zorunda değilsin; formu Vazgeç ile kapatabilirsin.
2. **Sorumlu seçimi ve iptal:** A → Bugün → Evimiz → Yeni görev. “Atama denemesi” yaz. Sorumlu'ya bas; yalnız güncel ev üyeleri ve Sorumlu yok görünmeli. Önce Vazgeç de: önceki seçim değişmemeli. Tekrar açıp A'nın adını seç ve görevi ekle. Kartta Sorumlu=A görünmeli; görev henüz tamamlanmış/üstlenilmiş olmamalı.
3. **Diğer üye üstleniyor:** B hesabına geç → Evimiz → aynı görev. Sorumlu=A kalmalı. Ben üstleniyorum'a bas. Görev Bekleyen'de kalmalı; Sorumlu=A, Üstlenen=B görünmeli. Düğme Üstlenmeyi bırak olmalı. A'ya geçince aynı bilgileri görmelisin.
4. **Başkasının üstlenmesini bırakamama:** A hesabındayken B'nin üstlendiği kartta Ben üstleniyorum veya Üstlenmeyi bırak düğmesi olmamalı. Bu, görevin tamamlanmasını engellemez; tamamlamayı 6. adımda ayrıca deneyeceğiz.
5. **Kendi üstlenmesini bırakma:** B'ye geçip Üstlenmeyi bırak de. Üstlenen bilgisi kalkmalı, Sorumlu=A kalmalı ve görev Bekleyen'de olmalı. Ben üstleniyorum tekrar görünmeli. Sonraki adım için B tekrar üstlensin.
6. **Yapan ve sorumlu ayrımı:** B görevin boş dairesine basarak tamamlasın. Kart Tamamlanan'a geçmeli; Sorumlu=A, Yapan=B olmalı, üstlenme bilgisi/düğmeleri kalkmalı. A hesabı da aynı sonucu görmeli. İşi üstlenmiş kişi dışında başka güncel üye de işi gerçekten yaptıysa tamamlayabilir; bu durumda yapan o hesap olmalıdır.
7. **Geri alma:** A tamamlanan görevin dairesine bassın. Görev Bekleyen'e dönmeli; Sorumlu=A korunmalı, yapan/üstlenen temizlenmeli. Sonra düzenleme menüsü tekrar kullanılabilmeli.
8. **Sorumluyu değiştirme / kaldırma:** Görevi Düzenle → Sorumlu'dan B'yi seç → Kaydet. Kart ve diğer hesap B'yi sorumlu görmeli. Tekrar Düzenle → Sorumlu yok → Kaydet: atama kalkmalı. Bu işlem görevi silmemeli veya tamamlamamalı.
9. **Offline üstlenme:** Sorumlusu A olan açık deneme görevini internet açıkken yükle. B'de interneti kapatıp Ben üstleniyorum de. Sunucu onayı bekleniyor görünmeli; tekrar yazma kapalı olmalı, onaylanmış gibi gösterilmemeli. İnterneti açınca durum sonuçlanıp A'da görünmeli. Üstlenmeyi bırak için de aynı bekleme/sonuç davranışı olmalı. Kapat-aç sonrası tek durum kalmalı; eski bir çatışma varsa ret mesajını ve güncel listeyi kontrol et.
10. **Koşullu eski form:** İki açık cihaz varsa A bir görevin düzenleme formunu açık tutsun. B aynı görevi üstlensin veya sorumlusunu değiştirsin. A eski formda Kaydet derse güncel değişikliği sessizce ezmemeli; değişti/yeniden aç açıklaması veya revision ret göstermeli. Tek cihaz varsa bekliyor yaz.
11. **Koşullu aynı anda üstlenme:** İki cihazda aynı üstlenilmemiş görevi açın; iki hesap aynı anda Ben üstleniyorum desin. Aynı sürümden giderse yalnız biri kabul edilmeli; diğerinde ret olmalı. Sonunda iki cihaz aynı tek üstleneni göstermeli. İkinci cihaz yoksa bekliyor yaz.

Sonuç biçimi: “1 geçti, 2 hata: …, 10–11 bekliyor”. Parola veya davet bağlantısı paylaşma. Bu adım ortak tekrar/dönüşüm veya bildirim eklemez. Önceki alışveriş 8 ve temel görev 9 gerçek yarış testleri ayrı bekleyen kayıtlardır.

## Kullanıcı bulgusu — 22 Aralık / DEV-022

9: **Hata.** Kullanıcı A'da ağı kapatıp üstlendi; ağı açıp yaklaşık 10–15 s beklemesine ve pull-to-refresh denemesine rağmen üst çizgi sürdü; B'ye geçince A üstlenen görünmedi/yenileme alanı gördü. Diğer adımların durumu bu mesajla kabul edilmez. [DEV-022](DEV-022.md) düzeltmesi ve manuel tekrar ayrı takip edilir; mevcut gönderi silinmez veya körlemesine tekrarlanmaz.

## DEV-022 sonrası yalnız 9'u tekrar dene — sonuç bekliyor
1. İnternet açıkken A ile Evimiz'i aç; üstlenilmemiş bir test görevini seç. Ekranda eski onay bekliyor uyarısı varsa önce internette **Bağlantıyı yeniden dene** ve sonucu kontrol et; aynı işi yeniden üstlenme.
2. İnterneti kapat, **Ben üstleniyorum** de. A'nın üstlenmesi cihazda görünebilir; **sunucu onayı henüz gelmedi** uyarısı olmalı. Sonsuz çizgi olmamalı, ikinci üstlenme kapalı kalmalı.
3. İnterneti aç ve A hesabında kal. Ağ geri gelişi toparlamayı dener. Sonuç gelmezse **Bağlantıyı yeniden dene** de veya aşağı çekip yenile. Retry 15 s'yi aşınca çizgi yerine sonucu doğrulayamadı mesajı çıkmalı; bu iptal veya başarı değildir.
4. Onay bekliyor uyarısı kalkıp işlem düğmeleri açılınca A'da Üstlenen=A görünmeli. Ancak bundan sonra B'ye geç; aynı görevde Üstlenen=A olmalı.
5. Yeniden A'da **Üstlenmeyi bırak** için kapat/aç akışını dene; onaydan sonra iki hesapta da üstlenen kalkmalı. Uygulamayı kapatıp açınca sonuç korunmalı.

Bağlantı denemeleri sürüp onay gelmezse hesap değiştirme; hangi açıklamanın çıktığını ve yaklaşık bekleme süresini bildir. Görev başka üyede değişmişse açık ret/güncel liste beklenir, sessiz ezme değil. Bu liste otomatik geçti sayılmadı.


22 Aralık 2026 — Kullanıcı DEV-022 sonrası “oldu, devam edelim” bildirdi: atama **9 tekrar kabulü geçti**. Bu bildirim diğer bildirilmemiş/iki cihaz koşullu testleri kapatmaz. Sonraki dilim ortak günlük/haftalık tekrar, ardından dönüşümlü sıradır.
