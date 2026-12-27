# EvOrtak — Authentication ve Authorization

> Güncel teslim eki · Bu belgedeki yönlendirme ve açıklamalar sonradan düzenlendi. Özgün geliştirme girdileri [DEV dizininde](../prompts/kayitlar/README.md) korunur.

## Oturum
Firebase Email/Password kayıt/giriş/çıkış, e-posta doğrulama/yenileme, sıfırlama ve profil adı. E-posta trim, parola aynen; kayıt min6 grapheme/tekrar eşit; giriş yanlış parola ile altyapı/imza hatasını karıştırmaz. Sıfırlama yanıtı hesap varlığını açığa çıkarmayan geneldir. Auth stream hatasında korunmuş modelleri başka hesaba göstermeden durum açıklanır. Doğrulanmamış kullanıcı kişisel alana devam edebilir; ortak mutasyon backend'de de reddedilir.

## Güncel kullanım / okuma eki · Okuma ve geçiş sınırları

- **D01** · [Ev get](../../firebase/firestore.rules#L704) doğrulanmış kullanıcıda hem current ev kimliğini hem memberIDs kaydını arar. Kapanış işareti bu eşleşme sürerken okunabilir, böylece eski üyelik temizlenebilir. Bu okuma ortak yazma yetkisi vermez. Eşleşen arşiv hakkı ayrı okuma yoludur.
- **D04** · Uygulama önizlemeyi evsiz hesap akışında sunar. [Tekil get](../../firebase/firestore.rules#L1023) evsizliği aramaz. Doğrulanmış kullanıcı aktif, süresi dolmamış, açık eve ve geçerli yönetim dönemine ait daveti okuyabilir. Doğrulanmış oluşturan veya kullanan kişi de kendi kaydını okuyabilir. Liste yalnız oluşturana açıktır. [Kabul](../../firebase/firestore.rules#L1046) üyelik ve ev değişiklikleriyle birlikte doğrulanır.
- **D10** · [Alıcı güncellemesi](../../firebase/firestore.rules#L184) yalnız readAt ve hiddenAt alanlarına dokunabilir. readAt mevcut değerini korur veya bir kez null’dan sunucu istek zamanına geçer. hiddenAt aynı kalabilir, null ile geri gösterilebilir veya istek zamanına ayarlanabilir. Kaynak ve aktör değişmez.
- **D12** · [Arşiv hakkı](../../firebase/firestore.rules#L69) yoksa doğrulanmış kullanıcı o kimlikte belgenin bulunmadığını get ile öğrenebilir. Var olan kaydı okumak ve listelemek için authorizedReaderUID eşleşmelidir. Kaynak veride ayrıca kapatan kişi ve kapanış zamanı doğrulanır.
- **D16** · [Storage](../../firebase/storage.rules#L5) etkin üyelik için doğrulanmış kimliği, memberIDs içinde UID’yi ve deletedAt anahtarının yokluğunu denetler. [Firestore member](../../firebase/firestore.rules#L118) ayrıca users/{uid}/membership/current belgesinde aynı evi arar. Arşiv istisnası yalnız okuma içindir. Yüklemede pending, silmede deleting ve her ikisinde aynı oluşturan ile uploadID gerekir.

## Yetki matrisi

| Kaynak/işlem | Üye | Yönetici | Ek koşul |
|---|---|---|---|
| Kendi kişisel görev/ürün | Kendi UID alanı | Kendi UID alanı | Başkasının alanına erişim yok |
| Ev/üyeler okuma | Aktif kendi evi | Aynı | Verified ve current eşleşmesi |
| Ev adı/davet oluşturma/iptal/üye çıkarma | Hayır | Evet | Aktif ev, owner; finans ve atomiklik kapıları |
| Kendi ev görünen adı | Evet | Evet | Yalnız kendi members/{uid} |
| Davet önizleme ve kabul (uygulama) | Doğrulanmış evsiz hesap | Aynı | Önizleme tüketmez. Kabulde açık onay ve atomik üyelik gerekir. |
| Ortak görev/ürün CRUD/tamamlama | Evet | Evet | Aktif ev; revision ve domain kuralları |
| Claim bırakma | Kendi claim'i | Kendi claim'i | Başkasının claim'i zorla alınamaz |
| Gider oluşturma/okuma | Evet | Evet | Aktif ev, payer/katılımcı doğrulaması |
| Gider edit/iptal | Yalnız creator | Yalnız creator | Ödeme/rezerv/düzeltme engeli; owner istisnası yok |
| Kuruma ödendi | Yalnız payer | Yalnız payer | Revizyon ve geçerli kişiler |
| Ödeme bildir/geri çek | Yalnız debtor | Yalnız debtor | Pending rezerv; kalan sınırı |
| Ödeme onay/ret | Yalnız creditor | Yalnız creditor | Aynı pending kayıt/revision |
| Düzeltme isteği | Ödemenin iki tarafından biri | Aynı | Approved ödeme; tek pending talep |
| Düzeltme kararı | Yalnız counterparty | Aynı | Requester kendini onaylayamaz |
| Şablon edit/durdur | Yalnız creator | Yalnız creator | Eski dönemleri değiştirmez |
| Belge ekle/kaldır | Yalnız creator | Yalnız creator | Verified aktif üyelik, intent, quota |
| Belge oku | Verified aktif üye | Aynı | Gerçek arşiv hakkı da tekil okuma verir |
| Inbox/tercih read ve metadata update | Yalnız hesap sahibi | Aynı | Olay içeriği immutable, kaynak olayı atomik |
| Devir teklif/iptal | Hayır | Owner sender | Tek pending; hedef başka aktif üye |
| Devir kabul/ret | Yalnız hedef | Yalnız hedef | Aynı üyelik nesli; kabul role/epoch atomik |
| Evden ayrıl | Kendi üyeliği | Başkaları varken önce devir | Hedef finans count0 |
| Son üye arşivle | Son owner | Son owner | Tek üye, bütün count0, açık onay |
| Arşiv oku | Yalnız authorizedReaderUID | Aynı | Gerçek closed kaynak ile hak eşleşmesi |
| Kapalı evde write | Hayır | Hayır | Arşiv okuma hakkı yazma sağlamaz |

## Backend savunması
Client kendi rolünü/verification bilgisini yazamaz. Firestore rules auth.token.email_verified, current üyelik, ownerID, alan/tür/enum, immutable alanlar ve eski/yeni state bağını denetler. Doğrudan REST/SDK isteğinde aynı kontroller uygulanır. Eksik veya bozuk guard 0 sayılamaz. Canonical ödeme, gider projeksiyonu, sayaç/proof ve bildirim aynı transaction bağında doğrulanır. Storage rules metadata yolu/uploadID/MIME/boyut ve aktif üye/arşiv okuyucusunu doğrular; public download URL üretilmez.

## Negatif kabul
Anonim/doğrulanmamış, başka UID/ev, çıkarılmış/ayrılmış üye, sahte owner/actor, yarım batch, eski revision, aşırı rezerv, eski üyelik nesli, eski devir dönemi daveti, arşiv yazısı ve yabancı inbox erişimi doğrudan backend'de reddedilir. Yetki kaybı yalnız buton gizleme veya başarısız form üzerinden kanıtlanmaz. Hassas kullanıcı/finans verisi loga veya örnek fixture'a kopyalanmaz.

## Sonradan eklenen Firestore işlem tablosu

Sütunlar sırasıyla get, list, create, update ve delete işlemlerini gösterir. Üye aktif evde doğrulanmış kullanıcıdır. Arşiv yalnız kapanış zamanı ve okuyucu kimliği eşleşen kaynakları kapsar. Satırdaki bağlantı kuralın başlangıcına gider. Alan, işlem ve atomik paket koşulları birlikte uygulanır.

| Yapı | Tekil oku | Listele | Oluştur | Güncelle | Sil |
|---|---|---|---|---|---|
| [D01 Ev](../../firebase/firestore.rules#L704) | Doğrulanmış current + memberIDs, kapanış işareti dahil veya arşiv hakkı | Yok | Kurucu ve üyelik birlikte | Katılma, ad, üyelik, devir veya kapanış | Fiziksel silme yok |
| [D02 Güncel üyelik](../../firebase/firestore.rules#L679) | Kendi UID veya doğrulanmış ev yöneticisi | Yok | Kuruluş veya geçerli kabul | Yok | Kapanış temizliği, çıkarma veya ayrılma |
| [D03 Üye adı](../../firebase/firestore.rules#L754) | Üye veya arşiv | Aynı ev | Kendi adı | Kendi adı | Üyelik çıkışıyla bağlantılı |
| [D04 Davet](../../firebase/firestore.rules#L1022) | Geçerli önizleme, oluşturan veya kabul eden | Doğrulanmış oluşturan | Yönetici | İptal veya tekil kabul | Oluşturan hâlâ yönetici olmalı, davet bitmiş olmalı |
| [D05 Görev](../../firebase/firestore.rules#L823) | Üye veya arşiv | Aynı ev | Üye ve revizyon | Aktör, zincir ve revizyon | Bağları koru, durum belgesini silme |
| [D06 Ürün](../../firebase/firestore.rules#L984) | Üye veya arşiv | Aynı ev | Üye ve revizyon | Üstlenme ve revizyon denetimi | Revizyonla, durum belgesi hariç |
| [D07 Gider](../../firebase/firestore.rules#L439) | Finans üyesi veya arşiv | Aynı ev | Geçerli paylar ve aktör | İşleme göre taraf, toplam ve sürüm | Silme yok, iptal geçişi |
| [D08 Gerçekleşme](../../firebase/firestore.rules#L792) | Üye veya arşiv | Aynı ev | Tamamlama ile birlikte | Geri alma ile birlikte | Yok |
| [D09 Tercih](../../firebase/firestore.rules#L190) | Doğrulanmış hesap sahibi | Genel liste yok | Kendi UID, ilk sürüm | Kendi UID, sürüm +1 | Yok |
| [D10 Bildirim](../../firebase/firestore.rules#L181) | Doğrulanmış alıcı | Kendi kutusu | Kaynak olayıyla | Alıcının okuma ve gizleme alanları | Yok |
| [D11 Devir](../../firebase/firestore.rules#L259) | Üye veya arşiv | Aynı ev | Mevcut yönetici | Hedef karar verir, gönderen iptal eder | Yok |
| [D12 Arşiv hakkı](../../firebase/firestore.rules#L68) | Doğrulanmış yetkili okuyucu veya eksik belge kontrolü | Okuyucu UID ile sınırlı | Son yönetici, finans açıkları kapalı | Yok | Yok |
| [D13 Ödeme](../../firebase/firestore.rules#L599) | Finans üyesi veya arşiv | Ev kapsamında | Borçlu veya doğrulanmış geçiş | Taraf ve durum denetimi | Yok |
| [D14 Düzeltme](../../firebase/firestore.rules#L633) | Finans üyesi veya arşiv | Ev kapsamında | Ödeme tarafı veya doğrulanmış geçiş | Karşı tarafın kararı | Yok |
| [D15 Fatura şablonu](../../firebase/firestore.rules#L653) | Finans üyesi veya arşiv | Aynı ev | Üye kendi adına | Oluşturan ve sürüm kontrolü | Yok, durdurma var |
| [D16 Belge bilgisi](../../firebase/firestore.rules#L29) | Üye veya arşiv | Yalnız üye, ready ve 1–500 sınırı | Gideri oluşturan, kota ve pending | Oluşturan, ready veya deleting | Oluşturan, yalnız deleting |

Üyelik belgesini kendi UID ile okumak ortak verilere yazma hakkı vermez. [Ödeme ve düzeltme grup sorguları](../../firebase/firestore.rules#L640) ev kimliği ile finans üyeliğine bağlıdır. Arşiv okuyucusunun tek evdeki erişimini genel grup sorgusuna taşımayın.

### Storage ve Firestore sınırı

[Storage nesnesi](../../firebase/storage.rules#L34) için doğrulanmış aktif üye veya arşiv okuyucusu tekil okuma yapabilir. Listeleme ve üzerine yazma kapalıdır. Oluşturma için açık ev, aynı oluşturan, pending kaydı, uploadID, MIME ve 1–1.048.576 bayt aralığında eşleşen boyut gerekir. Silme için aynı yüklemenin deleting kaydı gerekir. [Kota](../../firebase/firestore.rules#L50) rezervasyonla artar ve silmeyle geri dönmez.

[İstemci](../../lib/features/receipts/data/firebase_receipt_repository.dart#L190) yüklemeyi doğruladıktan sonra ready yazar. Firestore durum geçişi tek başına dosyanın varlığını veya PDF içeriğini ispatlamaz. Yanlış MIME, yarım yükleme, erişim kaybı ve iptal ayrı sınanır. [Belge testleri](../../tool/check_document_rules.py) ve [liste sınırı](../../tool/check_receipt_badge_rules.py) farklı kontrollerdir.
