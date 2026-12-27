# EV-42 — Genel UI ve kullanıcı deneyimi
DEV-044 v1.0 · Koddan önce. Kullanıcı bütün uygulama için sade, kullanıcı odaklı görsel iyileştirme istedi; HTML Evim/Bugün yalnız yardımcı referans. Özgün ders şartları → UR-01…12/DR-01/03/05/06/07/08 → mevcut kararlar esas. Para/üyelik/kalıcılık/izin/şema değişmez; 15 yapı/15 ekran aynı.

- P-EV-42.1: Ortak açık/koyu renk, okunaklı tipografi, daha sakin kart/bölüm/form ve ana/ikincil eylem dili kur. AC-42.1: ortak bileşenler ışık/koyu temada okunur; 320 genişlik/2x metinde eylemler kesilmez. AC-42.2: formların kaydet/iptal, hata/boş/bekleme ve yıkıcı onay davranışları korunur.
- P-EV-42.2: Mevcut Evim ekranını alt menüden erişilebilir yap; hesap ve davet yönlendirmelerini yeni indeksle koru. AC-42.3: Bugün/Alışveriş/Masraflar/Evim/Hesabım sırası, misafir/doğrulanmamış için hesap yönü, doğrulanmış kendi UID evine erişim. AC-42.4: ev/hesap değişiminde eski sayfa görünmez; arşiv/devir/davet/ayrılma kapıları aynıdır; yeni ekran sayılmaz.
- P-EV-42.3: Bugün gerçek kapsam adını, bekleyen/tamamlanan özetini ve görünür Yeni görev eylemini; alışveriş gerçek adetlerini göstersin. AC-42.5: filtrelenmeyen listeye sahte “yalnız bugün” sayımı veya örnek isim/tutar eklenmez; kişisel/ortak seçim korunur. AC-42.6: cihaz hatırlatma durumu gerçek model enabled/permission/ready/error ile güncellenir; izin açma çağrısı yapılmaz.
- P-EV-42.4: Hesap/Evim, masraf ve diğer ayrıntılarda ortak görsel dili uygula; masraf planlama ikincil, gerçek kayıt/ödemeler erişilir kalsın. AC-42.7: isim yanında küçük düzenleme, okunaklı üyeler/rol, Ev arşivleri/bildirim/finans filtreleri erişilir. AC-42.8: masraf tutarları/hesaplama/ödeme/iptal yetkileri, kaydetmeden önizleme ayrımı korunur.
- P-EV-42.5: UI/nav/hesap/ev/görev/alışveriş/finans/bildirim/arşiv/form hedefli regresyonu ve normal imzalı veri koruyan iOS güncellemesi. AC-42.9: ölçülmüş test/analiz/native sonuçları ile ışık/koyu/320/2x görsel kanıt; değişmeyen backend testleri gereksiz koşulmaz. AC-42.10: kaynak-test izi, referans farkı, tek kullanıcı görsel paketi ve açık kabul durumu kaydedilir; onaysız push/sonraki faz yok.

<!-- teslim-duzenleme-eki -->
## Teslim düzenleme eki
Bu ek dosyanın özgün talimatını, AC metnini, tarihini veya sonucunu değiştirmez; öğretmen şablonundaki alanları görünür kılar.

## Amaç
Genel UI ve kullanıcı deneyimi.

## Bağlam
Özgün geliştirme/değişiklik sözleşmesi; sürüm ve sonuç kaydı esas. [Ortak ürün bağlamı](BAGLAM.md) ve güncel analiz/tasarım belgeleri birlikte okunur.

## Promptlar
Dosyada yukarıda bulunan özgün sıralı kimlikler: P-EV-42.1, P-EV-42.2, P-EV-42.3, P-EV-42.4, P-EV-42.5. Yeni yürütme metni üretilmemiştir.

## Kabul kriterleri
Yukarıdaki özgün koşullar korunur: AC-EV-42.1, AC-EV-42.2, AC-EV-42.3, AC-EV-42.4, AC-EV-42.5, AC-EV-42.6, AC-EV-42.7, AC-EV-42.8, AC-EV-42.9, AC-EV-42.10. Yazım varyantları kaynak/test izinde eşleştirilir.

## Çıktılar
[Gerçek kaynak, test ve sonuç bağlantıları](../teslim-belgeleri/08-izlenebilirlik.md). [DEV-044](../dogrulama/DEV-044.md)

## Kapsam dışı
Bu düzenleme yeni ürün davranışı veya geçmiş test başarısı eklemez. Özgün kapsam sınırları ve [ortak bağlam](BAGLAM.md) geçerlidir.

## Güncel okuma eki

Sonradan eklenen açıklama. Geliştirme kaydı. Sürüm ve kapsam için bağlı DEV girdisini oku.

EV-41 sonrası beş sekmeyi Bugün, Alışveriş, Masraflar, Evim, Hesabım sırasıyla bağla. Durum sekme geçişinde korunur.

**Bağlam** · DR-01 · DR-06 · [Ortak kurallar](BAGLAM.md) · [Uygulama sırası](README.md)

**Özgün girdi** · [DEV-044](kayitlar/DEV-044-genel-ui-deneyimi.md)

| Adım | İlgili çıktı veya kontrol |
|---|---|
| P-EV-42.1 | [swift_style.dart](../../lib/app/swift_style.dart), [experience_widgets.dart](../../lib/core/presentation/experience_widgets.dart) |
| P-EV-42.2 | [evortak_app.dart](../../lib/app/evortak_app.dart) |
| P-EV-42.3 | [task_page.dart](../../lib/features/tasks/presentation/task_page.dart) |
| P-EV-42.4 | [account_page.dart](../../lib/features/account/presentation/account_page.dart), [expense_detail_page.dart](../../lib/features/expenses/presentation/expense_detail_page.dart) |
| P-EV-42.5 | [experience_ui_test.dart](../../test/experience_ui_test.dart) |

**Doğrulama** · [AC ve kanıt tablosu](../teslim-belgeleri/08-izlenebilirlik.md) · [DEV-044](../dogrulama/DEV-044.md)


## Güncel kullanım / okuma eki · Sıralı uygulama ve sınır kontrolü

**P-EV-42.1**
1. BAGLAM renklerini ortak temada uygula. Açık ve koyu temada başlık, tutar ve hata metni arka plandan ayırt edilsin.
2. Her formda kaydetme ve iptal eylemlerini belirginleştir. 320 px genişlikte 2× yazıyla taşma hatası veya kesilmiş işlem adı olmasın.
3. Uzun başlık ve klavye açıkken son alana ve kaydetmeye kaydırarak eriş. İptal sıfır yazma üretsin.
4. Bekleyen işlemde çift dokunma ikinci yazı üretmesin. Ret halinde girişler korunsun. Yıkıcı işlem açık onay olmadan başlamasın.

Tema değişikliğinde rol kapılarını kaldırma. Ana listede sahte sayaç veya örnek tutar gösterme.
