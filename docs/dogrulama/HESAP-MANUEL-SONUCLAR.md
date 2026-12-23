# EvOrtak — Hesap manuel test bulguları

## 20 Aralık 2026 — İkinci hesapta doğrulama maili ulaşmadı

Kaynak: kullanıcı bildirimi. Dokuz adımlı hesap listesinin 9. adımı / H-06 ikinci hesap denemesi sırasında doğrulama maili yaklaşık 5 dakika beklenmesine ve yeniden gönder denemesine rağmen ulaşmadı.

**Durum: açık bulgu; ikinci hesabın mail/doğrulama kabulü geçmedi.** Diğer sekiz adımın tamamlandığı bu bildirimden çıkarılmaz. İlk hesapta önceki mail teslimi ikinci hesap için kanıt değildir.

| Kontrol | Bilinen durum |
|---|---|
| Yeniden gönder sonrası ekrandaki mesaj | Kullanıcı yanıtı bekleniyor; SDK başarılı döndü veya hata verdi henüz bilinmiyor |
| Alıcı sağlayıcı | Bekleniyor; tam adres belgeye alınmaz |
| Uygulamada görünen hesabın doğru ikinci adres olması | Kullanıcı kontrolü bekleniyor |
| Spam/Gereksiz ve tüm posta araması | Kullanıcı kontrolü bekleniyor |
| Kod incelemesi | sendVerification güncel FirebaseAuth.currentUser üzerinde sendEmailVerification çağırıyor; ilk hesabın adresi sabitlenmemiş |
| Başarı mesajının anlamı | VM SDK çağrısının dönmesinden sonra gösteriyor; alıcının gelen kutusuna teslim kanıtı değil |
| Kullanıcı/cihaz/servis işlemi | Hesap/veri silme, yeni mail gönderimi veya konsol ayarı asistan tarafından yapılmadı |

Sonraki tanı adımı: yeniden gönder mesajı ve sağlayıcı bilgisiyle istemci/SDK hatasını posta teslim sorunundan ayırmak. Neden belirlenmeden kod değişikliği, hesap yeniden oluşturma veya doğrulandı işaretleme yapılmadı. Firebase'de gönderim sıklığı/abuse korumaları bulunduğu resmi limit sayfasından kontrol edildi; bu olayın kota/koruma kaynaklı olduğu doğrulanmadı. Mail şablonu güncelleme engelinin teslim sorununa neden olduğu da doğrulanmadı.

Kaynaklar: [Firebase gönderim limitleri](https://firebase.google.com/docs/auth/limits), [Firebase e-posta teslim desteği](https://firebase.google.com/support/troubleshooter/auth/email/help). Destek sayfası oturum gerektiriyor; kullanıcıya ait gönderim logları görüntülenmedi.

Bu kayıt manuel bulgu ve salt okunur kod incelemesidir; otomatik test veya canlı teslim doğrulaması çalıştırılmadı.

### Kullanıcı açıklaması — mail Spam klasöründe bulundu

20 Aralık 2026. Kullanıcı uygulamanın “gönderildi” dediğini ve doğrulama mailini Spam klasöründe bulduğunu bildirdi. **İkinci hesaba mail teslimi gerçekleşti; “mail hiç ulaşmadı” bulgusu Spam'da bulunmasıyla açıklığa kavuştu.** Önceki açık bulgu yukarıda ilk bildirim olarak korunur. Kesin spam sınıflandırma nedeni belirlenmedi; sağlayıcı ve ileti başlıkları incelenmedi. Kota/SDK gönderim hatası veya önceki şablon engeli neden olarak gösterilmez.

Doğrulama bağlantısının açıldığı ve uygulamada verified durumunun değiştiği bu mesajdan çıkarılmaz; ikinci hesap doğrulaması ve H-06 liste ayrımı ayrıca kontrol edilecek. Kod veya hesap verisi değiştirilmedi.

## 20 Aralık 2026 — Dokuz hesap testi tamamlandı

Kullanıcı “simdi o 9 testi test ettim bi sorun yok devam edelim” diyerek dokuz adımlık listenin tamamını sorunsuz denediğini bildirdi. Bu kullanıcı manuel kabulüdür; asistanın yeni otomatik/cihaz koşumu değildir.

| Adım | Kullanıcı tarafından doğrulanan davranış | Sonuç |
|---|---|---|
| M-01 / H-01…02 | Mail bağlantısı ve uygulamada e-posta doğrulandı durumu | Geçti — kullanıcı bildirimi |
| M-02 | Girişli hesapta Hesap testi görevi oluşturma | Geçti — kullanıcı bildirimi |
| M-03 / H-03 | Çıkış iptalinde oturum korunması | Geçti — kullanıcı bildirimi |
| M-04 / H-03 | Onaylı çıkışta guest kayıtları, hesap görevinin gizlenmesi | Geçti — kullanıcı bildirimi |
| M-05 / H-04 | Yanlış parola hatası ve doğru girişte hesap görevinin dönmesi | Geçti — kullanıcı bildirimi |
| M-06 / H-04 | Tam kapatma/yeniden açılışta oturum ve görevin korunması | Geçti — kullanıcı bildirimi |
| M-07 | Giriş/kayıt modu değişiminde parola alanının temizlenmesi | Geçti — kullanıcı bildirimi |
| M-08 / H-05 | Sıfırlama bağlantısı ve yeni parola ile giriş | Geçti — kullanıcı bildirimi |
| M-09 / H-06 | İkinci hesap oluşturma ve ilk hesabın kayıtlarının görünmemesi | Geçti — kullanıcı bildirimi |

Önceki mail teslim bulgusu Spam'da bulunmayla kapandı; kullanıcı şimdi ilgili doğrulamayı da tamamladığını bildirdi. Kayıtlara parola, adres, davet veya doğrulama token'ı alınmadı. Bulut görev/alışveriş eşitlemesi ve yeni ev/davet kabulü bu testlerin kapsamında değildir. Mail marka değişikliği Firebase şablon engeli nedeniyle ayrı bekler.
