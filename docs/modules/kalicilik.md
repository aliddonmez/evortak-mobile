# EvOrtak — Kalıcılık ve hesap kaynağı

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [BAGLAM.md](../prompts/BAGLAM.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

Sürüm: 1.0 · 18 Aralık 2026 · Mevcut koddan geriye dönük tamamlanmış modül sözleşmesi. UR-01/04/06; EV-03.

## Repository ve zarf

RecordRepository<T> load/save sözleşmesi; JsonFileRepository<T> decode/encode callback'leri kullanır. JSON zarfı `{"version":1,"records":[]}`. Model dönüşümü veya sürüm kontrolü başarısızsa bütün yükleme hata verir. Kısmi bozuk kayıtlar atılıp kalanlar üzerine kaydedilmez.

## Okuma ve yazma sırası

1. Ana dosya varsa onu oku; yoksa `.bak` dosyasına bak. İkisi de yoksa ilk kullanım için boş liste.
2. Map, version=1, records=List ve her record Map olmalı. Mevcut bozuk ana dosyada yedeğe sessiz geçilmez.
3. Yazmada JSON'u `.tmp` dosyasına flush ederek yaz; eski ana dosya varsa `.bak` olarak yeniden adlandır.
4. Geçici dosyayı ana dosya yap. Bu son adım hatalıysa yedeği geri adlandırıp hatayı ilet.
5. Başarıdan sonra yedek temizliğinin başarısızlığı, gerçekleşmiş kaydı başarısız göstermez.

Bu süreç tek uygulama içindir. Birden fazla süreç veya cihaz için transaction/idempotency garantisi değildir. Şema değişikliğinde mevcut kayıt örnekleriyle göç, rollback ve eski sürüm okuma testleri ayrıca gerekir.

## ViewModel durum makinesi

| Durum | Sunum | Yazma |
|---|---|---|
| load bekliyor | busy=true; loading | Kapalı |
| load başarılı/boş | loaded=true; liste/empty | Açık |
| load hata | loaded=false; error/retry | Kapalı; eski dosya korunur |
| change bekliyor | busy=true | İkinci işlem kapalı |
| save başarılı | Yeni liste yayınlanır | Tekrar açılır |
| transform/save hata | FormatException mesajı veya genel kayıt hatası | Önceki görünür liste korunur; tekrar denenebilir |
| disposed | Bildirim yok | Yeni işlem reddedilir |

## Oturum kapsamı

Application support kökü altında guest/tasks-v1.json ve guest/shopping-v1.json; hesap için accounts/<base64url UID>/ karşılıkları. UID kodlaması dosya yolu güvenliği içindir, kriptografi değildir. PersonalWorkspace yeni modelleri birlikte seçer; eskiyi dispose eder. SessionApp UID key'iyle Navigator/form ağacını değiştirir, alt sekme seçimini korur. Başlamış eski yazı eski dosyasına bağlıdır; yeni hesabın yoluna yönlendirilmez. Oturum belirsizse eski veri gizlenir. Misafir dosyası otomatik içe aktarılmaz.

## Kabul ve çıktılar

[JSON repository](../../lib/core/data/json_file_repository.dart), [RecordViewModel](../../lib/core/application/record_view_model.dart), [PersonalWorkspace](../../lib/app/personal_workspace.dart), [SessionApp](../../lib/app/session_app.dart). AC-EV-03.1…7; gerçek dosya/yedek/bozuk sürüm/A-B-guest testleri [eşleştirmede](../teslim-belgeleri/08-izlenebilirlik.md). Son önceki 52 test DEV-009 kanıtıdır. Bulut eşitleme ve Firestore Security Rules bu modülün mevcut garantisi değildir.


[Veri modeli](../teslim-belgeleri/04-veri-modeli.md) · [Yetki](../teslim-belgeleri/06-yetkilendirme.md) · [Kabul matrisi](../teslim-belgeleri/12-pdd-denetimi.md) · [Belge kapsamı](../teslim-belgeleri/07-pdd-calisma-kurallari.md)
