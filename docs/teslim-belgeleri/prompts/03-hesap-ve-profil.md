# FL-03 — Hesap, doğrulama ve profil adı

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
E-posta/parola oturumu, doğrulama ve sade hesap ekranını aynı UID sınırında tamamla.

## Bağlam
Gereksinim:UR-01; K-01-01…05; DR-05/06. Önkoşul:FL-00/01/02. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

Account:id, email, verified, nullable displayName. AuthRepository available/current/watch/signIn/register/sendVerification/refresh/resetPassword/signOut/updateName. Gerçek adaptör Firebase userChanges; unavailable adaptör hazır değilken guest/null. E-posta trim ve basit biçim; giriş parolası boş değil, kayıt en az6 Unicode grapheme ve tekrar eşit; parolaya trim/case dönüşümü yok. Profil ad-soyad trim1…80 grapheme, kontrol/satır karakteri yok; iki sözcük zorunlu değil. Evde görünen1…40 UTF16 adı bundan ayrıdır.
E05: misafirde Giriş yap/Kayıt ol segmenti, e-posta/son adresler, parola göster-gizle, kayıtta tekrar, Şifremi unuttum. Mod/sekme geçişinde parola temizlenir. Oturumlu Hesabım sırası profil→tercihler→ev/geçmiş→cihaz bilgisi→çıkış. Profilde ad ve hemen yanında küçük kalem/Düzenle; büyük ayrı ad düzenleme kartı ve yinelenen Hesabın başlığı yok. E-posta ve doğrulama durumu; doğrulanmadıysa Tekrar gönder/Doğruladım kontrol et. Çıkış en altta, açık onaylı; iptalde oturum aynı.

## Sıralı küçük promptlar

### P-FL-03.1 — Hesap modeli, doğrulama ve port

```text
Account/AccountRules/AuthRepository portlarını SDK bağımsız oluştur. Yukarıdaki e-posta,6-grapheme kayıt/tekrar ve1–80 grapheme profil kurallarını uygula; parola asla trim/case dönüşümüne uğramasın. Kullanılabilirlik/current/watch ve bütün eylem imzaları bu domain sözleşmesindedir.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-03 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-03.2 — Firebase Auth adaptörü

```text
AccountRules ve AuthRepository'yi ayır, Türkçe doğrulama/sıfırlama e-postası gönder. Register başarılı ama mail gönderimi başarısızsa hesabı silme veya kayıt başarısız deme; yeniden gönder sun. Password reset uygun adreste hesap varlığını açıklamayan genel yanıt versin. Keychain/imza hatasını yanlış şifre diye çevirme.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-03 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-03.3 — Hesap koordinasyonu

```text
busy çift işlemi engellesin; UID/generation sabitlenip geç refresh/hata yeni hesaba taşınmasın. Görünürken doğrulama15 saniyede ve resume'da yenilenebilir; her liste okumasında force token döngüsü yok. Profil update yalnız current user, eski UID yüzünden yeni hesabı çıkışa zorlama. Widget üretmeden AccountViewModel ve profil kaydetme durumu tamamlanır.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-03 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-03.4 — E05 hesap ve profil arayüzü

```text
FL-01 stili ve yukarıdaki E05 alan sırasıyla AccountPage ve küçük ad düzenleme sheet'i oluştur. Giriş/kayıt modları, son adresler, parola gizle-göster, doğrulama ve reset, iptalli çıkış gerçek VM'ye bağlı olsun. Ad yanında küçük Düzenle; ayrı büyük buton veya Hesabın başlığı olmasın. Sekme/mod değişimi parolayı temizlesin,320px/2x ve klavye güvenli olsun.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-03 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-03.5 — Hesap doğrulaması

```text
Fake port ve widget ile unicode/parola aynen iletim, bozuk e-posta, name cancel/late UID, giriş-kayıt şifre temizliği, başarısız çıkış, register+mail hata ve reset genel yanıt testlerini yap. Demo Auth ve gerçek e-posta/Keychain testlerini ayrı raporla.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-03 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-03.1:** Kayıtta5 grapheme ret,6 kabul; eşleşmeyen tekrar ret; boşluk/büyük harf içeren parola aynen gider.
- **AC-FL-03.2:** Doğrulama hatası hesap kaybı yapmaz; doğrulanmamış hesap ortak backend yazısı yapamaz.
- **AC-FL-03.3:** Ad kaydet kalıcıdır; Ali/Saner/Mert adları rol veya doğrulanmış kimlik sağlamaz.
- **AC-FL-03.4:** Çıkış iptali yazmaz, eski hesap formu yeni UID'ye kayıt taşımaz; beklerken ikinci çağrı yok.

## Çıktılar
- `lib/features/account/`
- `lib/app/session_app.dart`
- `test/account_view_model_test.dart`
- `test/account_page_test.dart`
- `test/account_name_test.dart`

## Kapsam dışı
Apple/OAuth girişi, hesap silme, kurumsal kimlik doğrulama; üretim e-posta şablonu değişti iddiası.
