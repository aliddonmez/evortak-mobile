# EvOrtak — Flutter ev, üyelik ve davet modülü

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../prompts/Rules/general_rules.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

20 Aralık 2026 · v1.3 · İlk v1.0 koddan önce; güncel v1.3 DEV-018 denetim güncellemesi. UR-02/03/11/12, K-02-01…04, K-03-01/03/04; KD-03/04/06 ve EV-15.

## Amaç ve kapsam

Doğrulanmış hesap tek ev oluşturur veya yönetici davetiyle tek eve katılır. Ev+kurucu üyeliği transaction ile oluşur; davet görüntüleme tüketmez, açık kabul tek kullanımlık daveti atomik tüketir. Kişisel guest/UID görev ve ürün dosyaları değişmez; ortak görev/ürün bu dilimde bağlanmaz.

## Model ve fiziksel şema

Household: id/name/ownerID/memberIDs/createdAt ve kapatılmış evde deletedAt Timestamp; ev adı trim 2–60 UTF-16. Membership: users/<uid>/membership/current {householdID, inviteID?}; tek aktif ev. Member: households/<home>/members/<uid> {displayName}; yalnız kendi 1–40 UTF-16 adı; e-posta paylaşılmaz. Invitation: invitations/<token> {householdID,householdName,createdBy,createdAt,expiresAt,status}; accepted olunca usedBy/usedAt. Token 32 güvenli rastgele baytın 64 küçük hex metni, en fazla 7 gün; log/kalıcı istemci kaydı yok.

## Repository/API ve geçişler

HouseholdRepository watch/load/create/members/saveName/removeMember/deleteHome/leaveHome; InvitationRepository list/create/preview/accept/revoke/removeHistory Dart portları. Somut adaptörler Firestore SDK kullanır; her çağrı beklenen Flutter projesi ve güncel UID'yi kontrol eder. Ev ve davet mutasyonları doğrulanmış hesap/online transaction gerektirir. Scope değişimi sonucu yeni hesaba taşımaz; listener ve Future sonuçlarında generation/uid kontrolü vardır.

Ev create: membership yoksa home+membership birlikte. Davet create: güncel owner, active, createdAt=server time, expiresAt≤request.time+7 gün. Preview: geçerli link, verified, active/gelecek tarih; yazı yok. Accept: membership yok; davet active/geçerli; aynı transaction ev.memberIDs arrayUnion(uid)+membership+accepted/usedBy/usedAt. Yinelenen aynı kullanıcının başarı sonrası isteği aynı katılımı tekrar üretmez. Başka hesap aynı daveti tüketemez. Revoke: active davetin oluşturucusu ve güncel owner; yalnız status=revoked.

## Flutter link, UI ve bağımlılıklar

Flutter ayrı scheme: evortak://invite/<64 hex>. Swift evasistani scheme ve eski backend kullanılmaz. query/fragment/userinfo/port/yanlış host/encoded slash reddedilir. app_links ilk ve devam linklerini uygulamanın erken aşamasında alır; bekleyen davet yalnız bellekte, giriş/doğrulama sonrası açık önizleme ve kabul gerekir. Universal Link/alan adı/mağaza fallback bu dilimde yoktur.

Hesabım → Evim: evsiz oluştur/davet yapıştır; evliyse ad/rol/üyeler/kendi görünen adı. Owner'da yeni davet/liste/kopyala/paylaş/iptal. İptal ve katılma açık onaylıdır. Tüm gruplar mevcut SwiftStyle kullanır; loading/error/empty/retry; dar ekran/klavye. Kişisel kayıtların ortak paylaşılmadığı açık metinle belirtilir.

cloud_firestore 7.3.0, app_links 7.2.2, share_plus 13.3.1 kuruldu; mevcut Core/Auth sürümleri ve lock korundu. Görünen ad ve ev/davet kendi VM'lerinde; SDK/Clipboard/native-share adaptörlerde. Üretimde ayrı Flutter ortamı; emulator yalnız demo-evortak test hedefi.

## Yetki ve kabul kapısı

Yeni firestore.rules sadece bu dilimin ev/üyelik/davet/ad yollarını açar, diğer uygulama verisine varsayılan ret. Doğrudan yetkisiz istek, sahte owner, yarım create/kabul, alan genişletme, ikinci ev, expired/revoked/reused, iki eşzamanlı kabul ve yanlış ad yazma emulator ile test edilir. Fake VM/widget ayrı; gerçek cloud/native kabul ayrıca.

## Kapsam dışı

Gider/ödeme arşivi, borçla ayrılma/owner devri/salt-okunur finans arşivi, ortak görev/ürün, push, yeni üyelik kapasite kotası, Swift canlı ortam değişikliği. Mevcut kaynak kurallarında toplam üye kapasitesi için yeni sınır eklenmez; dönüşümün 50 sınırı ev kapasitesi diye uygulanmaz. Üretim Firestore oluşturma/rules deploy ancak hazırlanmış sonuç üzerinden ayrıca yürütülür.

## Çıktı ve doğrulama

features/household domain/data/application/presentation, app household workspace/link binding, platform URL kayıtları, firebase/firestore.rules ve demo-only test harness. [EV-15](../prompts/Modules/Household/base.md#ev-15), [DEV-014](../prompts/kayitlar/DEV-014-ev-davet-aktarimi.md). Güncel durum: ev/davet/yönetim/sıradan üye ayrılması implementasyonu; 84 Flutter ve 114 demo rules kontrolü DEV-018’de yeniden geçti. Frankfurt yayını mevcut; yeni manuel tekrar kabulü bekliyor. [Gerçek sonuç](../dogrulama/DEV-014.md).

## EV-16 ek sözleşmesi — Yönetim ve bağlantı düzeltmesi

HouseholdRepository removeMember(homeID,memberID)/deleteHome(homeID); InvitationRepository removeHistory(token) eklendi. Widget yalnız ayrı onay alır; owner ve atomiklik VM/repository/rules ile tekrar doğrulanır.

Ev silme: home'a deletedAt=serverTimestamp eklenir, owner current üyeliği aynı transaction'da silinir. Bu **mantıksal kapatma**, fiziksel belge purge'ü değildir. Tüm aktif ev yetkileri ve eski davetler anında kapanır; geçmiş ev/ad/davet belgeleri erişim denetimiyle korunur. Diğer üyelerin current işaretçisi kendi load/watch işleminde yalnız kapalı eve aitse temizlenir. Temizleme tamamlanınca yeni ev oluşturma/katılım mümkün; çevrimdışı üye backend erişimi kazanmaz. Sıradan üyenin gönüllü ayrılması sonraki DEV-017 ile eklendi; owner devri henüz yok.

Üye çıkarma: yalnız owner, kendisi dışındaki güncel üye için ev.memberIDs çıkarma + hedefin bu eve ait current silme + varsa ad belgesi silme atomiktir. Owner yalnız ilgili evin hedef current belgesini okuyabilir; başka ev veya kullanıcı hesabı/kişisel JSON'a dokunamaz. Çıkarılan kişi ancak yeni bir geçerli davetle katılabilir.

Davet geçmişi: creator/güncel owner accepted/revoked/expired tek daveti açık onayla kaldırabilir. Aktif davet önce iptal edilir; geçmiş silmek üyelik silmez, token'ı canlandırmaz. Toplu geçmiş silme eklenmedi.

Okuma: her istek auth reload/force-token çağırmaz; Account doğrulama yenilemesi korunur, SDK token yaşam döngüsünü yönetir. Aynı evde adlar load/snapshot boyunca korunur; üyelik/ev/UID değişiminde temizlenir. Metadata-only ev olayları tekrarlı profil sorgusu üretmez. Geçici bağlantı hatası son doğrulanmış görüntüyü korur ve açık hata gösterir. İstek beklemesi 15 saniye, yeni transaction'lar 12 saniye/2 deneme; timeout backend işlemini iptal etmiş sayılmaz, sonuç yenilenerek kontrol edilir. Geç Future yeni evin davet listesini değiştiremez.

[EV-16](../prompts/Modules/Household/base.md#ev-16) · [DEV-016 sonucu](../dogrulama/DEV-016.md). Yönetim eylemleri kullanıcının gerçek evinde test edilmedi; kullanıcı açık onay düğmelerine basana kadar verisi korunur.

## EV-16 v1.1 / DEV-017 — kişi satırı ve gönüllü ayrılma

Ad solda, eylem aynı satır sağda: yönetici diğer üyede Evden çıkar görür; sıradan üye kendi satırında Evden ayrıl görür. Uzun ad/metin büyütme kırpma veya taşma yerine satır içinde sarılır. Yönetici kendi satırında çıkar/ayrıl görmez; Ev yönetimi açıklaması ve mevcut Evi sil bulunur. Yönetici devri eklenmedi; ev sahipsiz bırakılamaz.

HouseholdRepository.leaveHome(homeID) yeni portudur. Verified sıradan üye güncel aktif evden yalnız kendisini çıkarabilir: home.memberIDs arrayRemove(uid) + kendi current silme + varsa kendi profilini silme aynı transaction'da. Başka UID, owner, unverified veya yarım belge değişimi rules tarafından reddedilir. UI ayrı onay alır, Vazgeç yazmaz, hata mevcut evi korur/busy çift çağrıyı engeller. Başarıda evsiz görünür; kişisel JSON/Auth korunur. Eski kullanılan davet tekrar kullanılamaz; yeni geçerli davetle katılım veya yeni ev kurma mümkündür. Gerçek kullanıcı üyeliği üzerinde ayrılma testi yapılmadı. [DEV-017](../dogrulama/DEV-017.md).


DEV-018: gönüllü ayrılma UR-11/K-11-03 alt kapsamıdır; borç engeli/devir/salt-okunur arşiv değildir. UR-12 offline/eşitlemedir. EV-16 güncel v1.2 P-16.5…9 aynı uygulanmış işin küçük adımlarıdır; gerçek DEV-017 v1.1 tek P-16.5 metni ve kaynak etiketi korunur.
