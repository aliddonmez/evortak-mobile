# FL-21 — Bütünlük, PDD izi ve teslim kabulü

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Bütün modülleri tek uygulamada doğrula; kaynak, PDD ve gerçek test sonuçlarıyla normal teslim içeriğini tamamla.

## Bağlam
Gereksinim:UR-01…12; DR-01…08. Önkoşul:FL-00…20 tamamlanmış gerçek çıktılar. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

Her P-FL ve AC-FL için kaynak dosyası, test, komut, ortam, sonuç ve eksik alanlarını taşıyan izlenebilirlik kaydı tut. D01…16 ve E01…15 envanterindeki işlevleri gerçek backend ve mobil arayüzle doğrula. Teknik state/proof/cache veya aynı ekranın varyantları bağımsız veri yapısı/ekran sayılmaz.
Prompt tabanlı uygulama geliştirme: önce ortak bağlamı, ardından FL-00…21 içindeki küçük promptları sırasıyla uygula. Önceki adımda üretilen kod sonraki adımın bağlamıdır. Geliştirme için ortak analiz belgeleri ve sıralı küçük promptlar esas alınır; üretilen kaynak ve testler bu sözleşmeyle karşılaştırılır. Her adımda kullanılan prompt kimliği/sürümü, model, tarih, değişiklik ve gözlenen sonuç kaydedilir. Ürün bilgisindeki açıklık ile SDK/cihaz/Firebase yapılandırma ihtiyacını ayır. Tanımlanmamış ürün kararını gizlice varsayıp aynı şartnameyi gerçekleştirdiğini söyleme.
Bilinen ürün sınırları korunur:kişisel veri cihazdadır; history eksikleri uydurulmaz; uzaktan push yok; PDF/native alarmlar iOS; OCR yok. Gerçek telefonda görev alarmı/fatura 10.00 ve PDF pinch, gerçek iki oturum yarışı widget taklidiyle tamamlandı sayılmaz. Ana ev/gerçek finans verisi yerine ayrı sentetik ortam kullanılır. Son teslimde prompt→kaynak→test izi, kurulum,16 anlamlı yol/15 amaç raporu ve eksikler yer alır.

## Sıralı küçük promptlar

### P-FL-21.1 — Statik katman ve sözleşme incelemesi

```text
Tüm modüllerin gerçek çıktılarını karşılaştır; domain→SDK/widget/disk, yapılandırma şifresi veya UI içindeki kural tekrarını tespit et. kaynak-çıktı referansları, indeksler, sıkı codec eski/yeni şema sürümleri, sabit UID/home ve terminal mutasyonları kontrol et. Eksik/çelişki varsa ilgili küçük promptu sürümleyip dar düzeltme yap, kanıtları silme.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-21 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-21.2 — Tam regresyon ve gerçek adapter

```text
Şimdi önemli bütünlük kapısı olarak flutter analyze ve bütün Flutter testlerini çalıştır; yalnız demo Auth/Firestore/Storage üzerinde doğrudan izin/ret/yarış ve gerçek repository transaction→rules testlerini de çalıştır. Finans için 500 ödeme/1000 olay ve 12→12 katılımcı fixture ölçeği ile Firestore işlem limitlerini, native PDF parser ve imzalı iOS derlemesini doğrula. Önceki başarılardan sayı kopyalama; atlanan/başarısızları ayrı yaz.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-21 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-21.3 — Gerçek mobil kabul

```text
Test edilmiş release sürümünü aynı bundle ile kaldırmadan kur; imza/proje ve veri korumasını doğrula. Gerçek telefon ile ikinci oturumda task/race/claim, finans 20+20/30, devir kabul/iptal yarışını ve belgeyi; gerçek OS görev/fatura 10.00 alarmını ayrıca gözle. Çalıştırılmayan aşama bekliyor kalır.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-21 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-21.4 — Normal teslim belgeleri ve son iz kontrolü

```text
Normal teslimde kaynak kod, 01…10 belgeleri, sıralı promptlar, kurulum adımları ve gerçek doğrulama kanıtlarının birbirini tutmasını kontrol et. Bütün P-FL ve AC-FL kimliklerini kaynak/test/sonuca bağla; eksik veya bekleyen kabulü açık bırak. 11-teslim-icerigi.md kapsamına göre dosyaları gözden geçir; sır, kişisel veri ve teslim kapsamı dışındaki yardımcı çalışmaları dahil etme. Gerçek test sonucu veya öğretmen onayı uydurma.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-21 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-21.1:** flutter analyze/test sonucu bu üretim koşusundan; eksik backend/OS veya başarısız test geçmiş gibi işaretlenmez.
- **AC-FL-21.2:** 16 iş varlığı/15 kullanıcı amacı gerçek çalışır; Auth alanı/proof/cache/dialog sayımı ile sayı şişirilmez.
- **AC-FL-21.3:** Geliştirme analiz belgeleri, sıralı promptlar ve kaynak/test izi üzerinden takip edilebilir; ek ürün kararları ve değişiklikler açık kaydedilir.
- **AC-FL-21.4:** Yetkisiz çapraz ev/UID, çift para, tekrar çoğalması veya arşiv yazısı kabul edilmez; başarısız veya bekleyen kontrol normal teslimde geçmiş gösterilmez.
- **AC-FL-21.5:** Gerçek cihaz/iki oturum/PDF/OS kabulleri gerçek sonuçla ayrı, release ana ekrandan açılır; öğretmenin final onayı iddia edilmez.

## Çıktılar
- `docs/teslim-belgeleri/`
- `test/`
- `tool/`
- Gerçek iOS cihaz gözlem kaydı ve platform entegrasyonu.

## Kapsam dışı
Kod/PDF/UI üretmeden başarı beyanı, gerçek servis/push için onaysız işlem.
