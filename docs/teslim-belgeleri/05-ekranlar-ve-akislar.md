# EvOrtak — Ekranlar, gezinme ve UI/UX

> Güncel teslim eki · Bu belgedeki yönlendirme ve açıklamalar sonradan düzenlendi. Özgün geliştirme girdileri [DEV dizininde](../prompts/kayitlar/README.md) korunur.

## Beş ana sekme

Bugün → Alışveriş → Masraflar → Evim → Hesabım. IndexedStack seçili ekran/scroll durumunu korur. Hesap/ev değişimi eski alt rotaları kapatır. Alt seçim/onay, form varyantları ve belge zoom ayrı ekran sayılmaz.

## 15 ekran amacı

**Güncel kullanım / okuma eki** · Envanter 15 farklı kullanıcı amacını sayar. E02 Görev ve E04 Ürün, [showModalBottomSheet](../../lib/app/swift_style.dart#L101) üzerinden açılan bağımsız veri giriş formlarıdır. Her biri doğrulama, kaydetme ve vazgeçme sorumluluğu taşır. Yeni/düzenle varyantları, onay panelleri, zoom ve rol farkları ek ekran sayılmaz. [Ev ayarları ve Ev davetleri](../../lib/features/household/presentation/household_page.dart#L507) ayrı rotalardır ve E06 kapsamında kalır.

- **E14** · Evim → Ev ayarları → Yönetici devri.
- **Yönetici** · Birden fazla üyede Evim → Ev ayarları → Evi sil. Son üye ve arşiv özelliği etkinse Evim → Ev ayarları → Evi arşivle. Açık finans kapanışı engeller.

| Kimlik | Ekran | Giriş | İçerik ve eylemler | Prompt |
|---|---|---|---|---|
| E01 | Bugün | Alt sekme 1 | Alan segmenti, gerçek sayaç, yeni görev, tarih/sorumlu/sıra/üstlenme, ayrıntı, zil | [EV-04](../prompts/Screen/BugunScreen.md#ev-04), [EV-18](../prompts/Modules/Tasks/base.md#ev-18), [EV-19](../prompts/Modules/Tasks/authz.md#ev-19), [EV-23](../prompts/Modules/Tasks/base.md#ev-23), [EV-42](../prompts/Screen/BugunScreen.md#ev-42), [EV-49](../prompts/Modules/Core/base.md#ev-49) |
| E02 | Görev formu | Yeni görev / Düzenle | Başlık, tarih/saat, tekrar, ortak sorumlu ve sıra; Vazgeç/Ekle/Kaydet | [EV-04](../prompts/Screen/BugunScreen.md#ev-04), [EV-21](../prompts/Modules/Tasks/base.md#ev-21), [EV-23](../prompts/Modules/Tasks/base.md#ev-23), [EV-27](../prompts/Modules/Tasks/base.md#ev-27) |
| E03 | Alışveriş | Alt sekme 2 | Alan segmenti, miktar, alınacak/alınmış, claim, Yine lazım, menü | [EV-05](../prompts/Modules/Shopping/base.md#ev-05), [EV-17](../prompts/Modules/Shopping/base.md#ev-17), [EV-26](../prompts/Modules/Shopping/authz.md#ev-26) |
| E04 | Ürün formu | Yeni ürün / Düzenle | Ad/miktar, kaynak etiketi, doğrulama ve açık kaydet | [EV-05](../prompts/Modules/Shopping/base.md#ev-05), [EV-17](../prompts/Modules/Shopping/base.md#ev-17) |
| E05 | Hesabım | Alt sekme 5 | Giriş/kayıt, doğrulama, profil adı, tercihler, arşiv, cihaz, çıkış | [EV-08](../prompts/Security/Authentication.md#ev-08), [EV-25](../prompts/Modules/Account/base.md#ev-25), [EV-37](../prompts/Screen/HesabimScreen.md#ev-37), [EV-43](../prompts/Screen/EvimScreen.md#ev-43) |
| E06 | Evim | Alt sekme 4 | Ev/rol özeti, üye listesi, görünen ad, davet/ayar alt rotaları | [EV-15](../prompts/Modules/Household/base.md#ev-15), [EV-16](../prompts/Modules/Household/base.md#ev-16), [EV-43](../prompts/Screen/EvimScreen.md#ev-43) |
| E07 | Cihaz hatırlatma ayarları | Bildirim merkezinden veya merkez yoksa doğrudan Bugün zilinden | Bu hesap/bu cihaz anahtarı, izin, durum, planlanan sayı | [EV-28](../prompts/Modules/Tasks/base.md#ev-28), [EV-31](../prompts/Modules/Expenses/base.md#ev-31), [EV-37](../prompts/Screen/HesabimScreen.md#ev-37) |
| E08 | Pay hesaplayıcı | Masraflar/Evim araç satırı | Toplam, katılımcılar, eşit/özel, Hesapla; kayıt oluşturmayan sonuç | [EV-29](../prompts/Modules/Expenses/base.md#ev-29) |
| E09 | Masraflar | Alt sekme 3 | Borç/alacak, gider listesi, şablonlar, tek Kayıtlar, kişi/durum filtreleri | [EV-30](../prompts/Screen/MasraflarScreen.md#ev-30), [EV-31](../prompts/Modules/Expenses/base.md#ev-31), [EV-39](../prompts/Modules/Expenses/base.md#ev-39), [EV-40](../prompts/Screen/MasraflarScreen.md#ev-40), [EV-44](../prompts/Screen/MasraflarScreen.md#ev-44), [EV-46](../prompts/Modules/Expenses/base.md#ev-46) |
| E10 | Gider formu | Yeni masraf / Düzenle | Kategori/tutar/payer/katılımcı/pay/vade/aylık; önizleme, yalnız yeni kayıtta belge seçme tercihi | [EV-31](../prompts/Modules/Expenses/base.md#ev-31), [EV-39](../prompts/Modules/Expenses/base.md#ev-39), [EV-46](../prompts/Modules/Expenses/base.md#ev-46), [EV-47](../prompts/Modules/Expenses/base.md#ev-47) |
| E11 | Gider ayrıntısı | Gider veya ödeme bildirimi | Özet→Belge→bilgi/pay→taraf eylemleri→geçmiş | [EV-31](../prompts/Modules/Expenses/base.md#ev-31), [EV-39](../prompts/Modules/Expenses/base.md#ev-39), [EV-44](../prompts/Screen/MasraflarScreen.md#ev-44), [EV-47](../prompts/Modules/Expenses/base.md#ev-47), [EV-48](../prompts/Screen/MasraflarScreen.md#ev-48) |
| E12 | Görev ayrıntısı ve geçmiş | Görev Ayrıntılar / geçmiş girişi | Sorumluluk, plan, işlemler, gerçek gerçekleşme/geri alma | [EV-34](../prompts/Modules/Tasks/base.md#ev-34), [EV-35](../prompts/Modules/Tasks/base.md#ev-35), [EV-44](../prompts/Screen/MasraflarScreen.md#ev-44) |
| E13 | Bildirim merkezi ve tercihleri | Bugün zil / Hesabım | Olaylar, okundu/gizle/kaynak, sayfalama, görünürlük, cihaz ayarı | [EV-36](../prompts/Modules/Notifications/base.md#ev-36), [EV-37](../prompts/Screen/HesabimScreen.md#ev-37), [EV-40](../prompts/Screen/MasraflarScreen.md#ev-40) |
| E14 | Yönetici devri | Evim → Ev ayarları → Yönetici devri | Hedef, teklif, role bağlı karar, bekleyen ve son50 geçmiş | [EV-38](../prompts/Modules/Household/authz.md#ev-38) |
| E15 | Ev arşivleri | Hesabım→Ev arşivleri | Arşiv ve salt okunur kategoriler, geçmiş ve belge | [EV-41](../prompts/Modules/Household/authz.md#ev-41), [EV-45](../prompts/Modules/Expenses/authz.md#ev-45), [EV-47](../prompts/Modules/Expenses/base.md#ev-47) |

## Görsel sözleşme

 useMaterial3=false; sistem iOS fontu/Cupertino simgeleri; Türkçe locale/delegates, açık-koyu sistem teması. Renkler açık/koyu: accent #315CCE/#ADC3FF; background #F5F7FB/#141B29; card #FFFFFF/#202B3C; soft #E9EFFC/#263958; secondary #58677D/#B2BFD2; onAccent #FFFFFF/#12264F. Başlık gövdeye göre belirgin, ikincil metin silik ama okunur; varsayılan Material mor/indigo tasarımına geçme.
Yerleşim: içerik max760 mantıksal px, ana yatay kenar20–24; kart iç16–20; kart radius20, özet/hero24; bölüm arası16–20, etiket-alan arası8–10. Ana sayfa başlığı34 kalın; ayrıntı merkez başlık17 semibold; kart başlık17–20 semibold, gövde15–17, açıklama13–15. Hafif secondary alpha0.10 kenar, ağır gölge/gradyan/kalabalık chip yok. Ana buton accent dolgulu radius22, ikincil sade metin/tonlu satır, en az44 px dokunma alanı. Klavye açık form kaydırılır; alt sheet üst köşeleri28, SafeArea ve altta klavye boşluğu vardır.
Alt çubuk CupertinoTabBar/sabit IndexedStack: güneş Bugün, sepet Alışveriş, belge Masraflar, ev Evim, kişi Hesabım; seçili dolu simge/accent, diğer secondary; yükseklik50+SafeArea ve büyük yazıda uyumlu. Sekme geçişi VM/scroll'u sıfırlamaz. UID/ev değişiminde eski form/rota kapanır, seçili sekme güvenli korunur. Evimiz/Bana özel selector: soft zemin, card seçili kapsül,9 px dikey iç boşluk.
Form header: solda Vazgeç, ortada Yeni/Düzenle, sağda Ekle/Kaydet. Doğrulama açıklaması ilgili alan/eylemde. Silme/ayrılma için alttan CupertinoActionSheet, ayrı Vazgeç, destructive kırmızı. Finans Kişi/Durum filtresi eski dropdown değil, tonlu yuvarlatılmış seçim satırı→alttan işaretli liste; seçim kaynağı değiştirmez. Gerçek veri yüklenmeden sahte sıfır tutar/görev sayısı gösterme.


## Durumlar ve navigasyon kuralları
Her veri ekranı gerçek loading, empty, hata/retry, yetki kaybı ve kayıt bulunamadı durumunu taşır. Onaylanmamış local değişiklik “bekliyor”, sunucu ACK'i başarıdır. Empty durumu yeni kayıt eylemi; bozuk veride veri koruma açıklaması; erişim kaybında kişisel alana güvenli dönüş verir. Form hatası alanla ilişkilendirilir; tekrar kaydet çalışır, iptal yazmaz. Menünün görünmemesi backend yetki kontrolünün yerine geçmez.

Görev ayrıntısı silinmiş kayıtta gerçek geçmişi gösterir; işlem yapamaz. Ödeme ve bildirimden açılış güncel server üyeliğini denetler, tıklama ödeme onayı vermez. Yönetici/üye menüsü ownerID değişince yenilenir. Ev geçmişi aktif ev olmadan da erişilir. Belge tam ekran pinch/pan/çift dokunma veya PDF sayfa kaydırmasıdır; kaynak kaybında kapanır.

## Görsel kabul
390×844 ve 320 px genişlik; 2x yazı; uzun ad/tutar; açık/koyu; klavye; SafeArea ve geri navigasyon. Kart hiyerarşisi ve ana eylem korunur, görünmeyen düğme/overflow kabul edilmez. Ali/Saner/Mert sentetik örnekleri, “Mutfak temizliği”, “Süt / 2 adet”, 600,00 TL masraf aynı koşullarla karşılaştırılır.

## Ekran bazında ek kabul adımları

Her satırdaki test bir başlangıç noktasıdır. Tüm işlemler için [ölçüt tablosuna](08-izlenebilirlik.md) bak. 320 px ve iki kat yazı boyutunda klavye, geri dönüş ve uzun içerikleri ayrıca denetle.

| Ekran | Normal akış | Sınır veya hata | Kaynak ve test |
|---|---|---|---|
| E01 | Bekleyenler tarihe göre, tarihsizler sonda. Tamamlananlar en yeniden başlar. | Bekleyen yazıyı onaylanmış gösterme. Bağlantıyı yenile, geçerli listede okuma hatasını temizle. | [task_page.dart](../../lib/features/tasks/presentation/task_page.dart), [personal_flows_test.dart](../../test/personal_flows_test.dart) |
| E02 | Başlığı kırp. 1–500 UTF-16 birimi kabul et. Ortak tekrar için sıra seçimi sun. | Vazgeç yazmaz. Hata formu korur. Tamamlanmış görev düzenlenmez. | [task_editor.dart](../../lib/features/tasks/presentation/task_editor.dart), [view_models_test.dart](../../test/view_models_test.dart) |
| E03 | Alanı seç, ürün ekle ve alındı durumunu değiştir. Yine lazım aynı miktarla geri getirir. | Kişisel listeyi ortak alana taşıma. Başkasının üstlenmesini kaldırma. | [shopping_page.dart](../../lib/features/shopping/presentation/shopping_page.dart), [shared_shopping_test.dart](../../test/shared_shopping_test.dart) |
| E04 | Ürün 1–500, miktar 1–200 UTF-16 birimi. Düzenleme kimliği korur. | Klavye açıkken alanlara eriş. İptal ve hesap değişimi yazmaz. | [shopping_page.dart](../../lib/features/shopping/presentation/shopping_page.dart), [personal_flows_test.dart](../../test/personal_flows_test.dart) |
| E05 | Misafir kayıt veya giriş yapar. Hesap sahibi doğrulamayı yeniler, profilini düzenler. | Form değişiminde parola temizlenir. Çıkış iptali oturumu korur. | [account_page.dart](../../lib/features/account/presentation/account_page.dart), [account_page_test.dart](../../test/account_page_test.dart) |
| E06 | Evsiz kullanıcı daveti önizler. Üye kendi adını, yönetici ayrıca davet ve ayarları yönetir. | Önizleme daveti tüketmez. Hata aynı evde düzeltilebilir. Rol değişince menüler yenilenir. | [household_page.dart](../../lib/features/household/presentation/household_page.dart), [household_page_test.dart](../../test/household_page_test.dart) |
| E07 | Bu cihazdaki anahtarı aç, izin ve planlanan sayıyı göster. En yakın 60 isteği planla. | Red kaydı engellemez. Hesap değişince eski alarm içeriğini temizle. | [task_reminder_settings.dart](../../lib/features/reminders/presentation/task_reminder_settings.dart), [task_reminders_test.dart](../../test/task_reminders_test.dart) |
| E08 | Eşit ve özel dağılımda toplamı kuruş cinsinden göster. Borç oluşturma. | Üyeler veya girdi değişirse önizlemeyi geçersiz kıl. | [expense_planner_page.dart](../../lib/features/expenses/presentation/expense_planner_page.dart), [expense_planner_test.dart](../../test/expense_planner_test.dart) |
| E09 | Bakiye, şablon ve kayıtlar. Kişi ve durum seçimi listeyi süzer. Belge işareti hazır eke bağlıdır. | Boşta yeni masrafa yönlendir. Yetki kaybında önceki evin bakiyesi görünmez. | [expenses_page.dart](../../lib/features/expenses/presentation/expenses_page.dart), [expenses_tab_test.dart](../../test/expenses_tab_test.dart) |
| E10 | Tutar, ödeyen, katılımcı, pay ve vade gir. Seçici yalnız istenirse yeni kayıt onayından sonra bir kez açılır. | Kayıt başarısızsa seçici açılmaz. Belge iptalinde gider korunur. | [expense_editor.dart](../../lib/features/expenses/presentation/expense_editor.dart), [receipt_visibility_test.dart](../../test/receipt_visibility_test.dart) |
| E11 | Özet altında Belge kartı. Görselde yakınlaştırma, PDF sayfalarında kaydırma. Kaldırma yalnız oluşturana açık. | Vazgeç dosyayı korur. Erişim kaybında inceleme kapanır. Ödeme ile belge işlemleri ayrıdır. | [expense_detail_page.dart](../../lib/features/expenses/presentation/expense_detail_page.dart), [expense_document_test.dart](../../test/expense_document_test.dart) |
| E12 | Planlanan, üstlenen, yapan ve gerçekleşme geçmişini ayır. Geri almayı ilgili olaya bağla. | Silinen işte geçmiş okunabilir, işlem sunulmaz. Eksik eski olay üretilmez. | [task_detail_page.dart](../../lib/features/tasks/presentation/task_detail_page.dart), [task_history_detail_test.dart](../../test/task_history_detail_test.dart) |
| E13 | Okundu, gizle, geri göster ve kaynak aç. Sonraki sayfayı imleçle getir. | Yetkisiz veya silinmiş hedefe işlem yaptırma. Bildirime dokunmak ödeme onayı vermez. | [notification_page.dart](../../lib/features/notifications/presentation/notification_page.dart), [notification_test.dart](../../test/notification_test.dart) |
| E14 | Yönetici hedef seçer. Yalnız hedef kabul veya ret verir. Kabul öncesi rol değişmez. | Eski üyelikle karar verilemez. İptal sonrası yeni rol atanmaz. | [admin_transfer_page.dart](../../lib/features/admin_transfers/presentation/admin_transfer_page.dart), [admin_transfer_test.dart](../../test/admin_transfer_test.dart) |
| E15 | Hesabım üzerinden yalnız yetkili arşivlerin gerçek kaynaklarını görüntüle. | Boş veya okunamayan arşivi ayır. Yazma ve yeniden açma yok. UID değişiminde ayrıntıları temizle. | [home_archive_page.dart](../../lib/features/archives/presentation/home_archive_page.dart), [home_archive_test.dart](../../test/home_archive_test.dart) |
