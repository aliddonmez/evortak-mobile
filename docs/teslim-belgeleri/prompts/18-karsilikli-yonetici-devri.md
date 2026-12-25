# FL-18 — Karşılıklı yönetici devri

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Rolü yalnız hedef kabulünde atomik değiştiren ayrı devir ekranı kur.

## Bağlam
Gereksinim:UR-03/11; K-11-02; DR-02/03/05. Önkoşul:FL-04/05/13/17. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

D11 households/{home}/adminTransfers/{uuid} tam10 alan:id, homeID, fromUID, toUID, targetMembershipKey, status, revision, createdAt, decidedAt, decidedBy. id/yeni işlemUUID; membershipKey hedefin current.inviteID'si (kurucuda boş), yeni erişim yetkisi değildir. pending revision1/createdAt server/decidedAt-By null; accepted/rejected/cancelled revision2/decidedAt server/decidedBy gerçek actor. Terminal immutable/delete ret.
Teklif yalnız güncel owner'dan başka aktif üyeye; home.adminTransferId teknikpointer tek pending, talep create+pointer atomik. Kabul yalnız aynı hedef/aynı üyelik nesli: pending→accepted + home.ownerID=target + adminEpoch=requestID + pointer=null aynı transaction. memberIDs/üyelik/profil/finans aynı; eski owner normal üye kalır. Ret yalnız target, iptal yalnız halen owner sender; ikisi pointer temizler, owner/epoch değişmez. Aynı karar istemci idempotent read, yeni mutation değil. Target ayrılıp tekrar katılmışsa üyelik key farklı→eski talep kabul/ret ret; owner iptal edebilir. Ev kapalıysa aktif işlem yok, kayıtlar kalır.
Epoch eksik eskiev/davet boş varsayılan; yeni invite.ownerEpoch=güncel adminEpoch. Devir sonrası önceki dönem daveti kalıcı geçersiz, eski owner geri gelse canlanmaz. Başka hedef için mevcut teklif iptali şart. Hedef ayrıldıysa otomatik sahte terminal geçmiş yaratma, geçersiz pending açıklaması.
E14 Evim→Yönetici devri: güncel yönetici, kısa açıklama, aktif hedef seç/teklif, pending kart, role göre Kabul/Reddet/İptal, açık karar onayı, son50 terminalcreatedAt desc. Bildirim sourceID son50 dışında olsa ilgili talep serverget ile ayrıca odaklanır, farklı pending karıştırılmaz. Bildirimtype pending hedefe; accepted/rejected sender'a; cancelled aktif hedefe aynı transaction. Açık rol/epoch değişiminde eski davet listesi temizlenip yeniden yüklenir. Finans borcu devir engeli değildir; devir borcu/üyeliği ortadan kaldırmaz.

## Sıralı küçük promptlar

### P-FL-18.1 — Saf devir modeli ve yetki planı

```text
AdminTransfer domain/port ve terminal/idempotent/nesil kurallarını oluştur; current home/target membership revizyonu bağını açık doğrula. Client erkenowner değişikliği yapmasın; gerçek home feed rolü belirlesin.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-18 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-18.2 — Atomik repo, epoch ve bildirim

```text
Offer/accept/reject/cancel transactionlarını home/request/current read set ve iki yönlü rules ile üret. Pointer/request eksikliği ret; tek pending. Aynı source bildirimini FL-17 ile bağla, eski davet epoch'ları gate'i aşamasın. Uyumluluk nullable/eski eksik alanlarla; toplu veri göçü yok.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-18 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-18.3 — E14 ve devir ViewModel

```text
Page-owned VM'de source request odağı, role controls, pending/terminal liste, scope/late/offline durumlarını bağla. E14 ayrı route, Teklif/Kabul/Reddet/İptal açık onaylı; yalnız gerçek home snapshot rolü değiştirir. Uzun isim/320px/2x, loading/error/empty/retry korunur.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-18 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-18.4 — Devir yarışı ve epoch testleri

```text
Ali iptal ve Saner kabulü aynı pending teklife eşzamanlı gönderilsin; tek terminal/tekowner ve aynı iki cihaz sonucu bekle. Kabul kazandıysa eskiowner üye/finans aynı; Saner→Ali yeni teklif geri dönüşünde eski davetler canlanmasın. Self/outsider/yanlıştarget/rejoin/stale/partial/closed-home ve idempotent read kontrolleri yap.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-18 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-18.1:** Teklifte owner değişmez; kabulde request+owner+epoch+pointer tek atomik sonuç.
- **AC-FL-18.2:** İptal-kabul yarışında iki cihaz aynı tek sonuç/tek manager görür; üye listesi/finans byte değerleri aynı.
- **AC-FL-18.3:** Ayrılıp geri gelmiş hedefe eski teklif veya eski karar tekrar uygulanamaz.
- **AC-FL-18.4:** Ali→Saner→Ali devrinde eski dönem davetleri canlanmaz; bildirim yalnız ilgili talebi açar.
- **AC-FL-18.5:** Owner rolü eski kişide kalmaz; borç devirle silinmez, ayrılma guard'ı hâlâ uygulanır.

## Çıktılar
- `lib/features/admin_transfers/`
- `lib/features/household/data/firestore_household_repository.dart`
- `firebase/firestore.rules`
- `test/admin_transfer_test.dart`
- `test/admin_transfer_wire_test.dart`
- `tool/check_admin_transfer_rules.py`

## Kapsam dışı
Tek taraflı rol atama, eski owner otomatik ayrılma, para/üyelik yeniden yazma, teklifsiz devir.
