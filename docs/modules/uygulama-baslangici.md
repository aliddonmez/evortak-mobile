# EvOrtak — Flutter proje temeli ve başlangıç modülü

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../prompts/Rules/general_rules.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.1 · 20 Aralık 2026 · Flutter geliştirme sözleşmesi. DR-01/06/07/08; EV-00/01/07. İlk kişisel faz ile sonradan eklenen SDK/hesap fazları ayrıdır.

## Amaç, veri ve bağımlılıklar

EvOrtak uygulama kimliğini, katmanları, Türkçe kabuğu ve güncel güvenli başlangıç akışını kurar. İlk fazın verisi HomeTask/ShoppingItem, repository'si yerel JSON'dur. Güncel faz ayrıca Account, AuthRepository, DeviceEmailHistory, PersonalWorkspace, HouseholdWorkspace ve InvitationInbox kullanır. Ekran dosyası storage yolu seçmez; root'u main alır.

## API/işlem ve durum tablosu

| Adım | Girdi | Çıktı / başarı | Hata / iptal / yaşam döngüsü |
|---|---|---|---|
| initializeFirebase | Yerel DefaultFirebaseOptions | Beklenen proje Core uygulaması | Yanlış/supported olmayan ortam hata; ağ/CRUD kabulü değil |
| FirebaseStartup.initialize | Future<void> callback | builder(true) | Retry; kişisel devam builder(false); async sonrası mounted kontrolü |
| _Bootstrap | AuthRepository / Inbox | Support directory + AccountVM/PersonalWorkspace + varsa HouseholdWorkspace | Dizin açılamazsa ayrı retry; hiçbir veri silinmez |
| Account watch | Account veya null / stream error | ready + UID/guest scope | Hata eski modeli gizler; retry yeni generation |
| PersonalWorkspace | account.ready/id | İki kişisel model birlikte seçilir | Eski dispose; geç sonuç eski scope'ta kalır |
| SessionApp | hazır modeller + seçili sekme | UID key'li EvOrtakApp | Kimlik değişince eski açık route/form kapanır |
| EvOrtakApp | TaskVM, ShoppingVM, opsiyonel AccountVM | İlk faz 2, güncel faz 3 sekme; IndexedStack | Fake fixture hesap vermezse iki sekme mümkündür; üretim main AccountVM verir |

## İş kuralları ve erişim

Core başarısızlığında kişisel devam Auth'u açmaz. Support root erişim hatası SDK hatası gibi gösterilmez. SDK hazır olması merkezi uygulama veri CRUD/rol kontrolü sağlamaz. Yetkisiz ev kaynağı oluşturulmaz; Evimiz mevcut kişisel kaydı ortakmış gibi sunmaz. Güncel generated Firebase dosyası compile-time gerekliliği çalışma zamanı fallback'inden ayrıdır.

## Çıktı ve kabul

[main](../../lib/main.dart), [FirebaseStartup](../../lib/app/firebase_startup.dart), [FirebaseRuntime](../../lib/core/data/firebase_runtime.dart), [EvOrtakApp](../../lib/app/evortak_app.dart), [SessionApp](../../lib/app/session_app.dart), [PersonalWorkspace](../../lib/app/personal_workspace.dart).

AC-EV-00.1…4, AC-EV-01.1…3 ve AC-EV-07.1…4 [tekil kanıt eşleştirmesinde](../teslim-belgeleri/08-izlenebilirlik.md). T-FS-01/02/03 startup sunumunu, T-AV-14 unavailable VM'yi, T-PW/T-AP kapsam geçişini sınar. Main dizin hata yolu ve gerçek yanlış SDK proje reddi bu fake testlerle doğrudan kapsanmaz; kaynak incelemesi olarak kaydedilir. İlk DEV-001 ve son DEV-009 sonuçları farklı sürümlerin tarihsel kanıtıdır.

## Kapsam dışı ve modül ilişkileri

Ev/davet/role adaptörleri ve native link başlangıçta bağlıdır; kendi davranış sözleşmesi [ev modülündedir](ev-davet.md). Ortak görev/ürün backend’i, Storage/push, Android Firebase ve mağaza yayını bu modülün mevcut çıktısı değildir. [Kalıcılık](kalicilik.md), [hesap](hesap.md), [mimari](../teslim-belgeleri/03-teknik-mimari.md) ve [kurulum](../teslim-belgeleri/09-dogrulama-ve-calistirma.md) bağlantılıdır. DEV-013 dokümantasyon incelemesinde kaynak/ayar değiştirilmedi.


DEV-018: güncel main erken AppLinks→InvitationLinkHost/Inbox, SDK başarı/fallback ve UID’ye bağlı iki workspace bağlar. Evim açılana kadar household stream başlamaz; fallback eski kişisel veriyi korur. Son normal iOS kanıtı DEV-017, güncel analyze/test denetimi DEV-018’dir.
