# EV-15 — Flutter ev ve davet implementasyonu

20 Aralık 2026 · v1.1 · Koddan önce hazırlanmış yeni görev sözleşmesi.

## Amaç

Tek aktif ev, doğrulanmış üyelik, yönetici daveti, üyelerin görünen adı ve güvenli açık kabul akışını Flutter'a taşımak.

## Bağlam

UR-02/03; K-02-01…04; K-03-01/03/04. EV-08 hesap manuel kabulü kullanıcı bildirimiyle geçti. [Modül](../../modules/ev-davet.md), mevcut mimari/veri/yetki, salt okunur Swift kaynak sözleşmesi ve AGENTS geçerlidir.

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

20 Aralık 2026: PDD sözleşmesi koddan önce yazıldı. Sonuç [DEV-014](../../dogrulama/DEV-014.md): 71 Flutter testi, 52 demo rules kontrolü ve native güncelleme doğrulaması. Canlı cloud kurulum/yayın/kabul henüz yapılmadı.


## Yetkili operasyonel devam — v1.1 / DEV-015

Kullanıcı Frankfurt ücretsiz kurulumunu açık onayladı. İlk kodlama/demoda üretime dokunmama sınırı korunarak tamamlandı. Şimdi P-EV-15.6 / AC-EV-15.10 kapsamında yalnız evortak-flutter için billing kapalı/freeTier/default STANDARD/europe-west3, PITR kapalı kurulum ve test edilmiş kuralların yayınını doğrula. Yeni hesap veya ev verisi oluşturma; gerçek iki hesap kabulünü ayrı bekliyor tut. [Gerçek görev](../DEV-015-firestore-frankfurt-yayini.md).


DEV-015 sonucu: default Standard europe-west3 oluşturuldu; freeTier=true/billingEnabled=false/PITR kapalı doğrulandı. Rules/indexes yayımlandı; canlı kaynak eşitliği ve kimliksiz 403 reddi geçti. Gerçek iki hesap kabulü bekliyor; kodlama aşamasının yukarıdaki yayın bekliyor notu DEV-014 tarihçesidir.
