# EvOrtak — Flutter hesap modülü

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../prompts/Rules/general_rules.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

20 Aralık 2026 · v0.3 · UR-01, K-01-01…04 ve DR-04/05/06. Kaynak: Swift AccountView, AccountViewModel, FirebaseAccountService, RecentEmailStore ve DEV-004 canlı giriş/kayıt incelemesi.

- Hesabım üçüncü sekmesi; büyük başlık ve iOS gruplu formlar. Giriş/Kayıt segmenti, e-posta, şifre göster/gizle, kayıtta tekrar ve en az 6 karakter. Şifre trim/case dönüşümü yapılmaz; e-posta kenar boşlukları temizlenir.
- Gerçek Firebase Auth repository: kayıt, giriş, çıkış, userChanges oturum dinleme, doğrulama gönderme/reload+token yenileme ve şifre sıfırlama. SDK parola/oturum token kalıcılığını yönetir; uygulama parola/token dosyası yazmaz.
- Kayıt başarılı, doğrulama gönderimi başarısızsa hesap oluşturulmadı denmez; yeniden gönderme sunulur. Sıfırlama yanıtı hesap varlığını açık etmez. Hata mesajları Türkçe ve bilinen koda göre; Keychain/imzalama hatası yanlış şifre sayılmaz.
- İşlem sürerken çift gönderme kapalı. Sonucu bilinmeyen istekte önceki durum başarı diye gösterilmez. Doğrulama hesap sekmesi görünür ve uygulama aktifken 15 saniyede / geri dönüşte yenilenir; ağ hatası son bilinen durumu korur, elle kontrolde hata görünür.
- En çok 5 son e-posta cihazda tutulur, büyük/küçük harften bağımsız tekilleştirilir; adrese basma şifreyi boşaltır, geçmişten kaldırma hesabı silmez. Bozuk geçmiş auth'u engellemez; okunamayan dosya üstüne yazılmaz.
- Misafir `guest/` yolu aynen korunur. Girişte `accounts/<base64url UID>/` ayrı yerel kaynak açılır; hesap değişince eski navigator/form/listeler kapatılır. Geç gelen eski okuma/yazma yeni hesaba bağlanamaz. Çıkış misafir kaydına döner; silme/göç yapılmaz.
- Bu dilimde hesap kişisel listeleri cihazda ayrı saklanır. Swift'in hesap bulut eşitlemesi sonraki dilimdir; UI bulutla eşitlendi demez. Evim bağlantısı doğrulanmış hesapta gerçek HouseholdWorkspace/HouseholdPage akışına bağlıdır; EV-15/16 kullanılır. Doğrulama bir ev rolü değildir; ev/backend yetkileri bu dilimle tamamlanmaz.
- Core başarısızlığında kişisel devam auth'u etkinleştirmez. Oturum yükleme/stream hatasında önceki hesabın verisi gösterilmez; yeniden deneme vardır.

Kabul: validasyon SDK'ya ulaşmadan reddedilir; şifre değişmez; kayıt/e-posta kısmi başarısı doğru; hata ve çoklu istek tutarlı; refresh eski hesaba sonuç taşımaz; restore/çıkış kaynakları ayrılır; geç gelen A yüklemesi B'yi kapatmaz; açık form hesap değişince kapanır; responsive/açık-koyu; eski regresyonlar ve normal imzalı iOS build. Canlı e-posta/kayıt/oturum kabulü kullanıcı manuel testleriyle ayrıca yapılır; fake repository testi gerçek Firebase testi sayılmaz.

## Kullanıcıyla canlı kabul sırası

H-01…06 aşağıdaki senaryo tanımlarıdır; 20 Aralık dokuz adım kullanıcı bildirimiyle geçti. Swift uygulamasındaki hesaplar yeni Flutter Firebase projesinde kendiliğinden bulunmaz; kullanıcı kendi erişebildiği e-postayla Flutter projesinde yeni hesap açar. Parola/bağlantı/token sohbet veya belgelerde paylaşılmaz.

1. H-01: iPhone 17e → Hesabım → Kayıt ol. Kendi e-postası ve eşleşen en az altı karakter şifreyle Hesap oluştur. Hesabın/e-posta doğrulanmadı durumu ve doğrulama gönderim sonucu kontrol edilir. Gelen kutusu/spam ve yalnız yeni Firebase projesindeki Auth kaydı kullanıcı tarafından doğrulanır.
2. H-02: E-posta bağlantısını aç; uygulamaya dön veya Doğruladım, kontrol et. Aynı hesabın durumu doğrulandı olur. Yeniden gönderme hata/success sonucu doğru kalır.
3. H-03: Çıkış yap → Vazgeç oturumu korur; ardından onayla → misafir görev/alışveriş kayıtları geri gelir. Hesap verileri misafir listesine aktarılmaz.
4. H-04: Yanlış şifre açıklayıcı hata verir, şifre değiştirilmez. Doğru şifreyle giriş yapılır; uygulama kapatılıp açılınca aynı oturum ve hesap listesi geri gelir. Bu adım gerçek Keychain/restore kabulüdür.
5. H-05: Giriş ekranında adresi gir → Şifremi unuttum. Hesap varlığını açıklamayan yanıt ve e-posta bağlantısı kontrol edilir. Parola değiştirme adımını kullanıcı kendisi yapar; yeni parola ile giriş doğrulanır.
6. H-06: Gerekirse ikinci kendi test hesabıyla A/B listeleri ve misafir alanı ayrı kontrol edilir. Açık form varken dışarıdan oturum değişimi otomatik widget testinde var; canlı çok cihaz/backend yetki testi henüz yok. Son beş adres seçimi/kaldırma ve şifre temizliği kontrol edilir.

Bir hata olursa kullanıcı yalnız ekran mesajı ve adımını paylaşır. Gerçek hesap/e-posta gönderimi asistan tarafından bu geliştirme turunda yapılmadı.

## Durum/işlem sözleşmesi — v0.2

18 Aralık 2026. Önceki modül metni korunarak mevcut AccountViewModel ve repository davranışı ayrıntılandırıldı.

| İşlem/durum | Girdi / önkoşul | Başarı | Başarısızlık / yarış |
|---|---|---|---|
| watch / retrySession | Yeni dinleme generation'ı | account veya null, ready=true | Stream hata: ready=false, sessionError; eski abonelik olayı elenir |
| authenticate | ready, available, !busy; geçerli e-posta/parola | Register/signIn, repository.current kabul edilir | Geçersiz giriş SDK çağırmaz; ikinci işlem reddedilir |
| Kayıt sonrası mail | Oluşmuş hesabın kimliği | Aynı hesapta doğrulama mesajı | Mail hatası hesabı geri silmez; yeniden gönder bilgisi |
| resetPassword | Geçerli e-posta | Genel yanıt | Backend hatası başarı gibi gösterilmez; adres varlığı açıklanmaz |
| resendVerification | Oturum var | Aynı hesapta gönderim mesajı | Hesap yoksa giriş hatası; eski sonuç başka hesaba mesaj taşımaz |
| refresh | Oturum var; sessiz ve verified ise çağrı yapılmaz | Reload/token sonrası güncel hesap | Sessiz hata yanlış verified üretmez; manuel hata görünür |
| signOut | Aynı işlem kilidi | Repository oturumu kapanır; guest kaynak seçilir | Hata mevcut hesabı gizlice kapatmaz; UI iptal çağrı yapmaz |
| e-posta geçmişi | Önce load; yazılar sırayla | En fazla 5 tekil adres; son kullanılan başta | Bozuk load/save sonrası dosyaya yeni yazı kapalı; auth devam eder |

E-posta trim ve basit e-posta regex'inden geçer; girişte parola boş olamaz, kayıtta characters ile grapheme sayımı en az 6 ve confirmation eşitliği gerekir. Parola/token kalıcılığı SDK'ya aittir. DeviceEmailHistory uygulamanın kolaylık adreslerini tutar; oturum sırrı değildir. UnavailableAuthRepository available=false ve watch=null ile guest akışını sağlar; Auth işlemi açık hata verir.

Hata mesajının farklı hesaba taşınmaması initialId kontrolüyle korunur; watch için generation vardır. Bunlar istemci durum önlemleridir; bağımsız backend rol/üyelik güvenliği iddiası değildir. Kaynaklar: [AccountViewModel](../../lib/features/account/application/account_view_model.dart), [AuthRepository](../../lib/features/account/domain/auth_repository.dart), [AccountRules](../../lib/features/account/domain/account.dart).

**18 Aralık tarihsel not:** kayıt/mail kısmi kabulü bu aşamada vardı; 20 Aralık tam kullanıcı bildirimi aşağıdadır.

## Flutter SDK/API ve tekil kabul bağlantısı — DEV-013

Auth portunun her metodunun SDK karşılığı, önkoşulu ve başarı/hata davranışı [06 Auth işlem matrisi](../teslim-belgeleri/06-yetkilendirme.md) içindedir. Sözleşme sürüm 1.1 [EV-08](../prompts/Security/Authentication.md#ev-08) altında model/validasyon, adaptör, VM, adres geçmişi, form/kapsam ve test olarak küçük adımlara ayrılır. AC-EV-08.1…10 için gerçek test kimliği/satırı ve canlı kabul sınırı [tekil eşleştirmede](../teslim-belgeleri/08-izlenebilirlik.md). Bu bağlantılar gerçek Flutter başlangıç/hesap dokümantasyonudur; Swift sınıf listesi bunların yerine geçmez.

## Güncel manuel bulgu kaydı

[İkinci hesapta doğrulama maili teslim edilmedi — 20 Aralık 2026](../dogrulama/HESAP-MANUEL-SONUCLAR.md). Kullanıcı maili Spam klasöründe buldu; teslim gerçekleşti. Sonraki dokuz test kabulü doğrulama ve H-06 ayrımını da kapsar.

## Güncel manuel kabul — 20 Aralık 2026

Dokuz adımlık hesap testlerinin tamamı kullanıcı bildirimiyle geçti. H-01…06 hesap akışı bu bildirim kapsamında manuel kabul edildi; ayrıntılar [sonuç kaydında](../dogrulama/HESAP-MANUEL-SONUCLAR.md). Önceki “bekliyor/kısmi” bölümleri geliştirme aşaması tarihçesidir. DEV-018 güncel suite yeniden geçti; bu otomatik/fake kanıt gerçek yeni hesap oluşturma değildir. Ev/davet/üyelik kodu artık var; ortak görev/ürün backend’i hâlâ sonraki dilimdir.

## DEV-027 — hesap sahibinin adı
Optional Account.displayName / AccountRules.fullName (trim, 1–80 grapheme, kontrol karakteri yok), AuthRepository.updateName ve current-user Firebase profile update eklendi. Hesabım'da tek alanlı editör Kaydet/Vazgeç sunar; busy/timeout/hata/eski UID korunur. K-01-05 kullanıcı ekidir; ev profil adları senkronlanmaz. [EV-25](../prompts/Modules/Account/base.md#ev-25), [hedefli sonuç](../dogrulama/DEV-027.md).

DEV-039: ad düzenleme artık ismin yanındaki küçük Düzenle/pencil; aynı AccountNameEditor/save/iptal ve UID koruması. Gereksiz Hesabın ara başlığı kaldırıldı. 44pt alan, 320/2x ve uzun ad iki satır sınırı hedefli testli. [Kanıt](../dogrulama/DEV-039.md).
