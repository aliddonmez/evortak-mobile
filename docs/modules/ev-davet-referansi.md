# EvOrtak — Ev ve davet — Swift referans sözleşmesi

Sürüm: 1.0 · 18 Aralık 2026 · Mevcut koddan geriye dönük tamamlanmış modül sözleşmesi. UR-02/03; EV-12; Flutter aktarımı bekliyor.

## Kaynak ve sınır

Swift: Models/Household.swift, HouseholdMember.swift, HouseholdInvitation.swift; Data/FirestoreHouseholdRepository.swift, FirestoreInvitationRepository.swift, FirestoreHouseholdMembers.swift; ViewModels/HouseholdViewModel.swift, InvitationViewModel.swift, HouseholdMembersViewModel.swift; Views/HouseholdView.swift; Firebase/DavetAkisi.md ve firestore.rules. Kaynak hash envanteri özel referans alanındadır. Buradaki tanım kod incelemesiyle tamamlandı; Flutter kodu veya bugünkü canlı test değildir.

## Model ve önkoşullar

Household(id,name,ownerID,memberIDs). Her hesap users/<uid>/membership/current üzerinden tek aktif eve bağlanır. Ev adı trim sonrası 2–60 UTF-16 birimi. HouseholdMember(id,displayName), yalnız ev içinde görünen 1–40 karakter ad; üye e-postası ortak profile yazılmaz. İsimsiz kişi gerçek üyelik sırasıyla “Ev üyesi 1/2” gösterilir.

HouseholdInvitation(id,householdID,householdName,createdBy,expiresAt,status). Davet kimliği 64 küçük hex karakter; geçerlilik active ve expiresAt>şimdi. Swift link biçimi evasistani://invite/<kimlik>; query/fragment/port/user/password ve farklı scheme/host reddedilir. Bu kurulu Swift uygulaması içindir; Flutter URL kaydı ve HTTPS/Universal Link henüz hazırlanmadı.

## İşlemler

| İşlem | Önkoşul / yetki | Atomik etki / çıktı | Hata / iptal |
|---|---|---|---|
| Ev yükle | Geçerli aynı Auth kullanıcısı | Üyeliği ve evi server kaynağından okur | Üyelik yoksa evsiz; bozuk/başka kullanıcı yanıtı hata |
| Ev oluştur | Doğrulanmış kullanıcı, mevcut üyelik yok | Transaction ev+kurucu membership; owner=self, memberIDs=[self], createdAt=server | Offline/yarış/üyelik varsa yarım ev bırakılmaz |
| Ad kaydet | Güncel üye; yalnız kendi uid | Transaction üyeliği kontrol eder, yalnız displayName yazar | 1–40 dışında/bağlantısız/ev değişmişse reddet |
| Davet oluştur/listele | Ev yöneticisi; liste oluşturana göre sınırlı | Active, server creation time, en fazla 7 gün | Üye/girişsiz/doğrulanmamış ve yetkisiz istek reddedilir |
| Link aç / önizle | Geçerli biçim, doğrulanmış hesap | Davet bilgisi; katılma onayı bekler | Görüntüleme tüketmez; girişsiz link yalnız bellekte bekler |
| Daveti kabul | Doğrulanmış, mevcut üyeliği olmayan alıcı, active/süresi geçmemiş | Tek transaction: üyelik + ev memberIDs + status accepted/usedBy/usedAt | Eşzamanlı kabulde tek kazanan; offline kuyruk yok |
| İptal | Active davetin oluşturucusu ve evin yöneticisi | Yalnız status revoked | İptal edilmiş/kullanılmış/süresi geçmiş davet katılım sağlamaz |

## UI ve yaşam döngüsü

Hesabım → Evim; evsiz kullanıcıda oluştur/bağlantı gir; evli kullanıcıda ev/üyeler/davet görünümü. Linki yapıştırmak katılmak değildir; önizleme ve açık onay gerekir. Hesap değişince eski bekleyen sonuç yeni hesabın görünümüne taşınmaz. Ev yükleme/ağ hatası yeniden deneme sunar; başarısız işlem üyelik varmış gibi gösterilmez.

## Kabul ve tarihsel kanıt

AC-EV-12.1…4 ve K-02-01…04. Swift Checks/InvitationCheck.swift, HouseholdCheck.swift ve invitation_rules_check.py; Firebase/DavetAkisi.md 31 yerel demo kural kontrolü ve iki hesaplı kullanıcı kabulü kaydı içerir. Bu sayılar kaynak belgesindeki tarihsel bildirimlerdir; bugün yeniden çalıştırılmadı ve Flutter test hanesine yazılmaz. Yeni Flutter ortamında aynı işlem ve doğrudan yetkisiz istek kabulü yeniden yapılacak.

Üyelik kapasitesi, evden ayrılma/devir ve arşiv mevcut Swift işlemleri olarak belgelenmez; sonraki ürün kapsamıdır.


[Veri modeli](../04-veri-modeli.md) · [Yetki](../06-yetkilendirme.md) · [Kabul matrisi](../KABUL-MATRISI.md) · [Belge kapsamı](../GERIYE-DONUK-TAMAMLAMA.md)
