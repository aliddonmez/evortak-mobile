# Masraflar — tek manuel kabul paketi

DEV-033 · Otomatik kontrollerin yerine geçmez. **Kullanıcı denedi; güncel sonuçlar aşağıda.** Ali yönetici, Saner/Mert üye; üçü aynı test evinde ve doğrulanmış hesapla. Gerçek borçları değiştirmeden yeni “Deneme” kayıtları kullan. Fiş yükleme bekletildi; kart/plan açma adımı yok. Önceki modüllerin testleri bu listenin tekrarı değildir.

1. **Eşit gider:** Ali → Masraflar → Masraf ekle. “Deneme market”, 100 TL, ödeyen Ali, Ali/Saner/Mert seçili, ödendi. Payları hesapla: 33,34/33,33/33,33. Kaydet; yeniden açınca kayıt ve aynı paylar kalmalı. Saner/Mert'te görünmeli; kendi seçilmeyen kişiye borç çıkmamalı.
2. **Özel pay ve düzeltme:** Ali yeni 90 TL giderde özel Ali 50/Saner 20/Mert 20 girsin. Toplamı 89 yapınca kaydedilmemeli. Doğru toplamla kaydet, Ali açıklamayı düzeltsin. Saner detayda düzenle/iptal yetkisi görmemeli. Ali bu ikinci deneme giderini onayla iptal etsin: borçlar kalkmalı, kayıt/geçmiş kalmalı.
3. **Bekleyen ödeme / ret / geri çekme:** İlk 100 TL giderde Saner 10 TL ödeme bildirsin. Borç hâlâ 33,33; yeniden bildirilebilir 23,33 olmalı. 30 TL ek bildirim reddedilmeli. Ali ilk bildirimi reddetsin. Saner yeniden 10 bildirsin ve kendisi geri çeksin. İki işlem geçmişte kalmalı, borç düşmemeli.
4. **Onay ve düzenleme kilidi:** Saner 10 TL yeniden bildirsin, Ali onaylasın. Saner kalan 23,33 olmalı. İkinci onay aynı parayı tekrar düşürmemeli. Bekleyen/onaylı ödeme varken Ali gideri düzenleyip/iptal edip borcu yok edememeli.
5. **Karşılıklı geri alma:** Saner onaylı 10 TL için geri alma istesin; kendi isteğini kendi kabul edememeli. Ali önce reddetsin: kalan 23,33 korunmalı. Saner yeniden istesin, Ali kabul etsin: kalan 33,33 dönmeli. Geçmiş silinmemeli. Artık başka ödeme yoksa Ali gideri düzenleyebilmeli.
6. **Borçla ayrılma/çıkarma:** İlk gider açıkken Saner evden ayrılamamalı; Ali de Saner'i çıkaramamalı ve evi kapatamamalı. Kısa hata açıklanmalı, mevcut ev/kayıtlar durmalı. Bunlar gerçek evde deneniyorsa son başarılı silme/ayrılma adımını yapma.
7. **Tam ödeme / serbest kalma:** Saner 33,33 ve Mert 33,33 bildirsin; Ali ikisini onaylasın. Ali'nin kendi 33,34 payı başkasına borç değildir; hepsinin bu giderden borcu kapanmalı. Başka açık finans yoksa deneme evinde Saner ayrılabilmeli; geri davet edilince eski giderde payı/geçmişi değişmemeli. Gerçek hesabı evden ayırmak istemiyorsan bu son geçişi bekliyor bildir.
8. **Fatura / başka ödeyen:** Ali 120 TL “Deneme elektrik” açıp ödeyeni Mert seçsin. Henüz kimseye borç çıkmamalı; Ali Mert adına kuruma ödendi diyememeli. Mert ödendi desin; seçili üç kişiye 40'ar TL pay açılmalı. Üyeler arası ödeme ile kuruma ödeme ayrı görünmeli.
9. **Aylık dönem:** Ali yeni “Deneme aylık” faturada vade 31 Ocak 2027 ve aylık seçsin. Sonraki dönemi hazırla → 28 Şubat; tutar boş ve borç yok. Aynı dönemi tekrar hazırlayınca ikinci kayıt oluşmamalı. Şubat tutarını kaydet ve sonraki dönemi hazırla → 31 Mart. Ödenmemiş faturayı/taslağı açık borç gibi saymamalı.
10. **Offline ve iptal:** Saner interneti kapatıp yeni ödeme bildirmeyi denesin. Başarı olmamalı; form/hata korunmalı, bekleme sonsuz sürmemeli. İnternet gelince aynı isteği tekrar denesin; tek kayıt oluşmalı. Formda Vazgeç/geri işlemi yeni gider/ödeme yazmamalı. Finans online gerektirir, görevdeki offline otomatik kuyrukla aynı değildir.
11. **Hesap/ev ayrılığı:** Çıkış → misafir: evin masrafları gizlenmeli. Başka evdeki hesap ilk ev finansını görmemeli. Yeniden doğru hesapla girişte kendi evinin kayıtları gelmeli. Eski kişisel görev/alışveriş verisi değişmemeli.
12. **Yerel fatura alarmı — anlaşılır tekrar:** Bu, faturayı unutmamak için iPhone'un göstereceği bildirimdir; para ödeme veya banka alarmı değildir.
    - **Mert hesabında** Bugün → sağ üstteki **zil** → “Bu hesap için bu cihazda hatırlat” seçeneğini aç. iOS izin isterse izin ver. Ekrandaki “N hatırlatma planlandı” sayısını not al.
    - Masraflar'da “Deneme fatura alarmı” oluştur. Ödeyen Mert, vade **bugünden iki gün sonrası**, **“Mağazaya / kuruma ödendi” kapalı** olsun. Tutar/payları hesaplayıp kaydet.
    - Tekrar Bugün → zil. En yakın 60 alarm sınırına ulaşılmadıysa **iki yeni hatırlatma** planlanmalı: vadeden önceki gün ve vade günü **Türkiye saatiyle 10:00**. Saatin gelmesini beklemek planlanan sayı kontrolü için gerekmez.
    - Ali/Saner hesabına geçince bu faturanın alarmı onlara eklenmemeli; kendi görev alarmları olabilir. Faturanın ödeyeni Mert olduğu için alıcı Mert'tir.
    - Mert'e dön → test faturasını aç → “Kuruma ödendi olarak kaydet”. Bugün → zilde bu faturaya ait iki plan kaldırılmalı; diğer görev alarmları kalmalı.
    - Gerçek bildirim görünümü ayrı kontroldür: vade öncesi gün Türkiye 10:00'da uygulama arka plandayken gözlemle. Bu saati bekleyemiyorsan **“12 planlama geçti, gerçek bildirim bekliyor”** yaz. Önizleme planı gerçek OS teslimi yerine geçmez. İzin/Odak ayarları görünmeyi etkileyebilir.

13. **İki açık cihaz varsa yarış:** Aynı borç için Saner aynı anda iki cihazdan kalan payı aşacak iki bildirim denesin. Sunucu tek kabul/güncel kayıt uyarısı vermeli, toplam rezerv payı aşmamalı. İki cihaz yoksa bekliyor yaz; otomatik emülatör yarışı gerçek cihaz kabulü değildir.

Sonuçları “1 geçti, 2 geçti; 10'da …; 12/13 bekliyor” diye bildir. Bir sorun varsa bulunduğu adımı tekrarlarız; bütün uygulama testini yeniden istemeyiz. Başka gerçek masraflar varsa bakiye/ayrılma sonucuna onların etkisini ayır.

## DEV-035 kullanıcı sonucu ve küçük tekrar
Kullanıcı masraf testlerini yaptığını bildirdi; borç varken ayrılma/çıkarma doğru engelleniyor fakat görünür hata yoktu. Bu 6. adımın geri bildirim kusurudur; 1–11 için ayrıca başka bulgu bildirilmedi. **12 açıklama sonrası tekrar bekliyor, 13 gerçek iki cihaz kabulü bekliyor.** Bu tur diğer adımlar yeniden geçti sayılmadı.

Hata düzeltmesi sonrası yalnız şunu tekrarla: açık borçlu Saner evden ayrılmayı onaylasın; ardından Ali Saner'i çıkarmayı onaylasın. İkisinde de hemen “Açık borç, alacak veya bekleyen ödeme düzeltmesi var. Önce Masraflar bölümünde hesaplaşın.” uyarısı ve Tamam düğmesi görünmeli; üyelik aynı kalmalı. Bütün masraf listesini yeniden denemen gerekmiyor.

## Kullanıcı kabul güncellemesi — DEV-035 sonrası
Kullanıcı “tamam testler gecti” bildirdi. Önceki masraf denemeleri ve son istenen küçük tekrar bağlamında **1–11 (6'nın görünür hata tekrarı dahil) ile 12'nin alarm planlama/kaldırma kontrolü kullanıcı bildirimiyle geçti**. Bu, asistanın gerçek hesap testi yaptığı anlamına gelmez. **13 gerçek iki cihaz yarışı bekliyor**; ayrıca saatinde gerçek OS bildirimi gösterimi özel olarak doğrulanmadığından ayrı açık kalır. Tekrar bütün test paketi istenmez. Sıradaki ürün modülü kalan plandaki görev ayrıntısı/gerçekleşme geçmişidir.
