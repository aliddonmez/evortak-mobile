# Ev, davet ve yönetim

## Swift referans sözleşmesi

<a id="ev-12"></a>

<!-- Önceki kaynak: docs/prompts/12-swift-ev-davet.md -->

# EV-12 — Swift ev/davet referansını yeniden oluşturma

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../../Rules/general_rules.md) ve [teslim belgeleri 01–07](../../../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez. Bu kümeyi kod üretiminde atla.

Sürüm: 1.0 · 18 Aralık 2026 · **Swift referans sözleşmesi.** Eski Swift kapsamının belgelenmesi tamamlandı. Flutter aktarımı yapılmadı.

## Amaç

Mevcut Swift davranışını ayrıntılı ve yeniden uygulanabilir küçük adımlarla belgelemek.

## Bağlam

Modül sözleşmesi, [karar kaydı](../../../modules/KARAR-KAYDI.md), [veri](../../../teslim-belgeleri/04-veri-modeli.md), [yetki](../../../teslim-belgeleri/06-yetkilendirme.md) ve ortak küme bağlamı geçerlidir. Kaynaklar modül içinde göreli adlarıyla listelidir. Swift kaynakları salt okunurdur; bugünkü görev kod üretmez/deploy yapmaz.

## Sıralı promptlar

### P-EV-12.1 — Ev ve üyelik

```text
Tek aktif ev, Household ve current membership modellerini tarif et. Doğrulanmış evsiz kullanıcıda ev+kurucu yönetici üyeliğini tek transaction yap. Adı 2–60 aralığında doğrula; hesap değişince geç yanıtı ele.
İş kuralını domain, veri erişimini repository, koordinasyonu ViewModel içinde tut.
İlgili AC-EV-12 koşullarına göre hata/iptal/çakışma senaryosunu doğrula; gerçek sonucu ayrı kaydet.
```

### P-EV-12.2 — Üye adları

```text
Ev üyelerini gerçek memberIDs sırasıyla göster. Yalnız kullanıcının kendi 1–40 karakter displayName alanını güncellemesine izin ver; e-posta paylaşma.
İş kuralını domain, veri erişimini repository, koordinasyonu ViewModel içinde tut.
İlgili AC-EV-12 koşullarına göre hata/iptal/çakışma senaryosunu doğrula; gerçek sonucu ayrı kaydet.
```

### P-EV-12.3 — Davet yaşam döngüsü

```text
Yöneticiye en fazla 7 günlük, tek kullanımlık 64 hex davet üret/list/revoke akışı ver. Link önizlemesi tüketmesin; kabul membership+ev+invite tek transaction olsun; offline ve ikinci aktif evi reddet.
İş kuralını domain, veri erişimini repository, koordinasyonu ViewModel içinde tut.
İlgili AC-EV-12 koşullarına göre hata/iptal/çakışma senaryosunu doğrula; gerçek sonucu ayrı kaydet.
```

## Kabul kriterleri

| Kimlik | Beklenen davranış | Kanıt durumu |
|---|---|---|
| AC-EV-12.1 | Ev oluşturma yarım ev/üyelik bırakmaz; mevcut üye ikinci ev açamaz. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-12.2 | Üye yalnız kendi adını değiştirir; e-postalar evde paylaşılmaz. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-12.3 | Önizleme daveti tüketmez; expired/revoked/accepted kabul edilmez. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |
| AC-EV-12.4 | İki eşzamanlı kabulde bir başarı olur; diğerinde yeni üyelik oluşmaz. | Modülde Swift kaynak/tarihsel kanıt ayrımı; Flutter testi henüz yok |

## Kapsam dışı

Swift canlı ortamını değiştirme; Flutter'a taşındı veya bugün test edildi iddiası; izin olmadan deploy/harici mesaj. Yeni gider/ödeme/arşiv kapsamı.

## Çıktılar

- Mevcut referans modülü
- [PDD çalışma kuralları](../../../teslim-belgeleri/07-pdd-calisma-kurallari.md)

Yukarıdaki orijinal Swift dosya adları tarihsel çıktı referansıdır; bu turda yeniden üretilmedi. Yeni Flutter implementasyon dosyaları sonraki gerçek görevde koddan önce seçilecek.

## Sonuç ve değişiklik kaydı

18 Aralık 2026 — Swift referans sözleşmesi tamamlandı; Swift/Flutter uygulama kodu değiştirilmedi. AC koşulları test planı/kaynak kanıtıdır, bugünkü test sonucu değildir.

## Güncel okuma eki

Sonradan eklenen açıklama. Yardımcı geçmiş referansı. Flutter üretiminde atlanır.

Ev ve daveti EV-15, EV-16 ve EV-38 üzerinden kur. Eski platforma bağımlılık ekleme.

**Bağlam** · DR-07 · DR-08 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-012](../../kayitlar/DEV-012-geriye-donuk-belgeleri-tamamlama.md) · [DEV-013](../../kayitlar/DEV-013-flutter-pdd-tam-denetim.md)


<a id="ev-15"></a>

<!-- Önceki kaynak: docs/prompts/15-ev-davet-flutter.md -->

# EV-15 — Flutter ev ve davet implementasyonu

20 Aralık 2026 · v1.1 · Koddan önce hazırlanmış yeni görev sözleşmesi.

## Amaç

Tek aktif ev, doğrulanmış üyelik, yönetici daveti, üyelerin görünen adı ve güvenli açık kabul akışını Flutter'a taşımak.

## Bağlam

UR-02/03; K-02-01…04; K-03-01/03/04. EV-08 hesap manuel kabulü kullanıcı bildirimiyle geçti. [Modül](../../../modules/ev-davet.md), mevcut mimari/veri/yetki, salt okunur Swift kaynak sözleşmesi ve AGENTS geçerlidir.

## Sıralı promptlar

### P-EV-15.1 — Model ve port

```text
Household/Member/Invitation modellerini immutable ve SDK'dan bağımsız kur.
Ev adı 2–60/ad 1–40 UTF-16 ve sıkı evortak invite parser'ı oluştur.
HouseholdRepository/InvitationRepository portlarını tanımla.
Kişisel kayıt modellerini/şemasını değiştirme. AC-EV-15.1/2.
```

### P-EV-15.2 — Firestore ve güvenlik kuralları

```text
Ayrı Flutter projesi/UID guard ile Firestore adaptörlerini oluştur.
Ev+kurucu membership ve davet kabulünü transaction yap; aynı kabul idempotent,
başka kabul tek kazanan olsun. Doğrulama/üyelik/owner/alan/server time
koşullarını firestore.rules ile de zorunlu tut. Yalnız demo emulator testini
çalıştır; üretim/Swift rules deploy etme. AC-EV-15.3/4/5/6.
```

### P-EV-15.3 — ViewModel ve hesap kapsamı

```text
Ev/üye ve davet işlemlerini ayrı ChangeNotifier VM'lerde koordine et.
Busy çift çağrıyı engellesin; hata eski başarıyı göstermesin; token loglanmasın.
UID değişiminde eski Future/listener sonucunu ele, scope'u dispose et.
Üyelik güncellemesini izle, veri kaybında ortak ekranı kapat. AC-EV-15.7.
```

### P-EV-15.4 — Swift düzenindeki Flutter ekranları

```text
Hesabım→Evim: evsiz create/paste preview; evliyse bilgi/üyeler/kendi adını
kaydet; owner davet create/list/copy/share/revoke. Açık kabul ve iptal onayı,
loading/error/empty/retry ve klavye/dar ekran. İş kuralı ve SDK widget'ta yok.
Kişisel görev/ürün verilerini eve bağlama. AC-EV-15.8/9.
```

### P-EV-15.5 — Link ve native eylemler

```text
app_links ile erken initial+stream link al; evortak scheme'i iOS/Android'de
kaydet. Bekleyen token yalnız bellekte; giriş/doğrulama sonrası önizleme
açılır, otomatik kabul yok. Clipboard/native share kullanıcı eylemiyle;
loglara link koyma, Swift scheme'ini değiştirme. AC-EV-15.2/9.
```

### P-EV-15.6 — Test ve gerçek sonuç

```text
Domain/parser, VM geç sonuç/busy/hata, widget eylem/iptal/320 genişlik; demo
Firestore izin/ret/atomiklik/çakışma kontrolleri. Analyze/tüm Flutter testleri
ve normal imzalı iOS build yap; kaynak veri hashleriyle korumayı denetle.
Üretim oluşturma/deploy/canlı kabul çalıştırılmadıysa ayrı bekliyor yaz.
AC-EV-15.1…10; eski 52 testi koru.
```

## Kabul kriterleri

| Kimlik | Somut sonuç | Yöntem |
|---|---|---|
| AC-EV-15.1 | Geçersiz ev/ad boşluğu/UTF-16 sınırları reddi; immutable üyeler | Domain testi |
| AC-EV-15.2 | Yalnız sıkı evortak 64 hex link; görüntüleme tüketmez | Parser/VM/emulator |
| AC-EV-15.3 | Ev ve membership birlikte, doğrulanmamış/ikinci ev reddi | Emulator + adaptör incelemesi |
| AC-EV-15.4 | Owner create/revoke; üye/yabancı/sahte owner işlemi ret | Emulator |
| AC-EV-15.5 | Kabul üç belge atomik; expired/revoked/used ret; yarışta tek üyelik | Emulator |
| AC-EV-15.6 | Yalnız kendi adı, e-posta yok; başka ev doğrudan read/write ret | Emulator |
| AC-EV-15.7 | A'nın geç sonucu B'ye taşınmaz; busy çift istek yok; üyelik değişimi temiz | VM/workspace testi |
| AC-EV-15.8 | Evsiz/create, üye/owner menüsü, hata/retry ve iptal çalışır | Widget testi |
| AC-EV-15.9 | Link pending yalnız bellek, kabul açık onay; copy/share ayrı native eylem | VM/widget/platform incelemesi |
| AC-EV-15.10 | Eski kişisel veri/52 regresyon korunur; native ve canlı deployment ayrı | Test/build/sonuç kaydı |

## Kapsam dışı

Ortak görev/ürün, finans/arşiv, HTTPS Universal Link, yeni kapasite sınırı, Swift prod ve onaysız üretim deploy.

## Çıktılar

lib/features/household/, lib/app/household_workspace.dart ve link binding, main/SessionApp/EvOrtakApp/AccountPage entegrasyonu; platform URL ayarları; firebase/firestore.rules; tool/check_household_rules.py; yeni domain/VM/widget testleri; pubspec/lock ve güncel sözleşmeler.

## Sonuç ve değişiklik kaydı

20 Aralık 2026: PDD sözleşmesi koddan önce yazıldı. Sonuç [DEV-014](../../../dogrulama/DEV-014.md): 71 Flutter testi, 52 demo rules kontrolü ve native güncelleme doğrulaması. Canlı cloud kurulum/yayın/kabul henüz yapılmadı.


## Yetkili operasyonel devam — v1.1 / DEV-015

Kullanıcı Frankfurt ücretsiz kurulumunu açık onayladı. İlk kodlama/demoda üretime dokunmama sınırı korunarak tamamlandı. Şimdi P-EV-15.6 / AC-EV-15.10 kapsamında yalnız evortak-flutter için billing kapalı/freeTier/default STANDARD/europe-west3, PITR kapalı kurulum ve test edilmiş kuralların yayınını doğrula. Yeni hesap veya ev verisi oluşturma; gerçek iki hesap kabulünü ayrı bekliyor tut. [Gerçek görev](../../kayitlar/DEV-015-firestore-frankfurt-yayini.md).


DEV-015 sonucu: default Standard europe-west3 oluşturuldu; freeTier=true/billingEnabled=false/PITR kapalı doğrulandı. Rules/indexes yayımlandı; canlı kaynak eşitliği ve kimliksiz 403 reddi geçti. Gerçek iki hesap kabulü bekliyor; kodlama aşamasının yukarıdaki yayın bekliyor notu DEV-014 tarihçesidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-08 sonrası doğrulanmış evsiz hesapta davet önizlemesi tüketim yapmaz. Kabul ev, üyelik ve daveti atomik günceller.

**Bağlam** · K-01-01 · K-02-01 · K-02-02 · K-02-03 · K-02-04 · K-03-01 · K-03-03 · K-12-04 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-014](../../kayitlar/DEV-014-ev-davet-aktarimi.md) · [DEV-015](../../kayitlar/DEV-015-firestore-frankfurt-yayini.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-15.1 | [household.dart](../../../../lib/features/household/domain/household.dart), [household_repository.dart](../../../../lib/features/household/domain/household_repository.dart) |
| P-EV-15.2 | [firestore_household_repository.dart](../../../../lib/features/household/data/firestore_household_repository.dart), [firestore_invitation_repository.dart](../../../../lib/features/household/data/firestore_invitation_repository.dart), [firestore.rules 704](../../../../firebase/firestore.rules#L704) |
| P-EV-15.3 | [household_view_model.dart](../../../../lib/features/household/application/household_view_model.dart), [invitation_view_model.dart](../../../../lib/features/household/application/invitation_view_model.dart) |
| P-EV-15.4 | [household_page.dart](../../../../lib/features/household/presentation/household_page.dart) |
| P-EV-15.5 | [invitation_inbox.dart](../../../../lib/app/invitation_inbox.dart), [native_invitation_actions.dart](../../../../lib/features/household/data/native_invitation_actions.dart) |
| P-EV-15.6 | [household_domain_test.dart](../../../../test/household_domain_test.dart), [check_household_rules.py](../../../../tool/check_household_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-014](../../../dogrulama/DEV-014.md) · [DEV-015](../../../dogrulama/DEV-015.md)


## Güncel kullanım / okuma eki · Sıralı uygulama ve sınır kontrolü

**P-EV-15.2**
1. Repository girişinde proje ve UID doğrula. Farklı hesapta yazma başlatma.
2. Ev ve kurucu üyeliğini aynı işlemde oluştur. Tek başına ev yazımını reddet.
3. Davet durumunu, üyelik kaydını ve ev listesini birlikte değiştir. Aynı kabulü yinelemek ikinci üyelik üretmesin.
4. Rules içinde üye, yönetici, süre ve sunucu zamanı sınırlarını uygula.
5. Yerel demoda süresi geçmiş daveti ve yarım paketi reddet. İki rakip kabulde tek kazananı yeniden okumayla doğrula.

Uygulama adımı yalnız demo ortamındadır. Gerçek davet, canlı yayın ve hesap taşıma yok.


<a id="ev-16"></a>

<!-- Önceki kaynak: docs/prompts/16-ev-yonetimi-ve-yenileme.md -->

# EV-16 — Ev yönetimi ve kararlı yenileme

20 Aralık 2026 · v1.2 · Kullanıcı bulgularından sonra, koddan önce yazıldı. UR-02/03/11/12 mevcut ev dilimi; ortak veri/finans arşivi bu dilimde yok.

## Amaç ve bağlam

Üye adı titremesi ve offline→online uzun bekleme bulgularını düzelt; yöneticiye ev silme, üye çıkarma ve kullanılamayan daveti geçmişten kaldırma ekle. EV-15 model/yetki ve kişisel veri izolasyonu korunur. Swift ortamı salt okunur.

## Sıralı küçük promptlar

### P-EV-16.1 — Kararlı okuma ve sınırlı bekleme

Her okumada auth reload/force-token yapma; SDK normal token yönetimi ve Account doğrulama yenilemesi kullanılsın. Aynı ev yenilenirken mevcut üyeler/adlar korunmalı; gerçekten farklı ev/UID/kayıp üyelikte temizlenmeli. İstek 15 saniye içinde hata/sonuç versin; timeout iptal veya backend başarısızlığı garantisi değildir, kullanıcı yenileyerek sonucu doğrulasın. Geç sonuç yanlış hesabı/ekranı güncellemesin. AC-EV-16.1/2.

### P-EV-16.2 — Yönetici yaşam döngüsü ve backend

Owner başka üyeyi atomik home.memberIDs çıkarma + o eve bağlı current membership silme + varsa adını silme ile çıkarabilsin; kendisini çıkaramasın. Ev silme aktif evi deletedAt server timestamp ile kapatsın; hard purge yapma. Owner current üyeliği aynı transaction'da silinsin. Diğer current üyelikler kapalı eve işaret ettiği sürece pasiftir; kendi load/izlemede temizlensin. Eski davetler kapalı eve katılım sağlayamasın; yeni ev oluşturma/katılım eski pasif üyelik temizlenerek mümkün olsun. Kişisel JSON/Auth hesapları silinmesin. Üyenin kendi ayrılması v1.1 ile eklenir; yönetici devri kapsam dışıdır. AC-EV-16.3/4.

### P-EV-16.3 — Davet geçmişi ve onay UI

Yalnız creator/güncel owner, accepted/revoked/expired davet belgesini kaldırabilsin. Aktif davet önce iptal edilsin; kaldırılmış token kabul/revive edilemesin. Tekil onay, busy/hata/iptal ve listede kararlı sonuç. Ev silme ve üye çıkarma ayrı açık onaylı owner kontrolleri; üye erişememeli. AC-EV-16.5/6.

### P-EV-16.4 — Doğrulama ve gerçek sonuç

İsim yenileme/late Future/timeout, üye ve yönetici VM/widget, silme/çıkarma/iptal/yeniden üyelik ve davet geçmişi backend izin/ret/yarış regresyonunu demo emulator'da test et. Mevcut kullanıcı evi/üyeleri/davetleri üzerinde yıkıcı test yapma. Analiz/tüm testler/normal iOS build; yalnız test edilmiş Flutter rules güncellemesini yayımla. Kişisel kayıt hashlerini koru. Canlı manuel kabul passed yapılmasın. AC-EV-16.1…7.

## Kabul kriterleri

| Kimlik | Ölçülebilir sonuç |
|---|---|
| AC-EV-16.1 | Aynı ev yenileme/snapshot boyunca görünen adlar kaybolmaz; ev/UID değişiminde eski ad kalmaz |
| AC-EV-16.2 | 15 saniyelik işlem sınırı, anlaşılır belirsiz sonuç/hata; retry başarılı; zorla auth refresh döngüsü yok |
| AC-EV-16.3 | Yalnız owner aktif evi kapatır; üye erişimi/davet kabulü kesilir, kişisel kayıtlar korunur, hesap yeni ev kullanabilir |
| AC-EV-16.4 | Yalnız owner başka üyeyi atomik çıkarır; kendi/owner çıkarma ve yarım belge geçişleri reddedilir |
| AC-EV-16.5 | Yalnız owner/creator bitmiş daveti geçmişten kaldırır; aktif davet ve yabancı silme reddedilir |
| AC-EV-16.6 | Üç yönetim eylemi ayrı açık onaylı; Vazgeç yazmaz, üye düğmeleri göremez |
| AC-EV-16.7 | Eski regresyon + yeni gerçek test/build/yayın sonuçları ve kullanıcı bulguları doğru kaydedilir |

## Kapsam dışı ve çıktılar

Finans/ortak liste arşivi, otomatik fiziksel veri purge, hesap silme, yönetici devri, Swift değişikliği yok. Çıktılar household domain/data/VM/UI, firebase/firestore.rules, tests/fake/harness ve güncel docs; kişisel kaynak modeli değişmez. [DEV-016](../../kayitlar/DEV-016-ev-yonetimi-duzeltmeleri.md).


## Güncel küçük adımlar — v1.2 / DEV-018 belge denetimi

DEV-017'de gerçekten kullanılan v1.1 P-EV-16.5 satır düzeni, repository/rules, VM, UI ve testi tek promptta birleştiriyordu. Bu denetim **yeni kod üretimi değildir**: aynı mevcut iş beş odaklı adıma ayrıldı. Eski v1.1 sözleşmesinin SHA-256 kaydı/özel yerel arşivi ve DEV-017 gerçek metni korunur; eski yürütme yeni promptlarla yapılmış gibi gösterilmez. Kaynaktaki P-EV-16.5 yorumları gerçek v1.1 üretim etiketidir; güncel alt sorumluluklar dış eşleştirmededir.

### P-EV-16.5 — Kişi satırında eylem yerleşimi

```text
HouseholdPage._memberRow: kişi adı solda, owner'ın diğer kişiye ait Evden
çıkar eylemi aynı satır sağda olsun. Sıradan üyenin kendi satırında Evden
ayrıl tetikleyicisini göster; owner kendi satırında iki eylemi de görmesin.
Uzun ad, 320 genişlik ve 2x metin sarılsın; mevcut SwiftStyle korunsun.
İş kuralı/SDK çağrısını widget'a ekleme. AC-EV-16.8.
```

### P-EV-16.6 — Ayrılma portu, transaction ve backend yetkisi

```text
HouseholdRepository.leaveHome(homeID) sözleşmesini ve Firestore adaptörünü
kullan. Verified sıradan üye yalnız kendisini home.memberIDs'den çıkarıp
kendi current/profilini aynı transaction'da silsin. Rules aynı üçlü paketi
zorunlu tutsun; owner/yabancı/unverified/yarım değişimler ret olsun.
OwnerID/diğer üyeler/Auth/kişisel JSON değişmesin. Yeni geçerli davet veya
yeni ev mümkün; eski kullanılan davet canlanmasın. AC-EV-16.9/10.
```

### P-EV-16.7 — ViewModel ayrılma ve kaynak durumu

```text
HouseholdVM.leaveHome güncel ev/UID/verified/non-owner/busy kapısını
uygulasın. Hata eski evi korusun; çift istek çağrı üretmesin. Başarıda
üyelik/adlar temizlensin, eski Future başka kaynakta görünüm açmasın.
Somut Firestore veya widget bağımlılığı ekleme. AC-EV-16.10.
```

### P-EV-16.8 — Ayrılma onayı ve navigasyon

```text
Kendi satırındaki Evden ayrıl ayrı açık Cupertino onayı açsın. Vazgeç yazma
çağrısı yapmasın; onay yalnız hâlâ aynı evdeyse VM'ye gitsin. Kişisel kayıtlar
korunacağı ve yeniden katılım için yeni davet gerektiği açıklansın. Owner
bu akışla ayrılamasın; mevcut Evi sil'in tüm üyelere etkisi açık kalsın.
Başarıda evsiz/davet görünümü gelsin. AC-EV-16.10.
```

### P-EV-16.9 — Ayrılma/satır kabulü ve kalite kapısı

```text
VM busy/hata/owner/geç sonuç, widget satır hizası/320/2x/uzun ad/onay/iptal
ve demo rules own/foreign/partial/owner/rejoin/new-home testlerini doğrula.
Analyze/full suite ve davranış değişmişse normal imzalı iOS kontrolü yap.
Gerçek kullanıcı üyeliğini test için kaldırma. Canlı manuel kabul ayrı
kaydedilsin. Yayın ayrı yetkilendirilmiş operasyon olup bu belge denetimi
deploy yapmaz. AC-EV-16.8…10.
```

| Kimlik | Ölçülebilir sonuç |
|---|---|
| AC-EV-16.8 | Ad/çıkarma eylemi aynı satırda; uzun isim/320 genişlik/2x metinde overflow yok; owner kendi çıkarma düğmesi yok |
| AC-EV-16.9 | Yalnız doğrulanmış sıradan üye kendisi için atomik üçlü ayrılma yapar; owner/yabancı/yarım işlem ret |
| AC-EV-16.10 | Ayrılma onayı iptali yazmaz, hata mevcut evi korur, çift istek engellenir; başarıda evsiz olur, kişisel veri korunur ve geçerli yeni üyelik mümkün |

## Çıktılar ve sürüm izi

P-16.5/8: household_page.dart ve widget kanıtları; P-16.6: household port/data/firestore.rules ve demo harness; P-16.7: HouseholdVM/fake/management testleri; P-16.9: testler, kalite ve gerçek sonuç kaydı. Mevcut EV-16.1…4 çıktı kapsamı korunur.

[DEV-017 gerçek yürütme](../../kayitlar/DEV-017-uye-satiri-ve-ayrilma.md) v1.1'e aittir. [DEV-018 denetimi](../../kayitlar/DEV-018-detayli-sart-ve-pdd-denetimi.md) bu v1.2 düzenlemesidir. Sonraki görevde ilgili tek küçük prompt seçilir.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Güncel okuma eki

Sonradan eklenen açıklama. DEV-017 kapsamı sonradan DEV-018 ile küçük adımlara ayrıldı.

EV-15 sonrasında sıradan üyeyi ve yöneticiyi ayır. Finans kısıtları EV-31, devir EV-38, son üye arşivi EV-41 ile uygulanır.

**Bağlam** · K-03-04 · K-11-01 · K-11-03 · [Ortak kurallar](../../Rules/general_rules.md) · [Uygulama sırası](../../README.md)

**Özgün girdi** · [DEV-016](../../kayitlar/DEV-016-ev-yonetimi-duzeltmeleri.md) · [DEV-017](../../kayitlar/DEV-017-uye-satiri-ve-ayrilma.md) · [DEV-018](../../kayitlar/DEV-018-detayli-sart-ve-pdd-denetimi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-16.1 | [household_view_model.dart](../../../../lib/features/household/application/household_view_model.dart), [request_deadline.dart](../../../../lib/core/data/request_deadline.dart) |
| P-EV-16.2 | [firestore_household_repository.dart](../../../../lib/features/household/data/firestore_household_repository.dart), [firestore.rules 704](../../../../firebase/firestore.rules#L704) |
| P-EV-16.3 | [invitation_list.dart](../../../../lib/features/household/presentation/invitation_list.dart), [household_page.dart](../../../../lib/features/household/presentation/household_page.dart) |
| P-EV-16.4 | [household_management_test.dart](../../../../test/household_management_test.dart) |
| P-EV-16.5 | [household_page.dart](../../../../lib/features/household/presentation/household_page.dart) |
| P-EV-16.6 | [firestore_household_repository.dart](../../../../lib/features/household/data/firestore_household_repository.dart), [firestore.rules 679](../../../../firebase/firestore.rules#L679) |
| P-EV-16.7 | [household_view_model.dart](../../../../lib/features/household/application/household_view_model.dart) |
| P-EV-16.8 | [household_page.dart](../../../../lib/features/household/presentation/household_page.dart) |
| P-EV-16.9 | [household_page_test.dart](../../../../test/household_page_test.dart), [check_household_rules.py](../../../../tool/check_household_rules.py) |

**Doğrulama** · [AC ve kanıt tablosu](../../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-016](../../../dogrulama/DEV-016.md) · [DEV-017](../../../dogrulama/DEV-017.md) · [DEV-018](../../../dogrulama/DEV-018.md)
