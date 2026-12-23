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
