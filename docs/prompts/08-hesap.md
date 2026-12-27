# EV-08 — Hesap, doğrulama ve oturum

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · Hazırlanma: 18 Aralık 2026 · Hazırlayan: asistan.

**Durum:** Mevcut kod/kayıttan geriye dönük uzlaştırıldı; bu metinlerin geçmişte çalıştırıldığı iddia edilmez.

Gerçek geçmiş: DEV-009. Bu dosya eski DEV metinlerini değiştirmez.

## Amaç

Hesap, doğrulama ve oturum için küçük promptlar, ölçülebilir kabul kriterleri ve gerçek çıktı bağlantılarıyla geliştirmeyi yönetmek.

## Bağlam

Gereksinimler: **UR-01; K-01-01…04 kısmi; DR-05, DR-06**. [Ortak bağlam](BAGLAM.md), [mimari](../teslim-belgeleri/03-teknik-mimari.md), [veri](../teslim-belgeleri/04-veri-modeli.md), [yetki](../teslim-belgeleri/06-yetkilendirme.md) ve ilgili gereksinim bölümleri geçerlidir. Kabul kriterleri bütün UR/K grubunun tamamlandığı anlamına gelmez.

## Sıralı promptlar

Ortak bağlamı ve referans belgelerin kullanılan sürümünü her uygulama kaydına ekle. Aşağıdaki adımları sırayla, her adımın çıktısını inceleyerek uygula.

### P-EV-08.1 — Hesap kurallarını ayır

```text
Account(id,email,verified) ve AccountRules'u SDK'dan bağımsız tanımla.
E-posta trim ve basit biçim doğrulaması; girişte boş olmayan parola; kayıtta
characters grapheme sayımı en az 6 ve confirmation eşitliği olsun. Parolaya
trim veya case dönüşümü yapma. Geçersiz girişte Auth çağrısı yapma.
AC-EV-08.1/9; verified alanı ev yöneticisi rolü değildir.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-08.2 — Auth adaptörü ve durumunu bağla

```text
AuthRepository available/current/watch/signIn/register/sendVerification/
refresh/resetPassword/signOut sözleşmesini oluştur. FirebaseAuthRepository
userChanges kullanıp User→Account eşlesin; yalnız evortak-flutter hedeflensin.
Doğrulama/sıfırlamada dil tr; refresh reload+aynı uid token yenilemesi; bilinen
SDK hataları Türkçe AccountFailure olsun. user-not-found sıfırlamada genel
sonucu bozmasın; Keychain hatası güvenli oturum hatası olarak kalsın.
UnavailableAuthRepository guest watch/null ve available=false sağlasın.
AC-EV-08.7/10; fake test SDK ağ kabulü değildir.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-08.3 — Oturum değişimini güvenli sun

```text
AccountViewModel ready/busy/account/sessionError/message durumlarını yönet.
watch retry'da eski aboneliği ve generation sonucunu ele. _perform aynı anda
ikinci işlem almasın. Register sonrası mail başarısızsa hesabı silme/başarısız
kayıt deme; yeniden gönder sun. Sessiz refresh hatası verified üretmesin;
manuel hata görünür olsun. initialId ile A'nın geç hatası B'ye mesaj taşımasın.
Başarısız çıkışta oturumu gizlice kapatma. AC-EV-08.2/3/6.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir; diğer davranışı koru.
```

### P-EV-08.4 — Cihaz e-posta geçmişi

```text
DeviceEmailHistory aynı sürüm 1 JSON repository ile yalnız {email} kayıtlarını tutsun. AccountViewModel load bitmeden yazmasın; yazıları sıralasın, case-insensitive en çok 5 tekil adresi son kullanılan önce olacak şekilde saklasın. Geçmişten silmek Auth hesabını silmesin. Bozuk okuma veya yazmada üzerine yazmayı durdur; Auth girişini engelleme. AC-EV-08.8.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir.
```

### P-EV-08.5 — Hesap formu ve kaynak geçişi

```text
AccountPage giriş/kayıt segmenti, e-posta, parola/göster, kayıtta tekrar, adres geçmişi; oturumda verified/gönder/kontrol/çıkış sunsun. Mod/sekme değişince parolayı temizle; kayıt sonrası Hesabım seçimi ve mesaj korunsun. Görünür/aktifken doğrulama 15 saniyede ve geri dönüşte yenilensin. Çıkış onayı iptali çağrı yapmasın. PersonalWorkspace/SessionApp ile UID değişiminde açık route/form atılsın, guest otomatik taşınmasın. AC-EV-08.4 ve AC-EV-03.4/5/7.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir.
```

### P-EV-08.6 — Hesap testleri ve canlı kabul

```text
AC-EV-08.1…10 için fake repository/VM/widget/dosya testlerini eşleştir. H-01…06 canlı senaryolarını ayrıca kaydet; kullanıcıda kayıt/mail görünmesi H-01 kısmi, verified/restore/reset/ikinci hesap başarıları ayrıca bekler. Test hesabı veya e-posta gönderimini kendiliğinden yapma. Gerçek SDK adaptör çağrılarının fake testlerle tamamen doğrulandığını iddia etme.
Yalnız Çıktılar bölümündeki ilgili dosyaları değiştir.
```

## Kabul kriterleri

| Kimlik | Ölçülebilir koşul | Kontrol / kanıt yolu |
|---|---|---|
| AC-EV-08.1 | Boş/geçersiz/eşleşmeyen kayıt girdileri backend çağırmaz; Unicode karakter sayımı korunur. | test/account_view_model_test.dart |
| AC-EV-08.2 | İstek beklerken ikinci giriş gönderilmez; başarısız çıkış mevcut hesabı korur. | test/account_view_model_test.dart |
| AC-EV-08.3 | Geç gelen hesap sonucu ve yenileme hatası farklı hesabın durumunu değiştirmez. | test/account_view_model_test.dart |
| AC-EV-08.4 | Formlar, doğrulama ve çıkış iptali widget testleriyle kapsanır. | test/account_page_test.dart |
| AC-EV-08.5 | Canlı kayıt/doğrulama/yeniden açılış/yanlış parola/sıfırlama/iki hesap kabulü ayrı tamamlanır. | docs/modules/hesap.md H-01…06; tamamı geçmedi |
| AC-EV-08.6 | Kayıt başarılı ama doğrulama gönderimi hatalıysa hesap korunur; yeniden gönderme ve refresh ile güncelleme mümkündür. | [Tekil kanıt eşleştirmesi](../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-08.7 | Boş sıfırlama adresi backend çağırmaz; uygun hesap varlığını ifşa etmeyen yanıt gösterilir. | [Tekil kanıt eşleştirmesi](../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-08.8 | En çok 5 adres case-insensitive tekildir; geçmişten silme hesabı silmez; bozuk geçmiş Auth engellemez ve üzerine yazılmaz. | [Tekil kanıt eşleştirmesi](../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-08.9 | E-posta trim edilir; parola boşluk/büyük harfleriyle aynen adaptöre iletilir. | [Tekil kanıt eşleştirmesi](../teslim-belgeleri/08-izlenebilirlik.md) |
| AC-EV-08.10 | keychain-error mesajı güvenli oturum/imzalama hatasıdır; yanlış parola metni değildir. | [Tekil kanıt eşleştirmesi](../teslim-belgeleri/08-izlenebilirlik.md) |

## Kapsam dışı

Apple giriş, hesap silme, Firestore profil CRUD ve ev yetkileri.

## Çıktılar

- [lib/features/account/domain/account.dart](../../lib/features/account/domain/account.dart)
- [lib/features/account/domain/auth_repository.dart](../../lib/features/account/domain/auth_repository.dart)
- [lib/features/account/data/firebase_auth_repository.dart](../../lib/features/account/data/firebase_auth_repository.dart)
- [lib/features/account/data/device_email_history.dart](../../lib/features/account/data/device_email_history.dart)
- [lib/features/account/application/account_view_model.dart](../../lib/features/account/application/account_view_model.dart)
- [lib/features/account/presentation/account_page.dart](../../lib/features/account/presentation/account_page.dart)

- [lib/app/personal_workspace.dart](../../lib/app/personal_workspace.dart)
- [lib/app/session_app.dart](../../lib/app/session_app.dart)
- [test/account_view_model_test.dart](../../test/account_view_model_test.dart)
- [test/account_page_test.dart](../../test/account_page_test.dart)
- [test/personal_workspace_test.dart](../../test/personal_workspace_test.dart)

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — v1.0: Öğretmen örneğinin amaç/bağlam/sıralı prompt/AC/kapsam dışı/çıktı düzeni EvOrtak’a uyarlandı. Bu incelemede uygulama kodu değiştirilmedi. Test adayları [eşleştirme belgesinde](../teslim-belgeleri/08-izlenebilirlik.md); gerçek sonuçlar eski DEV kayıtlarında korunur. Yeni uygulama için kullanılan metin/sürüm ayrı DEV kaydında sabitlenir.

18 Aralık 2026 — v1.1 / DEV-013: İlk proje şartları ve öğretmen şablonuyla Flutter odaklı ayrıntılandırıldı; somut alan, validasyon, dosya, hata ve test sınırları eklendi. Yeni kriterler mevcut kriterlerin kimliğini değiştirmeden sona eklendi. Bu metinler geriye dönük hazırlanmıştır; gerçek eski DEV kayıtlarının yerine geçmez.

## Güncel okuma eki

Sonradan eklenen açıklama. Sonradan düzenlenmiş sözleşme. İlk kullanılan girdiler DEV kayıtlarında.

EV-03 ve EV-07 sonrasında kayıt, doğrulama ve oturum geçişini kur. Hesap değiştiğinde eski form yeni UID adına yazamaz.

**Bağlam** · K-01-01 · K-01-02 · K-01-03 · K-01-04 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-009](kayitlar/DEV-009-hesap-aktarimi.md) · [DEV-013](kayitlar/DEV-013-flutter-pdd-tam-denetim.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-08.1 | [account.dart](../../lib/features/account/domain/account.dart), [auth_repository.dart](../../lib/features/account/domain/auth_repository.dart) |
| P-EV-08.2 | [firebase_auth_repository.dart](../../lib/features/account/data/firebase_auth_repository.dart), [account_view_model.dart](../../lib/features/account/application/account_view_model.dart) |
| P-EV-08.3 | [session_app.dart](../../lib/app/session_app.dart) |
| P-EV-08.4 | [device_email_history.dart](../../lib/features/account/data/device_email_history.dart) |
| P-EV-08.5 | [account_page.dart](../../lib/features/account/presentation/account_page.dart), [personal_workspace.dart](../../lib/app/personal_workspace.dart) |
| P-EV-08.6 | [account_view_model_test.dart](../../test/account_view_model_test.dart), [account_page_test.dart](../../test/account_page_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-009](../dogrulama/DEV-009.md) · [DEV-013](../dogrulama/DEV-013.md)
