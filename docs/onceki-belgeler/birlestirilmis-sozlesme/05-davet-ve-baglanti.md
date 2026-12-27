# FL-05 — Davet ve katılma akışı

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Tek kullanımlık daveti önizleme, açık kabul ve yönetici geçmişiyle güvenli çalıştır.

## Bağlam
Gereksinim:UR-02/03/11/12. Önkoşul:FL-00…04. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

D04 invitations/{token}: householdID, householdName, createdBy String, createdAt/expiresAt Timestamp, status active/accepted/revoked; optional ownerEpoch String varsayılan boş, usedBy String ve usedAt Timestamp yalnız kabulde. Token kriptografik rastgele32 baytın64 küçük hex gösterimi, en fazla7 günlük; normal client7gün−1dk oluşturabilir. Link yalnız evortak://invite/<64 küçük hex>; input trim, yüzde kodlama/userInfo/port/query/fragment/ek path reddi. Link loglanmaz.
Preview daveti tüketmez; geçerli ev adı/durumunu gösterir. Kabul aktif verified evsiz kullanıcıda davet+ev memberIDs+users/current birlikte transaction; current inviteID=token yeni üyelik nesli. Aynı actor zaten aynı kabulü yaptıysa idempotent sonucu oku; farklı ikinci actor kazanamaz. Aktif ev, owner/epoch, server expiry, usedBy/time her seferinde doğrulanır. Eski yönetici dönemindeki aktif davet UI'da Önceki yönetimden—geçersiz; başka owner'a gidip geri dönünce canlanmaz.
Evim→Davetler: owner oluştur/kopyala/native paylaş/iptal; aktif olmayan geçmiş kaldırma yalnız yetkili creator/güncel owner ve bitmiş davet. Aktif token silmek yerine önce iptal gerekir. Evim evsiz alanında yapıştır→önizleme→Kabul et/Vazgeç. Cold/warm app_links initial+stream; pending token yalnız bellek, giriş/doğrulama sonrası önizleme; otomatik katılma yok.

## Sıralı küçük promptlar

### P-FL-05.1 — Saf davet ve parser

```text
Invitation modelleri ve sıkı link parser üret. Ham key paylaşımı yerine yalnız geçerli URI üret; görsel önizleme tarafında yetkisiz eski ev bilgisini açma. Expired/revoked/used/ownerEpoch uyumsuz açıklamasını ayrı tut.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-05 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-05.2 — Atomik repository ve link yaşam döngüsü

```text
Create/revoke/history removal/preview/accept portlarını Firestore transaction ve rules ile bağla; offline kabul başarı/kalıcı üyelik sayılmasın. Erken link, UID değişimi, bağlantı tekrarları ve aynı talebin çift işlenmesinde tek preview/tek kabul. Native clipboard/share yalnız kullanıcı eylemi; iOS URL scheme kaydı yap.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-05 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-05.3 — Davet ekranı ve link navigasyonu

```text
Evim Davetler alt rotası ve evsiz URI yapıştır/önizleme/kabul UI'sını FL-01 stilinde bağla. Owner oluştur-kopyala-paylaş-iptal-geçmiş kaldır; inactive/epoch açıklaması. Cold/warm pending link koordinatörü yalnız giriş/doğrulama sonrası preview açar; kabul açık onaylı, iptal yazmaz.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-05 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-05.4 — Davet ve link testleri

```text
İki hesap aynı token yarışında tek üyelik; expired/revoked/used/epoch/self-role/cross-home/unverified/yarım paket ve offline kabul retlerini test et. Sıkı parser, initial+stream duplicate, UID değişimi, preview tüketmeme ve320px form iptali ayrı testler olsun.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-05 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-05.1:** Preview ardından token hâlâ aktif; açık kabulde en fazla bir yeni üye oluşur.
- **AC-FL-05.2:** Parametre/fragment/yüzde kodu/yanlış token URI'leri backend çağırmadan reddedilir.
- **AC-FL-05.3:** Kullanılmış veya geçmiş yönetim daveti yeniden canlanmaz; role göre düğme gizleme backend izni yerine geçmez.
- **AC-FL-05.4:** Login sonrası yalnız önizleme açılır; Vazgeç üyelik yazmaz, offline kabul başarı göstermez.

## Çıktılar
- `lib/features/household/domain/household.dart`
- `lib/features/household/data/firestore_invitation_repository.dart`
- `lib/app/invitation_inbox.dart`
- `lib/features/household/presentation/invitation_list.dart`
- `firebase/firestore.rules`
- `test/household_domain_test.dart`
- `test/household_management_test.dart`
- `tool/check_household_rules.py`

## Kapsam dışı
Üretim davet tokenı/test hesabı kullanmak; otomatik kabul; çok kişiye açık üyelik bağlantısı.
