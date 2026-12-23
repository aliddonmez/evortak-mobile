# Ortak görev temeli — açıklamalı manuel kabul

21 Aralık 2026 · EV-18 / DEV-020. **Kullanıcı sonucu: 1–8 geçti; 9 bekliyor.** A ve B doğrulanmış, aynı deneme evinde olsun. Ayrıldıysan önce yeni davetle yeniden katıl. Tek cihazda hesap değiştirerek deneyebilirsin; yalnız 9 için iki açık cihaz gerekir. Kendi eski kayıtlarını değil burada oluşturduğun deneme görevlerini sil.

1. **Kişisel alan korunumu:** A → Bugün → Bana özel. “A kişisel görev” adlı görev ekle. Evimiz'e geçince bu görev görünmemeli; Bana özel'e dönünce korunmalı. Kişisel tekrar seçicisi önceki gibi çalışmalı.
2. **Ortak ekleme ve alan:** A → Bugün → Evimiz → Yeni görev. “Ortak görev denemesi” yaz; Alan=Evimiz olmalı. Önce Vazgeç de: kayıt oluşmamalı. Tekrar açıp Ekle de: tek görev Bekleyen'de görünmeli. Bu dilimde ortak görevler tek seferliktir; kişisel tekrar seçicisinin ortak formda olmaması beklenir.
3. **İkinci hesap ve düzenleme:** B ile giriş yap → Bugün → Evimiz. Aynı görev görünmeli; A'nın kişisel görevi görünmemeli. Ortak görev menüsünden Düzenle ile adını “Ortak görev güncellendi” yap, tarih/saat belirle ve kaydet. A'ya dönünce yeni ad ve tarih gelmeli.
4. **Gerçek yapan:** Önce B → Hesabım → Evim'de görünen adını kaydet; ardından Bugün → Evimiz'de görevin boş dairesine bas. Görev Tamamlanan'a geçmeli; “Yapan: <B'nin adı>” görünmeli. A hesabında da B yapan olarak görünmeli. Tamamlanan görevde düzenleme kapalı olmalı. Adını hiç girmemiş üyede sahte kişi adı/e-posta yazılmamalı; tamamlama yine çalışmalı.
5. **Geri alma:** A'da tamamlanan görevin dairesine bas. Görev Bekleyen'e dönmeli, eski yapan bilgisi kalkmalı; düzenlenmiş başlık ve tarih korunmalı. B'ye geçince aynı durum gelmeli. Ortak listedeki değişim kişisel görevleri etkilememeli.
6. **Silme onayı:** Yalnız ortak deneme görevinin menüsünden Sil → Vazgeç seç; görev kalsın. Sonra Sil'i onayla; diğer hesapta da görev kalksın. Uygulamayı kapatıp açınca silinmiş görev geri gelmemeli.
7. **Offline bekleme ve kapat-aç:** İnternet açıkken Evimiz listesini yükle. İnterneti kapatıp “Offline ortak görev” ekle. Sunucu onayının henüz gelmediği görünmeli; ikinci yazı kapalı olmalı. Kapat yalnız formu kapatır, kuyruğu iptal etmez. Uygulamayı tamamen kapatıp aç; ardından interneti aç. Görev tek kayıt olarak sonuçlanmalı, diğer hesapta görünmeli. İnternetsiz tamamlama ve geri alma da bekleyen durumla gösterilmeli; bağlantı dönünce iki hesap aynı duruma gelmeli.
8. **Üyelik ve eski kaynağa erişim:** En son, deneme B üyesi evden ayrılsın. Bugün → Evimiz'de eski görev listesi erişilemez olmalı; kişisel görevi korunmalı. Eski eve yeni görev yazamamalı. Yeni davetle tekrar katılım mümkündür. Yönetici evi silme bu test için gerekli değildir.
9. **Koşullu gerçek yarış:** İki açık cihaz varsa aynı bekleyen görevi iki hesapta aynı anda tamamlayın. Aynı sürümden giderse yalnız biri kabul edilmeli, diğerinde ret mesajı çıkmalı; tek tamamlanma ve doğru yapan korunmalı. Cihaz yoksa bekliyor yaz. Sırayla tamamlama eşzamanlı yarış kabulü değildir.

Sonuçları “1 geçti, 2 hata: …, 9 bekliyor” şeklinde bildir. Parola, davet bağlantısı veya kişisel veri paylaşma. Atama/üstlenme/ortak tekrar/dönüşüm ve hatırlatma bu dilimde yok; sonraki modüllerdir. Önceki alışveriş 8 yarış testi ayrıca beklemeye devam eder.

## Kullanıcı kabul sonucu — 21 Aralık 2026

Kullanıcı dokuz adımlı liste için “9 bekliyor gerisi geçti” bildirdi. Bu kayıt kullanıcı beyanıdır; asistanın cihazlarda bizzat yürüttüğü test olarak sunulmaz.

| Test | Durum | Kabul kapsamı |
|---|---|---|
| 1 | Geçti | Kişisel görevlerin ortak alana taşınmaması; kişisel tekrarın korunması |
| 2 | Geçti | Ortak görev ekleme, form iptali, doğru alan ve tek seferlik kapsam |
| 3 | Geçti | İki hesapta ortak liste ve ad/tarih düzenlemesinin eşitlenmesi |
| 4 | Geçti | Tamamlanan görev, gerçek yapan ve diğer hesapta aynı geçmiş; tamamlananı düzenleme kapısı |
| 5 | Geçti | Geri alma, yapanın temizlenmesi ve başlık/tarih/kişisel kayıt korunumu |
| 6 | Geçti | Silme iptali/onayı, diğer hesap ve kapat-aç kalıcılığı |
| 7 | Geçti | Offline bekleme/Kapat/kilit, kapat-aç, yeniden bağlantı ve tek kayıt eşitlemesi |
| 8 | Geçti | Gönüllü ayrılma sonrası eski ortak görev erişiminin kapanması; kişisel kaydın korunması |
| 9 | Bekliyor | İki açık cihazla aynı sürümden gerçek eşzamanlı tamamlama |

9. test için demo emülatöründeki yarış kontrolü mevcut olsa da bu gerçek iki cihaz kabulü değildir. Alışverişin 8. gerçek yarış testi ayrıca bekler. Bu bildirim ileri atama/üstlenme/ortak tekrar/dönüşüm, owner çıkarma sırasında açık editör veya finans kabulünü kapsamaz. Kod/deploy ve yeni otomatik test koşumu yapılmadı; DEV-020'nin 103 Flutter/198 demo kanıtı tarihsel olarak korunur. Sonraki dilim sorumlu seçimi ve üstlenmedir.
