# Hesap ve profil

<a id="ev-25"></a>

<!-- Önceki kaynak: docs/prompts/25-hesap-ad-soyad.md -->

# EV-25 — Hesabım ad soyad

22 Aralık 2026 · v1.0 · Koddan önce sözleşme. Kullanıcı Hesabım'da hesabın sahibini ad-soyad ile ayırt etmek istedi. UR-01 genişlemesi K-01-05 (yeni kullanıcı isteği), DR-03/06. Mevcut öğretmen şartları/MVVM/PDD korunur; sahte varsayılan isim atanmaz.

### P-EV-25.1 — Profil adı domain ve güvenli Auth portu
Account'a optional nullable displayName ekle; eski hesaptaki yokluk null kabul. AccountRules fullName trim sonrası 1–80 kullanıcıca görünen karakter, iç kontrol/satır karakterleri yok; çok parçalı adlara zorunlu iki sözcük kuralı koyma. AuthRepository updateName ile yalnız o anki Firebase user.updateDisplayName güncellenir. Kaydet öncesi/sonrası UID sabit; eski UID hatasında yeni oturumu signOut etme. SDK userChanges/current mapping adı taşır. Yeni Firestore koleksiyonu/rules/deploy yok. AC-EV-25.1/2/3.

### P-EV-25.2 — Hesap VM ve mevcut tasarımda editör
Hesabım signed-in bölümünde Ad soyad ve kaydedilmiş değer; yoksa Ad soyad eklenmedi, düzenle eylemi mevcut sheet/header stilinde. Tek Ad soyad alanı ve Kaydet/Vazgeç. VM valide etsin, aynı UID'de sonucu kabul etsin; timeout başarı/iptal sayılmaz, geç userChanges güncellemesi gösterilir. Busy duplicate engeli, hata formda ve önceki isim korunur. UID değişince eski ad/input yeni hesaba görünmez ve kaydedilemez. İsim kalıcı Firebase Auth profilidir; ev displayName'i ayrı kalır, eski aktör adları değiştirilmez. AC-EV-25.2/3/4.

### P-EV-25.3 — Hedefli kanıt ve normal güncelleme
Yalnız hesap domain/VM/UI ve UID kişisel workspace testleri; tam uygulama regresyonu yok. Trim/Unicode/invalid/legacy/başarı/hata/timeout/switch/dispose/busy/cancel/320 görünümü ve workspace'in profil adında değişmemesini anlamlı testlerle doğrula. Analiz/normal iOS Keychain ve kişisel JSON korunumu; yeni manuel Ali/Saner/Mert kabulü ayrı. Auth profil adını gerçek kullanıcı adına asistan test verisiyle değiştirme. AC-EV-25.1…5.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-25.1 | Optional eski ad okunur; trim+1–80 grapheme/kontrol karakteri doğrulaması vardır |
| AC-EV-25.2 | Mevcut UID profil adı Firebase Auth'a kaydedilir; UI doğru hesap adını gösterir, ev adları değiştirilmez |
| AC-EV-25.3 | Busy/hata/timeout/eski UID/dispose bilgileri yeni hesaba taşımaz; eski değer sahte başarıyla değişmez |
| AC-EV-25.4 | Mevcut Hesabım ve sheet formu düzenle/kaydet/iptal/validation/dar ekranda işlevseldir |
| AC-EV-25.5 | Hedefli/native/veri ve gerçek manuel kabul ayrıdır; yeni rules/online yol/bağımsız ekran sayılmaz |

Çıktılar: account domain/port/SDK/VM/Page, küçük name editor, FakeAuth ve ilgili hedefli test/PDD. İsim kullanıcı beyanıdır; doğrulanmış kimlik/rol değildir. Ali yönetici, Saner/Mert üye test bağlamı ad-soyad alanından rol türetmez. Misafir alanı, parolalar ve kayıt şeması değişmez.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Hesabım ad soyad.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-25.1, P-EV-25.2, P-EV-25.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-25.1, AC-EV-25.2, AC-EV-25.3, AC-EV-25.4, AC-EV-25.5. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-027](../../../dogrulama/DEV-027.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-08 sonrası profil adı 1–80 karakter kümesiyle sınırlıdır. Evdeki görünen ad ayrı kalır.

**Bağlam** · K-01-05 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-027](../../kayitlar/DEV-027-hesap-ad-soyad.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-25.1 | [account.dart](../../../../lib/features/account/domain/account.dart), [firebase_auth_repository.dart](../../../../lib/features/account/data/firebase_auth_repository.dart) |
| P-EV-25.2 | [account_view_model.dart](../../../../lib/features/account/application/account_view_model.dart), [account_name_editor.dart](../../../../lib/features/account/presentation/account_name_editor.dart) |
| P-EV-25.3 | [account_name_test.dart](../../../../test/account_name_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-027](../../../dogrulama/DEV-027.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Geç dönen profil yanıtını başka UID’ye taşıma. Görünen ad değişikliği rolü etkilemesin.
