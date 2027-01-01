# Hesabım

- E05 Hesabım · [EV-08](../Security/Authentication.md#ev-08) · [EV-11](../Security/Authentication.md#ev-11) · [EV-25](../Modules/Account/base.md#ev-25) · [EV-37](HesabimScreen.md#ev-37) · [EV-43](EvimScreen.md#ev-43)
- E07 Cihaz hatırlatma ayarları · [EV-14](../Modules/Tasks/base.md#ev-14) · [EV-28](../Modules/Tasks/base.md#ev-28)
- E13 Bildirim merkezi · [EV-36](../Modules/Notifications/base.md#ev-36) · [EV-37](HesabimScreen.md#ev-37) · [EV-40](MasraflarScreen.md#ev-40)

<a id="ev-37"></a>

<!-- Önceki kaynak: docs/prompts/37-hesap-bildirim-ui.md -->

# EV-37 — Hesap ve bildirim girişinin UI düzeltmesi

23 Aralık 2026 · v1.0, DEV-039 koddan önce. Kullanıcı DEV-038 testlerini geçti bildirdi; bu tur yalnız üç UI isteğidir. AGENTS, UR-01/K-01-05, UR-10/K-10-04, DR-03/07/08 ve mevcut SwiftStyle/HTML referansı korunur. Yeni veri/ekran yok; 10/13 değişmez, backend/alarm kuralları değişmez.

### P-EV-37.1 — Sade hesap kimliği
Hesabım altında yinelenen Hesabın başlığını kaldır. Adı tek satır bloğunda isim + yanında küçük Düzenle/pencil butonu göster; 44pt erişilebilir dokunma alanı, tooltip ve uzun ad/320/2x sarımı olsun. Aynı AccountNameEditor/save/iptal/UID koruması; ad repository/iş kuralı değişmez. AC-37.1/2.
### P-EV-37.2 — Görünür ve tekil bildirim girişi
Ortak NotificationEntry view bileşeniyle Hesabım'da belirgin renkli satır, Bugün zilinde unread badge ve aynı merkeze route. Yerel alarm merkez içindeki mevcut ayrı girişten açılır. Doğrulanmış inbox yoksa zil eski yerel alarm ayarını açar; misafir/verified sınırı korunur. Hesap kaybında route guard eski sayfayı gizler. AC-37.3/4.
### P-EV-37.3 — Hedefli doğrulama ve sürüm
Hesap ad editörü/iptal, ortak entry/badge/route/alarm/hesap guard ve 320/2x testleri; etkilenen mevcut hesap/alarm regresyonu + analiz. Backend değişmediğinden rules/full finans paketi/yayın yok. Normal imzalı native update ve kişisel hash; belgeler/iz güncel, kısa görsel kullanıcı kontrolü. AC-37.5.

| Kabul | Ölçülebilir sonuç |
|---|---|
| AC-EV-37.1 | Hesabın başlığı ve ayrı büyük ad düzenleme satırı yok; isim yanındaki Düzenle çalışır |
| AC-EV-37.2 | Uzun ad/320/2x taşmaz, tooltip/44pt korunur, iptal yazmaz |
| AC-EV-37.3 | Bugün zili doğrulanmış hesapta bildirim merkezini, unread badge'i gösterir; Hesabım girişi belirgin |
| AC-EV-37.4 | Aynı guarded merkez kullanılır; yerel alarm ayrı erişilir; inbox yoksa eski zil davranışı; OS/bulut tercihleri karışmaz |
| AC-EV-37.5 | Gerçek hedefli test/analiz/native/veri/belge kanıtı; yeni backend/ekran/yapı sayılmaz |

Çıktı: AccountPage/NotificationEntry/TaskPage/EvOrtakApp composition, ilgili test/docs. Genel uygulamayı baştan tasarlama, backend/OS izni/finans/Swift/Storage/ücretli servis/Git dışarıda.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Hesap ve bildirim girişinin UI düzeltmesi.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](../Rules/general_rules.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-37.1, P-EV-37.2, P-EV-37.3. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-37.1, AC-EV-37.2, AC-EV-37.3, AC-EV-37.4, AC-EV-37.5. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../../teslim-belgeleri/08-izlenebilirlik.md). [DEV-039](../../dogrulama/DEV-039.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](../Rules/general_rules.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-36 sonrası Bugün ve Hesabım aynı merkeze ulaşır. Merkez yoksa zil cihaz ayarlarını açar.

**Bağlam** · K-10-04 · [Ortak kurallar](../Rules/general_rules.md) · [Uygulama sırası](../README.md)

**Özgün girdi** · [DEV-039](../kayitlar/DEV-039-hesap-bildirim-ui.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-37.1 | [account_page.dart](../../../lib/features/account/presentation/account_page.dart) |
| P-EV-37.2 | [notification_entry.dart](../../../lib/features/notifications/presentation/notification_entry.dart) |
| P-EV-37.3 | [notification_entry_test.dart](../../../test/notification_entry_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-039](../../dogrulama/DEV-039.md)


## Güncel kullanım / okuma eki · Olumsuz kabul

Okundu işaretleme başka hesaba taşınmasın. Tercih ekranı açılınca cihaz alarmı kendiliğinden etkinleşmesin.
