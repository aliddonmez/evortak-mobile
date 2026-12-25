# EvOrtak — Authentication ve Authorization

## Oturum
Firebase Email/Password kayıt/giriş/çıkış, e-posta doğrulama/yenileme, sıfırlama ve profil adı. E-posta trim, parola aynen; kayıt min6 grapheme/tekrar eşit; giriş yanlış parola ile altyapı/imza hatasını karıştırmaz. Sıfırlama yanıtı hesap varlığını açığa çıkarmayan geneldir. Auth stream hatasında korunmuş modelleri başka hesaba göstermeden durum açıklanır. Doğrulanmamış kullanıcı kişisel alana devam edebilir; ortak mutasyon backend'de de reddedilir.

## Yetki matrisi

| Kaynak/işlem | Üye | Yönetici | Ek koşul |
|---|---|---|---|
| Kendi kişisel görev/ürün | Kendi UID alanı | Kendi UID alanı | Başkasının alanına erişim yok |
| Ev/üyeler okuma | Aktif kendi evi | Aynı | Verified ve current eşleşmesi |
| Ev adı/davet oluşturma/iptal/üye çıkarma | Hayır | Evet | Aktif ev, owner; finans ve atomiklik kapıları |
| Kendi ev görünen adı | Evet | Evet | Yalnız kendi members/{uid} |
| Davet önizleme/kabul | Verified evsiz hesap | Aynı | Token/süre/epoch/tek kullanım; açık onay |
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
