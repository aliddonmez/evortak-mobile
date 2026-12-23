# Ortak alışveriş — manuel kabul

21 Aralık 2026 · EV-17 / DEV-019. Güncel kullanıcı sonucu: 1–7 ve 9 geçti; 8 bekliyor. Ayrıntılı kayıt aşağıdadır. A ve B doğrulanmış ve aynı deneme evinde olsun. Tek cihazda hesap değiştirerek 1–7 denenebilir; eşzamanlı gerçek yarış iki açık cihaz gerektirir. Gerçek kayıtlarını silme; bu testte oluşturduğun ürünleri kullan.

1. A → Alışveriş → Bana özel: önceki kişisel ürünlerin korunmalı. Evimiz'e geçince bu ürünler kendiliğinden görünmemeli.
2. A → Evimiz → +: “Ortak deneme”, miktar “2 adet” ekle. Alan Evimiz olmalı; kayıttan sonra ortak listede görünmeli.
3. B ile aynı evde Evimiz'i aç: ürün ve miktar aynı olmalı. B'nin Bana özel listesi ayrı kalmalı.
4. B ürün adını/miktarını değiştir. A'da güncel değer gelmeli. Alındı yap; Daha önce alınanlar'a geçmeli. Yine lazım yapınca aynı miktarla tek kayıt olarak dönmeli.
5. Ürün menüsü → Sil → Vazgeç: ürün kalsın. Yalnız deneme ürününde bu kez silmeyi onayla: diğer hesapta da kalkmalı.
6. İnternet açıkken listeyi bir kez yükle. Ağı kapatıp yeni deneme ürünü ekle: “sunucu onayı henüz gelmedi” görünmeli; kaydedildi/onaylandı denmemeli. Bekleyen formu Kapat ile kapatmak kuyruğu iptal etmez. İkinci yazı onay beklerken kapalı olmalı.
7. Ağı aç: bekleme kalkmalı; ürün diğer hesapta görünmeli. Uygulamayı kapat/aç; aynı ürün tek kayıt olarak kalmalı. Ayrıca offline bekleyen kayıt sırasında kapat/aç senaryosunda kuyruk/metadata korunmalı; bu gerçek SDK kabulüdür.
8. İki açık cihaz varsa aynı liste sürümünden aynı anda değişiklik gönder: kaybeden anlaşılır ret görmeli; kazanan veri korunmalı. İki cihaz yoksa bekliyor yaz; sırayla deneme yarış değildir.
9. Deneme üyesi evden ayrılırsa/çıkarılırsa eski ortak liste ve açık form kapanmalı; kişisel kayıtları kalmalı. Eski eve yazamamalı. Yönetici evi silme bu test için zorunlu değil.

Sonuç: `1 geçti, 2 hata: …, 8 bekliyor (ikinci cihaz yok)` biçiminde bildir. Parola, e-posta/davet linki ve kişisel kayıt içeriği paylaşma. Ücretli plan açılmaz. Ortak görevler ve alışverişi üstlenen kişi bu dilimde yoktur.

## Kullanıcı kabul sonucu — 21 Aralık 2026

Kullanıcı, açıklamalı dokuz adımlı liste için “8 bekliyor diğerleri geçti” bildirdi. Sonuç kullanıcı beyanıdır; asistanın cihazlarda bizzat yürüttüğü test olarak sunulmaz.

| Test | Durum | Bildirilen kabul kapsamı |
|---|---|---|
| 1 | Geçti | Kişisel ürünün Evimiz'e taşınmaması ve kişisel alanda korunması |
| 2 | Geçti | Evimiz alanında ad/miktarla ortak ürün ekleme |
| 3 | Geçti | Diğer hesapta aynı ortak ürün; kişisel listelerin ayrılığı |
| 4 | Geçti | Düzenleme, alındı, yine lazım; miktar/kimlik ve tek kayıt korunumu |
| 5 | Geçti | Silme iptali ve onaylı silmenin diğer hesapta görünmesi |
| 6 | Geçti | Offline bekleyen gönderi metni, ikinci yazı kilidi ve Kapat davranışı |
| 7 | Geçti | Yeniden bağlantı, diğer hesapta görünme ve offline beklerken kapat-aç sonrası tek kayıt |
| 8 | Bekliyor | İki açık cihazla aynı sürümden eşzamanlı gerçek değişiklik; kullanıcı kabulü henüz yok |
| 9 | Geçti | Sıradan üyenin gönüllü ayrılmasından sonra ortak erişimin kapanması; kişisel kayıtların ve diğer hesabın ev erişiminin korunması |

9. sonuç, kullanıcıya son açıklanan gönüllü ayrılma akışına aittir; owner'ın üye çıkarması veya üyelik kaybı anında zaten açık duran editör ayrıca denendi sayılmaz. 8 için demo emülatöründeki aynı-revision yarış kanıtı DEV-019'da vardır; gerçek iki cihaz kabulünün yerine geçmez. Yeni kod/deploy veya yeni otomatik test koşumu yapılmadı; önceki 93 Flutter / 156 demo kontrolü tarihsel kanıt olarak korunur.

Sonraki geliştirme dilimi: mevcut şart/PDD kurallarıyla ortak görev aktarımı. Bu alışveriş kabulü, 15 veri yapısı/15 ekran ve bütün ürün gereksinimlerinin tamamlanması anlamına gelmez.
