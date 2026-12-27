# EvOrtak — Güncel şart, PDD ve örnek uygunluk denetimi

**Güncel okuma:** aşağıdaki ayrıntılı tablo DEV-018 tarihli denetim anıdır. Sonraki güncellemeler belgenin sonundadır; güncel DEV-038 ile 10 online şema yolu ve 13 görünüm türü vardır. 15+15/final şartları tamam değildir; bildirim manuel kabulü ve önceki koşullu gerçek cihaz/OS kontrolleri bekler.

20 Aralık 2026 · v2.0 / DEV-018 · Kapsam: mevcut ilerlemenin tüm belgelerinde yapısal envanter/bağlantı/kimlik ve koruma kontrolü; güncel ana belgeler/modüller/kümelerde içerik-kod-kanıt karşılaştırması. Bu rapor öğretmenin resmi kabulü veya nihai teslimin tamamlandığı beyanı değildir.

**Sonuç:** Geliştirilen kapsamın PDD/mimari/kanıt düzeni uygundur; bulunan güncel belge kusurları bu tur giderildi. Dersin **15 anlamlı veri yapısı, 15 ekran ve merkezi görev/ürün verisi** şartları henüz tamamlanmamıştır. Geliştirme yöntemiyle final ürün kabulü ayrı değerlendirilir.

## Esas alınan özgün kaynaklar

- Öğretmenin tam ders duyurusu DUYURU-1 tekrar okundu: 13.396 karakter; SHA-256 `f03e9131770e3199ace2fa7b6535f4c188df00df4fe2c6c47e56fcedfb67530f`. Özel arşivdeki dosya ilk manifestle aynı. DUYURU-2 için önceki manifest bilgisi vardır; bu tur ikinci bağımsız tam metin yeniden elde edilmiş sayılmaz.
- Verilen flutter_pdp.zip: 2.745 girdi; SHA-256 `676b00f82d0189aa3ac9ebf469e38f027ddba02528ef0aab548b944fb7d23ed3` tekrar doğrulandı. Rehber/11 konu/32 küçük prompt/35 AC ve yerel kaynak seçkisi incelendi; örnek uygulama/testleri çalıştırılmadı.
- [AGENTS](../../AGENTS.md), [01 ürün](01-proje-ozeti.md), [02 gereksinim](02-gereksinimler.md), [03 mimari](03-teknik-mimari.md), [04 veri](04-veri-modeli.md), [05 UI](05-ekranlar-ve-akislar.md), [06 yetki](06-yetkilendirme.md), [07 PDD](07-pdd-calisma-kurallari.md), modüller, gerçek DEV-001…017 ve [manuel bulgular](../dogrulama/EV-DAVET-MANUEL-TESTLER.md).
- Öğretmenin örneği yöntem referansıdır. Material3/indigo, SchoolRepository ve bellek içi veri gibi o örneğe özgü tercihler EvOrtak'a zorunlu talimat sayılmadı. Örnekte de bazı dosyalarda şablon başlıkları eksiktir; her biçimi kusursuz nihai teslim sayılmaz.

## Hocanın şartlarıyla tek tek karşılaştırma

| Şart | Şu anki gerçek karşılık | Değerlendirme / kalan iş |
|---|---|---|
| Flutter/Dart | 39 lib, pubspec/lock, gerçek Flutter uygulaması | Mevcut kapsam uygun |
| Android veya iOS'tan en az biri | DEV-017 normal imzalı iOS build/update/launch/Keychain; kullanıcı hesap deneyimi | iOS kanıtı var; Android zorunlu değil ve test edilmedi. Bu tur native build tekrar koşulmadı |
| ≥15 anlamlı tablo/koleksiyon | Dört uygulanmış ev/üyelik/ad/davet şema yolu; 18 gelecek veri adayı | **Tamam değil**: aday isimleri, Auth alanları, VM/enum veya tekil belgeler 15 yapı sayılmaz; gelecek yapıların tam alan/ilişki/CRUD/yetki/sorgu tasarımı da bekler |
| ≥15 farklı çalışan ekran | Dört ana görünüm + iki modal editör | **Tamam değil**: login/register durumları, menü, confirmation ve davet satırları ayrı ekran diye şişirilmez |
| Gerçek online backend/CRUD | Auth ve ev/davet/üyelik Firestore adaptörleri/rules Frankfurt'ta yayında | **Kısmi**: görev/ürünler hâlâ guest/UID JSON; tüm kullanıcı verisinin merkezi yönetimi tamam değil |
| Authentication/oturum | Kayıt/giriş/çıkış/restore/verify/reset; 9 hesap testi kullanıcı kabulü | Mevcut hesap kapsamı kanıtlı; fake sonucu gerçek SDK testi diye sunulmadı |
| Authorization/işlem yetkisi | Verified + owner/member + home/current/profile/invitation kuralları | Backend kontrolü var; UI gizlemesiyle sınırlı değil. 114 demo izin/ret/atomiklik/yarış kontrolü; yeni canlı çok hesap kabulü ayrı bekler |
| Çoklu rol | Ev ownerID ve güncel üyelikten türeyen Yönetici/Üye | İki gerçek rol merkezi ev kaynağında; misafir/verified ayrı rol sayılmaz. Genel admin veya dört örnek rol zorunlu varsayılmadı |
| Loading/error/empty/responsive | Ortak VM durumları, retry, deadline, 320/klavye/2x/uzun ad testleri | Mevcut alt kapsam testli; gerçek offline→online toparlanma manuel tekrarı ve tüm gelecek ekranlar bekler |
| Detaylı PDD | 01…07, altı Flutter modülü, 17 küme/58 küçük prompt/93 AC | Mevcut kapsamın alan/işlem/UI/yetki/hata/test ilişkileri var; eski kapsam geriye dönük tarihiyle, yeni kapsam iş sırasında kaydedildi |
| Gereksinim→prompt→kod→test | 12 UR/51 K/8 DR, 39 kaynak ve 84 gerçek test adı/satırı eşleşti | Doküman zinciri tam; her AC'de test/kaynak/manuel/plan ayrımı var. 93 AC'nin tamamı test passed veya ürün tamamlandı demek değildir |
| GitHub/teslim bildirimi | Yerel Git indeksinde yalnız README.md/.gitignore; uygulama/docs untracked | **Teslim riski**: commit/push/uzak sürüm ve Excel bildirimi doğrulanmadı; bu denetim bunları yapmadı. 10 Aralık tarihi proje bildirimidir, final tarihi varsayılmadı |

## Gerçek veri ve ekran envanteri

| Uygulanmış online yol | İş gerekçesi | Sayım sınırı |
|---|---|---|
| households/<home> | Ev kökü, owner/memberIDs/createdAt/deletedAt | Bir ev yapısı; her ev belgesi ayrı yapı sayılmaz |
| users/<uid>/membership/current | Tek aktif üyelik/ev işaretçisi | Ayrı üyelik yapısı; root users dokümanı var varsayılmaz |
| households/<home>/members/<uid> | Evde görünen ad ve UID bağlantısı | Ad profili; Auth e-postası koleksiyon diye sayılmaz |
| invitations/<token> | Süre/creator/statü/tek kullanımlık kabul | Davet yapısı; geçmiş satır sayısı koleksiyon adedi değildir |

Bu sayım uygulanmış **dört şema türüdür**; özel üretim kullanıcı/ev belgelerinin içerik veya adet sayımı bu denetimde yapılmadı. Fiziksel veri başlıkları ve gelecek 18 aday [04](04-veri-modeli.md) içindedir.

| Çalışan görünüm türü | Kaynak | Sayım |
|---|---|---|
| Bugün | [TaskPage](../../lib/features/tasks/presentation/task_page.dart) | Ana sayfa |
| Alışveriş | [ShoppingPage](../../lib/features/shopping/presentation/shopping_page.dart) | Ana sayfa |
| Hesabım | [AccountPage](../../lib/features/account/presentation/account_page.dart) | Login/register/oturumlu aynı sayfanın durumları |
| Evim | [HouseholdPage](../../lib/features/household/presentation/household_page.dart) | Üye/davet/yönetim aynı sayfada |
| Görev editörü | [TaskEditor](../../lib/features/tasks/presentation/task_editor.dart) | Modal form, ekle/düzenle aynı tür |
| Ürün editörü | [ShoppingEditor](../../lib/features/shopping/presentation/shopping_page.dart) | Modal form, ekle/düzenle aynı tür |

Toplam **6 görünüm türü** muhafazakâr envanterdir; 15 çalışan ekran şartı karşılandı sayılmaz. Tam UI/durum/navigasyon sözleşmesi [05](05-ekranlar-ve-akislar.md).

## Bulunan ve bu tur giderilen belge kusurları

1. Ürün özeti/kararlar/teslim rehberi/izlenebilirlik ve bazı modüllerde ev aktarımı/Firestore/roller yokmuş gibi kalan güncel cümleler düzeltildi. Eski 52/71 test sayısı ile 84 güncel sonuç ayrı tarihsel aşama olarak gösterildi.
2. Hesap modülündeki “henüz kabul edilmedi” ifadesi, kayıtlı 9 adım kullanıcı kabulüyle uzlaştırıldı; başlık Flutter odaklı yapıldı. Guest/UID kodlaması güvenlik/şifreleme diye sunulmadı.
3. Ayrılma bazı son notlarda UR-12 finans/arşiv diye yanlış bağlanmıştı. **Doğrusu UR-11**, K-11-03 alt kapsamıdır; UR-12 offline/eşitlemedir. Kabul matrisinde gerçek ayrılma kodu ve eksik borç/devir/arşiv kapıları ayrı yazıldı. 12 UR/51 K/8 DR'nin asıl koşul metni değiştirilmedi.
4. EV-16 v1.1 P-16.5 UI+repository/rules+VM+onay+testi birleştiriyordu. Güncel **v1.2 P-16.5…9** beş odaklı adıma ayrıldı. 54→58 prompt artışı yeni özellik/test veya eski yürütme değildir; v1.1 snapshot/hash özel yerel arşivde, gerçek DEV-017 değişmeden korunur. Kaynaktaki P-16.5 eski v1.1 üretim etiketi dış eşleştirmede açıklandı.
5. Başlangıç faz tablosu ve API sözlüğü son ev/üyelik yönetimini içermiyordu; HouseholdWorkspace/Inbox ve gerçek members/removeMember/deleteHome/leaveHome/removeHistory API'leri eklendi. Kapatma fiziksel purge veya salt-okunur finans arşivi sayılmadı.
6. 15 veri adayı ile uygulanmış yapı, akış ID'leri ile gerçek ekran, otomatik kanıt ile manuel kabul ayrımı tek güncel raporda açık hale getirildi. Git'te izlenmeyen uygulama/dokümanlar teslim riski olarak yazıldı; izinsiz stage/commit/push yapılmadı.

## Mevcut ürün sınırları — belgeyle geçti sayılmaz

Ortak görev/alışveriş ve kişisel online veri, çok cihaz revizyon/eşitleme/kalıcı offline kuyruk; finans/pay/ödeme/ek/push; borçla ayrılma K-11-01, yönetici devri K-11-02 ve geçmiş salt-okunur arşiv K-11-04 bekliyor. Bugünkü basit üyelik ayrılması finans uygulandı anlamına gelmez; finans kodlanmadan borç/ilişki kapıları tasarıma ve rules'a eklenmelidir.

Yeni ad titremesi/offline toparlanma/üye çıkarma/ev kapatma/gönüllü ayrılma için [manuel 42–49](../dogrulama/EV-DAVET-MANUEL-TESTLER.md) tekrar kabulü bekler. Kullanıcının önceki “bulduğum hatalar bunlar” mesajı bütün 41 test geçtiye çevrilmedi. Native cold link ve gerçek paylaşım hedefi de fake/widget ile tamamen doğrulanmış sayılmaz. Bilinen yüzen cam alt çubuk görsel farkı [05](05-ekranlar-ve-akislar.md) içinde açık kalır.

## Bu denetimde gerçek doğrulama ve koruma

- flutter analyze: **No issues found**; flutter test: **84/84 geçti**.
- Demo Firestore: **114/114 geçti**, yalnız loopback/demo-evortak; gerçek ev/üyelik üzerinde yazma/silme yapılmadı.
- Canlı read-only kontrol 2026-12-20T16:01:51.913Z: Frankfurt europe-west3/Standard, freeTier=true/billingEnabled=false; rules kaynağı yerelle aynı; kimliksiz GET 403. Bu denetim deploy yapmadı.
- Native/iOS build bu tur tekrarlanmadı; DEV-017 normal imzalı build/update/launch/Keychain ve dört kişisel dosya hash koruması önceki gerçek kanıttır. Sonuçlar yeni koşum diye sunulmadı.
- Statik import taramasında domain→SDK/dosya/widget, presentation→Firebase/dosya/data adaptörü ve feature VM→somut Firebase/dosya ihlali bulunmadı. Bu sınırlı mimari tarama, tüm davranışın veya erişimin kusursuzluğu ispatı değildir.
- 39 kaynak ve 84 gerçek testin tam ad/yol eşleştirmesi ve 93 AC açık referansı bulundu. P/AC'ler benzersiz; şablon/plan/Swift ekleri passed yapılmadı. Yeni dört küçük prompt için mevcut kod/sürüm bağlantısı eklendi.
- 118 korumalı kaynak/test/platform/config/tool/eski DEV/kök README dosyası hash ile değişmedi. Özgün gereksinim 71 satırı (12 UR/51 K/8 DR) korundu. Dokümanlarda kontrol edilen API-key/JWT/özel /Users yolu desenine rastlanmadı; konfigürasyon/plist Gitignore dışında yayımlanmış sayılmaz, ignored oldukları doğrulandı.

## Dosya bazında belge envanteri

Başlangıçta 83 docs vardı; bu denetimin görev/sonucu ile **85 docs** oldu. Her dosyada kimlik/başlık/bağlantı/kanıt ve koruma envanteri; güncel ana/modül/küme içeriğinde semantik karşılaştırma yapıldı. Tarihsel dosyalar yeni yürütme gibi düzenlenmedi. Önceki 18 Aralık şart raporu ve EV-16 v1.1 özel arşivde korundu.

| Dosya | Denetim kapsamı |
|---|---|
| [01-proje-ozeti.md](01-proje-ozeti.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [02-gereksinimler.md](02-gereksinimler.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [03-teknik-mimari.md](03-teknik-mimari.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [04-veri-modeli.md](04-veri-modeli.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [05-ekranlar-ve-akislar.md](05-ekranlar-ve-akislar.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [06-yetkilendirme.md](06-yetkilendirme.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [07-pdd-calisma-kurallari.md](07-pdd-calisma-kurallari.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [AKTARIM-PLANI.md](AKTARIM-PLANI.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [CALISTIRMA.md](CALISTIRMA.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [GERIYE-DONUK-TAMAMLAMA.md](GERIYE-DONUK-TAMAMLAMA.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [IZLENEBILIRLIK.md](IZLENEBILIRLIK.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [KABUL-MATRISI.md](KABUL-MATRISI.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [KARAR-KAYDI.md](../modules/KARAR-KAYDI.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [PDD-ESLESTIRME.md](PDD-ESLESTIRME.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [PDD-ORNEK-INCELEMESI.md](PDD-ORNEK-INCELEMESI.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [README.md](../README.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [SARTLARA-UYGUNLUK.md](SARTLARA-UYGUNLUK.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [dogrulama/DEV-001.md](../dogrulama/DEV-001.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [dogrulama/DEV-002.md](../dogrulama/DEV-002.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [dogrulama/DEV-003.md](../dogrulama/DEV-003.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [dogrulama/DEV-004.md](../dogrulama/DEV-004.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [dogrulama/DEV-005.md](../dogrulama/DEV-005.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [dogrulama/DEV-006.md](../dogrulama/DEV-006.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [dogrulama/DEV-007.md](../dogrulama/DEV-007.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [dogrulama/DEV-008.md](../dogrulama/DEV-008.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [dogrulama/DEV-009.md](../dogrulama/DEV-009.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [dogrulama/DEV-011.md](../dogrulama/DEV-011.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [dogrulama/DEV-012.md](../dogrulama/DEV-012.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [dogrulama/DEV-013.md](../dogrulama/DEV-013.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [dogrulama/DEV-014.md](../dogrulama/DEV-014.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [dogrulama/DEV-015.md](../dogrulama/DEV-015.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [dogrulama/DEV-016.md](../dogrulama/DEV-016.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [dogrulama/DEV-017.md](../dogrulama/DEV-017.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [dogrulama/DEV-018.md](../dogrulama/DEV-018.md) | Bu ayrıntılı denetimin görev/sonuç kaydı |
| [dogrulama/EV-DAVET-MANUEL-TESTLER.md](../dogrulama/EV-DAVET-MANUEL-TESTLER.md) | Manuel bildirim/test listesi; yeni senaryolar passed sayılmadı |
| [dogrulama/HESAP-MANUEL-SONUCLAR.md](../dogrulama/HESAP-MANUEL-SONUCLAR.md) | Manuel bildirim/test listesi; yeni senaryolar passed sayılmadı |
| [dogrulama/MANUEL-KISISEL-KABUL.md](../dogrulama/MANUEL-KISISEL-KABUL.md) | Manuel bildirim/test listesi; yeni senaryolar passed sayılmadı |
| [modules/alisveris.md](../modules/alisveris.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [modules/ev-davet-referansi.md](yardimci-referanslar/ev-davet-referansi.md) | Salt okunur Swift kaynak eki; Flutter kanıtı diye sayılmaz |
| [modules/ev-davet.md](../modules/ev-davet.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [modules/gorevler.md](../modules/gorevler.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [modules/hatirlatma-referansi.md](yardimci-referanslar/hatirlatma-referansi.md) | Salt okunur Swift kaynak eki; Flutter kanıtı diye sayılmaz |
| [modules/hesap.md](../modules/hesap.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [modules/kalicilik.md](../modules/kalicilik.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [modules/ortak-veri-referansi.md](yardimci-referanslar/ortak-veri-referansi.md) | Salt okunur Swift kaynak eki; Flutter kanıtı diye sayılmaz |
| [modules/uygulama-baslangici.md](../modules/uygulama-baslangici.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [prompts/DEV-001-flutter-ilk-aktarim.md](../prompts/kayitlar/DEV-001-flutter-ilk-aktarim.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-002-swift-arayuz-uyumu.md](../prompts/kayitlar/DEV-002-swift-arayuz-uyumu.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-003-gorev-uyari-akisi.md](../prompts/kayitlar/DEV-003-gorev-uyari-akisi.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-004-canli-swift-karsilastirma.md](../prompts/kayitlar/DEV-004-canli-swift-karsilastirma.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-005-kayit-islem-menusu.md](../prompts/kayitlar/DEV-005-kayit-islem-menusu.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-006-firebase-ios-yapilandirma.md](../prompts/kayitlar/DEV-006-firebase-ios-yapilandirma.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-007-flutterfire-kurulum.md](../prompts/kayitlar/DEV-007-flutterfire-kurulum.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-008-firebase-baslangic.md](../prompts/kayitlar/DEV-008-firebase-baslangic.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-009-hesap-aktarimi.md](../prompts/kayitlar/DEV-009-hesap-aktarimi.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-010-hesap-eposta-markasi.md](../prompts/kayitlar/DEV-010-hesap-eposta-markasi.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-011-ogretmen-pdd-uyarlamasi.md](../prompts/kayitlar/DEV-011-ogretmen-pdd-uyarlamasi.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-012-geriye-donuk-belgeleri-tamamlama.md](../prompts/kayitlar/DEV-012-geriye-donuk-belgeleri-tamamlama.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-013-flutter-pdd-tam-denetim.md](../prompts/kayitlar/DEV-013-flutter-pdd-tam-denetim.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-014-ev-davet-aktarimi.md](../prompts/kayitlar/DEV-014-ev-davet-aktarimi.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-015-firestore-frankfurt-yayini.md](../prompts/kayitlar/DEV-015-firestore-frankfurt-yayini.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-016-ev-yonetimi-duzeltmeleri.md](../prompts/kayitlar/DEV-016-ev-yonetimi-duzeltmeleri.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-017-uye-satiri-ve-ayrilma.md](../prompts/kayitlar/DEV-017-uye-satiri-ve-ayrilma.md) | Tarihsel gerçek görev/sonuç; byte-identical korundu |
| [prompts/DEV-018-detayli-sart-ve-pdd-denetimi.md](../prompts/kayitlar/DEV-018-detayli-sart-ve-pdd-denetimi.md) | Bu ayrıntılı denetimin görev/sonuç kaydı |
| [prompts/README.md](../prompts/kayitlar/DIZIN-onceki.md) | Güncel durum/bağlantı/kanıt karşılaştırıldı; gerekli çelişkiler giderildi |
| [prompts/SABLON.md](../prompts/kayitlar/SABLON.md) | Şablon; gerçekleşmiş iş/test sayılmaz |
| [prompts/kumeler/00-flutter-proje-baslangici.md](../prompts/00-flutter-proje-baslangici.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/01-mimari.md](../prompts/01-mimari.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/02-gorev-domain.md](../prompts/02-gorev-domain.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/03-yerel-veri.md](../prompts/03-yerel-veri.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/04-gorev-arayuzu.md](../prompts/04-gorev-arayuzu.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/05-alisveris.md](../prompts/05-alisveris.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/06-gorsel-uyum.md](../prompts/06-gorsel-uyum.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/07-firebase-ortami.md](../prompts/07-firebase-ortami.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/08-hesap.md](../prompts/08-hesap.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/09-ev-backend.md](../prompts/09-ev-backend.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/10-test-kalite.md](../prompts/10-test-kalite.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/11-eposta-markasi.md](../prompts/11-eposta-markasi.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/12-swift-ev-davet.md](../prompts/12-swift-ev-davet.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/13-swift-ortak-veri.md](../prompts/13-swift-ortak-veri.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/14-swift-hatirlatma.md](../prompts/14-swift-hatirlatma.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/15-ev-davet-flutter.md](../prompts/15-ev-davet-flutter.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/16-ev-yonetimi-ve-yenileme.md](../prompts/16-ev-yonetimi-ve-yenileme.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/README.md](../prompts/kayitlar/KUME-DIZINI-onceki.md) | P/AC/amaç/bağlam/kapsam/çıktı ve sürüm denetlendi |
| [prompts/kumeler/SABLON.md](../prompts/SABLON.md) | Şablon; gerçekleşmiş iş/test sayılmaz |

[Gerçek denetim kaydı](../dogrulama/DEV-018.md) · [Kabul matrisi](KABUL-MATRISI.md) · [Kod/test izi](PDD-ESLESTIRME.md) · [Teslim rehberi](../../TESLIM-REHBERI.md). Kalan işler burada açık olduğu için mevcut geliştirme belgesi eksikmiş veya bütün ders şartları bitmiş gibi anlatılmaz.

## Son bütünlük sonucu

1077 yerel bağlantı ve 152 satır bağlantısı hatasız; kod çitleri kapalı. 85 docs, 39 lib, 84 gerçek test, 17 küme/58 benzersiz prompt/93 benzersiz AC doğrulandı. Eşleştirmesiz kaynak/test/AC veya belirlenen yasak import deseni yok. 118 korumalı kaynak/config/test/eski DEV/README dosyası değişmedi; özgün 71 gereksinim satırı (12 UR/51 K/8 DR) bire bir aynı. Bu sonuç final 15+15/merkezi veri/Git/manual kabul eksiklerini kapatmaz.

## DEV-019 — denetim sonrası sınırlı genişleme

21 Aralık: EV-17 ortak alışveriş koddan önceki beş prompt/altı AC ile eklendi. Güncel 18 küme/63 prompt/99 AC, 42 yerel lib dosyası (41 teslim kaynağı)/93 Flutter testi. Ortak alışveriş beşinci anlamlı online belge yolu; `_state` ek iş varlığı olarak sayılmaz. Evimiz modu mevcut ekrandır; bağımsız 15 ekran sayısını artırmış gösterilmez. Nihai 15+15, ortak görev/finans/üstlenen kişi/Git teslimi açık kalır. Gerçek yeni manuel kabul ve platform/yayın kanıtının sınırları [DEV-019](../dogrulama/DEV-019.md) içindedir. Eski rapor sonuçları kendi tarihlerinin durumudur.


## DEV-020 adım kontrolü

Hocanın gerçek online CRUD, backend yetki, PDD ve test şartlarına katkı: altıncı anlamlı online yol tasks, mevcut TaskPage/editor'de işlevsel Evimiz modu. Bunlar ekran sayısını yapay artırmaz; 15+15 halen tamam değil. Koddan önce EV-18 ve gerçek DEV metni hazırlandı; yeni 7 AC ile toplam 106. 47 yerel lib/46 teslim kaynağı, 19 küme/68 prompt. [DEV-020](../dogrulama/DEV-020.md) otomatik/native kanıt; yeni manuel kabul ayrı bekler. Git/final teslim, finans ve ileri görev kapsamı açık. Bu değerlendirme öğretmen kabulü veya bütün ödev tamamlandı beyanı değildir.


## DEV-021 adım şart kontrolü

Hocanın gerçek backend CRUD/yetki ve PDD şartları çerçevesinde mevcut görev modülüne actor ayrımı eklendi; koddan önce EV-19, beş küçük prompt/yedi AC, gerçek DEV metni ve kaynak/test eşleştirmesi hazırlandı. Yeni alanlar/seçici mevcut yapının uzantısıdır; veri yapısı/ekran sayısı şişirilmedi (online şema yolu 6). Güncel 20 küme/73 prompt/113 AC; otomatik/native sonuç [DEV-021](../dogrulama/DEV-021.md), yeni manuel kabul bekler. 15 anlamlı yapı/15 çalışan ekran ve final Git teslimi tamamlanmış sayılmaz.

## DEV-022 adım şart/PDD kontrolü
Mevcut offline hata, hocanın test/izlenebilirlik ve katman ayrımı şartlarıyla ele alındı: koddan önce EV-20 v1.0, dört küçük prompt/altı AC; kaynak-test eşleştirmesi ve [gerçek sonuç](../dogrulama/DEV-022.md) ayrı. Güncel 21 küme/77 prompt/119 AC, 50 yerel lib/49 teslim kaynağı. Yeni bağımsız ekran veya online yapı yok (6 yol korunur). Fiziksel ağla manuel 9 kabulü bekliyor; 15+15/Git/final kapsam kapanmış sayılmaz. Bu yalnız değişen kapsamın kontrolüdür, tam öğretmen kabulü garantisi değildir.

## DEV-023 — ortak tekrar güncellemesi
Hocanın çalışan backend CRUD/atomiklik/katman/PDD şartlarına yönelik ortak tekrar koddan önce dört küçük prompt/yedi AC ile eklendi. Güncel 22/81/126; 50/49 lib ve altı online yol korunur. Yeni alanlar ekran/koleksiyon sayısını şişirmez. 130 Flutter/259 demo ve native build kanıtı var; canlı yayın açık onayla tamamlandı ve yeni manuel kabul ayrı bekler. Bu değişen kapsamın denetimidir; tüm final şartları karşılandı denmez. [Gerçek durum](../dogrulama/DEV-023.md).

## DEV-024 — otomatik bağlantı
UR-12/DR-06 otomatik toparlanma değişikliği koddan önce üç küçük prompt/beş AC ile ele alındı; kaynak/test zinciri ve gerçek sonuç kaydedilir. Toplam 23/84/131, 50/49 lib ve altı online yol aynı. Yeni otomatik gerçek ağ kabulü ve önceki yarış bekleyenleri ayrı; 15+15/final tamamlandı denmez. [Gerçek sonuç](../dogrulama/DEV-024.md).

## DEV-025 — dönüşümlü görev
Dönüşümlü görev koddan önce EV-23 dört küçük prompt/yedi AC ile, mevcut Swift saf kuralı referans alınarak uygulandı. Test kapsamı kullanıcı tercihiyle hedefli tutuldu, ortak header etkisi için alışveriş kontrolü eklendi. 24/88/138; 51/50 lib, altı online yol aynı. Canlı yayın onayı/manuel kabul ve 15+15/final teslim açık. [Gerçek sonuç](../dogrulama/DEV-025.md).


DEV-025 son durum: açık kullanıcı onayıyla yalnız Flutter rules yayını ve silmeden normal iOS güncellemesi tamamlandı; 7 kişisel JSON hash değeri aynı. Yeni manuel kabul bekliyor; önceki hedefli kontroller yeniden çalıştırılmadı. [Yayın kanıtı](../dogrulama/DEV-025.md).

## DEV-026 — ayrılan üye uyarısı
Koddan önce üç küçük prompt/beş AC ile domain/UI sınırı ve explicit düzenleme politikası kaydedildi. 25/91/143; kaynak/online yol/ekran sayısı artırılmadı. Hedefli kontrol riskle sınırlı tutuldu; yeni backend yayını yok. Yeni manuel kabul ve final 15+15/Git teslimi ayrı açık. [Gerçek sonuç](../dogrulama/DEV-026.md).

## DEV-027 — hesap ad soyad
Yeni kullanıcı isteği K-01-05 için koddan önce üç küçük prompt/beş AC ve hedefli 30 hesap/UID kontrolü kaydedildi. 26/94/148; 52/51 lib, altı online yol aynı. Profil alanı/modal 15+15 sayısını şişirmez. 12 UR/52 K/8 DR (özgün 51 + yeni kullanıcı koşulu); final şartlar/manuel kabul ayrı açık. [Gerçek sonuç](../dogrulama/DEV-027.md).

## DEV-028 — alışveriş üstlenme
EV-26 koddan önce üç küçük prompt/beş AC; hedefli test kapsamı alışverişe sınırlandı. 27/97/153, 53/52 lib, altı online yol aynı. Kaynak/test/yayın/manual zinciri kaydedildi; 15+15/final Git/diğer modüller açık. [Gerçek sonuç](../dogrulama/DEV-028.md).

## DEV-029 — K-05-05 toplu görev düzeltme
Yeni kullanıcı koşulu için domain planı→VM scope/üyelik/stale kontrolü→mevcut revision/batch ile tek save uygulanır. Önizleme/Uygula açıktır; geçmiş/kişisel/sağlam görevler silinmez/değişmez. Sıra filtrelenir, yetersiz sıra kapanır ve ayrılan sorumlu güncel kişiye atanır. Hedefli kanıt ve yeni manuel kabul ayrıdır; rules/şema/rol ve altı online yol aynı, 15+15/final açık. [Güncel sözleşme ve sonuç](../dogrulama/DEV-029.md).


## DEV-030 — Sınırlı adım denetimi
UR-10 yerel iOS ilk dilimi, küçük prompt/AC koddan önce ve MVVM+Repository korunarak uygulandı. [Hedefli kanıt ve açık OS kabulü](../dogrulama/DEV-030.md). Güncel 29/103/165; yeni online yol veya şişirilmiş ekran sayımı yok. Önceki final 15+15/Git açıkları kapanmadı.


## DEV-031 — Sınırlı finans adımı kontrolü
K-07-01/02 hesaplama alt kapsamı, kullanıcı onaylı AK-08 kuruş sırası, koddan önce EV-29 ve [28 hedefli kontrol](../dogrulama/DEV-031.md). 30/106/171. Kalıcı gider/borç yok; para sınıfları koleksiyon sayılmaz. Yeni hesaplama sayfası çalışır, bütün finans veya final 15+15/Git şartları tamamlanmadı.


## DEV-032 — Sınırlı gezinme kontrolü
Kullanıcı referans talebi, koddan önce EV-30, [11 hedefli kontrol](../dogrulama/DEV-032.md) ve gerçek/plan ayrımı korundu. 31/108/175; yeni online veri/yetki yok, finans veya final 15+15/Git tamamlanmadı.


## DEV-033 — Finans adımı şart/PDD denetimi
Öğretmen PDD yöntemi ve MVVM+Repository korundu: EV-31 v1.0 koddan, kullanıcı kararlarını alan v1.1 ve atomik proof tasarımı v1.2 ilgili değişiklikten önce. UR-07/08 ve ilgili UR-10/11/12 → 6 prompt/12 AC → kaynak/rules → gerçek domain/VM/widget/demo/native kanıtı [DEV-033](../dogrulama/DEV-033.md) ve [eşleştirme](PDD-ESLESTIRME.md) içinde. AC-31.10/UR-09 fiş kullanıcı kararıyla ertelendi, geçti sayılmaz. 32 küme/114 prompt/187 AC. Yedi anlamlı online şema yolu ve 11 muhafazakâr görünüm türü; metadata/ödeme gömülü sözlüğü/confirmation ekran sayısını doldurmaz. Final 15+15, kalan merkezi/ürün arşiv/devir/fiş ve Git/teslim gereklilikleri hâlâ açık; bu adımın uygunluğu final not/öğretmen kabul garantisi değildir.

## DEV-034 — Plan güncellemesinin sınırlı şart kontrolü
DR-02/03 için bağımsız iş gerekçesi, gerçek backend/navigasyon ve dürüst sayım kapıları [KALAN-PLAN](KALAN-PLAN.md) ile güncellendi. Gerçek 7/11 değişmedi; hedef 15/15 henüz gerçekleşmedi. EV-32 v1.0 plan belgelerinden önce 3 prompt/4 AC ile hazırlandı; [gerçek belge denetimi](../dogrulama/DEV-034.md). Gelecek her modülde ayrıntılı küçük PDD, kaynak/test izi ve riske uygun kontrol zorunlu. Kart/Blaze veya yeni yayın yok; fiş ertelemesi final şarttan silinmedi. Bu tur yeni uygulama testi yapılmadı ve DEV-033 kanıtı yeni bir koşu sayılmadı.

## DEV-035 — Hata görünürlüğü kontrolü
UR-11/DR-06/07/08, koddan önce EV-33 ve MVVM hata/sunum ayrımı; [7 hedefli + 28 mevcut ev testi, native ve veri koruma](../dogrulama/DEV-035.md). Backend/para kuralı aynı; tam uygulama/rules paketi gereksiz tekrarlanmadı. 34/120/195; gerçek 7/11, final 15+15 açık. Alarm açıklaması ve iki cihaz kabulü bekler.

## DEV-036 — Faz 1 şart/PDD kontrolü
Koddan önce EV-34 v1.0; değerlendirme bütçesi çözümü v1.1 ilgili koddan önce. UR-04/05/12/DR-02…08 → 6 prompt/10 AC → gerçek kaynak/rules → [121 benzersiz hedefli Flutter, 396 demo, native/yayın/veri kanıtı](../dogrulama/DEV-036.md). 35 küme/126 prompt/205 AC. D08 ve E12 gerçek uygulandı: **8 yapı/12 ekran**, marker/liste varyantı sayılmadı. Yeni kullanıcı manuel kabulü bekler; final 15+15/Git/fiş ve diğer modüller açık.

## DEV-037 — hedefli düzeltme denetimi
Koddan önce EV-35 (3 prompt/4 AC), gerçek save/backend birleşik test boşluğu kapatıldı; 21 hedefli Flutter/396 backend ve rules yayını [sonuçta](../dogrulama/DEV-037.md). 36/129/209; 8/12. Yetki/finans/history şartları korunur. Canlı manuel tekrar ve kaybolma nedeni açık; modül/final kabulü tamam değil.

## DEV-038 — Faz 2 hedefli şart kontrolü
UR-10/K-10-01…05 → EV-36 v1.1 → domain/VM/repository/atomik kaynak/rules/UI → [hedefli gerçek test/native/yayın kanıtı](../dogrulama/DEV-038.md). Koddan önce altı küçük prompt/on iki AC; PDD 37/135/221 ve 12 UR/56 K/8 DR. Gerçek 10 online yapı/13 ekran; 15+15, fiş/sonraki modüller/final Git teslimi tamam değildir. Yerel alarm/push ayrımı ve ücretsiz ortam sınırı korunur. Manuel kabul ve önceki kaybolma nedeni açık; öğretmen kabulü/not garantisi verilmez.

DEV-039: Kullanıcı kabulünden sonra yalnız hesap/zil UI hiyerarşisi düzeltildi. Koddan önce EV-37 (3 prompt/5 AC); 36 hedefli hesap/UI/alarm kontrolü, analiz ve imzalı veri koruyan native [tek kanıtta](../dogrulama/DEV-039.md). 38/138/226; 12 UR/56 K/8 DR ve gerçek 10/13 aynı. Tam proje denetimi/backend yayını yapılmadı, final şartlar açık.

## DEV-040 — Bu modülün şart/PDD kontrolü
Öğretmen yöntemi → UR-11/K-11-02/DR-02/03/04/07/08 → koddan önce EV-38 (6 prompt/12 AC, v1.1 ayrıntı) → MVVM/Repository/domain + gerçek D11/E14 → [test/yayın/native/veri/belge kanıtı](../dogrulama/DEV-040.md). HTML yardımcı devir referansı; mevcut finans/üyelik kararları korunur. **39 küme/144 prompt/238 AC; 12 UR/56 K/8 DR; gerçek 11 yapı/14 ekran**. Bu modül otomatik testli, gerçek hesap manuel kabulü bekler. 15+15, arşiv/finans geçişi/fiş ve final Git/rapor/sunum şartları henüz tamam değil; öğretmen kabulü/not garantisi değildir.

**DEV-040 manuel sonuç güncellemesi:** Kullanıcı bildirimi: manuel paketin 1–8 adımları geçti; iki cihazda eşzamanlı kabul/iptal testi bekliyor. Bu bildirim asistanın yeni cihaz testi değildir. Otomatik yarış testlerinin sonucu değişmedi. Sonraki modül başlatılmadı.

## DEV-041 — Şart/PDD kontrolü
Öğretmen şartları/Flutter PDD → UR-07/08/10/11/DR → koddan önce EV-39 yedi prompt/on sekiz AC → MVVM/Repository/domain, gerçek canonical D13/D14/D15 → [kaynak-test izi](PDD-ESLESTIRME.md) → [gerçek kanıt](../dogrulama/DEV-041.md) ve [tek manuel kabul](../dogrulama/FINANS-V2-MANUEL-TESTLER.md). HTML yardımcı, para/taraf/kuruş/ayrılma kararları korundu. **40/151/256; 12 UR/56 K/8 DR; gerçek 14 yapı/14 ekran**. 15+15 henüz değil; ev arşivi/fiş/koşullu iki cihaz/gerçek OS/final Git rapor sunum şartları açık. Bu modülün kontrolü öğretmen kabulü/not garantisi değildir; önceki kaybolma bulgusu ayrıca açık kalır.

GitHub ara sürümü 645e6be kullanıcı onayıyla daha önce gönderildi. DEV-041 yeni değişiklikleri için otomatik commit/push yapılmadı; modül sonu hatırlatma ayrı, nihai Git/rapor/sunum kabulü henüz değil.

DEV-042: Koddan önce EV-40 dört prompt/beş AC; mevcut UR-07/08/10 UI düzeni, para/rol/backend/OS sınırları aynı. [54 hedefli UI testi ve native/veri kanıtı](../dogrulama/DEV-042.md). 41/155/261; 14/14, final 15/15 değil. İki cihaz/OS kabulü açık.

DEV-043: UR-11/K-11-04/DR→koddan önce EV-41 5P/10AC→domain/Repository/VM/E15+immutable D12→[gerçek test/envanter ve açık onaylı yayın](../dogrulama/DEV-043.md). 15/15 teknik koşulu gerçek kaynak/ekran ve açık onaylı canlı rules yayınıyla sağlandı; manuel kabul bekler, tam proje/final kabulü iddia edilmez. Fiş, eski iki cihaz/OS ve açık eski kaybolma nedeni ayrıca korunur.

DEV-044: Kullanıcı genel görsel iyileştirmeyi açıkça istedi. Öğretmen → UR/DR-06/07/08 → koddan önce EV-42 → yalnız sunum/gezinme → [gerçek kontrol](../dogrulama/DEV-044.md). 43 küme/165 prompt/281 AC;12 UR/56 K/8 DR ve gerçek15/15 aynı. Arşiv manuel kullanıcı kabulü ve9261e42 gönderimi geçti; yeni UI görsel kabulü bekler. Fiş/iki cihaz/gerçek OS/DEV-037/final teslim açıkları ayrıca korunur.

DEV-045: Kullanıcının Evim/Hesabım geri bildirimi → UR-01/02/03/10/11,DR-05/06/07/08 → koddan önce EV-43(3P/6AC) → UI alt gezinme/hesap grupları → [gerçek53 test/native/veri koruma](../dogrulama/DEV-045.md).44/168/287;15/15 aynı, yardımcı sayfalarla sayım artırılmadı. Yeni görsel kullanıcı kabulü ve final şartlar bekler.

DEV-046: Kullanıcı filtre/ayrıntı görsel geri bildirimi → UR-04/05/07/08,DR-05/06/07/08 → koddan önce EV-44(4P/8AC) → sunum → [56/56 ve analiz/native/veri kanıtı](../dogrulama/DEV-046.md).45/172/295;15/15 aynı. Görsel kabul ve önceki final açıkları ayrıdır.


## DEV-047 — Gider fişi
Öğretmenin yöntemine göre küçük prompt/AC koddan önce; Flutter/MVVM/Repository, DR yetki/veri koruma ve [gerçek kanıt zinciri](../dogrulama/DEV-047.md) tamamlandı.46 küme/176 prompt/305 AC. Uygulanan16/15, D16 canlı kurulum tamamlandı, manuel kabul bekler. Bu kontrol öğretmen final kabulü değildir; fiş manuel kabulü ve önceki koşullu açıklar sürer.


## DEV-048 — Fiş görünürlüğü
Koddan önce EV-46 4 küçük prompt/8AC;47 küme/180P/313AC. [Kaynak→gerçek test/native/canlı zinciri](../dogrulama/DEV-048.md) güncel;16 anlamlı yapı/15 ekran aynı. UI referansı ders şartı yerine geçmez. Yeni görsel/akış kabulü bekler; öğretmen final kabulü/not garantisi ve eski iki cihaz/OS kabulleri bu adımla tamamlandı sayılmaz.


## DEV-049 — Masraf belgesi ve inceleme
Koddan önce EV-47 4 küçük prompt/10AC;48 küme/184P/323AC. [Kaynak→gerçek test/native/canlı zinciri](../dogrulama/DEV-049.md) güncel.16 anlamlı yapı/15 ekran aynı; PDF platform-view veya alias yeni veri/ekran sayılmaz. iOS parser/derleme kanıtı, gerçek telefon PDF/gesture kabulünü ikame etmez; final öğretmen kabulü/not garantisi yok.


## DEV-050 — Belge kaldırma görünümü
UR-09/K09-03, DR-06/07/08 → koddan önce EV-48 2P/4AC ve [gerçek hedefli kanıt](../dogrulama/DEV-050.md).49/186/327;16/15 aynı. Görsel kabul ve önceki PDF/cihaz/final kabulleri ayrı bekler.

DEV-050 v1.1 / AC48.5: köşeli kaldır menüsü yuvarlatıldı; mevcut2 hedefli kontrol geçti.49/186/328;16/15 aynı. [Kanıt](../dogrulama/DEV-050.md).

## DEV-051 şart/PDD kontrolü
Küçük2P/5AC koddan önce; dar VM düzeltmesi, katman/yetki/şema ve16/15 korunur.50/188/333;60 hedefli test. [Kanıt ve kullanıcı tekrar kapısı](../dogrulama/DEV-051.md). Final ders kabulü değildir.
