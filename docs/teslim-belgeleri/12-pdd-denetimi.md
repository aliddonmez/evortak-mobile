# EvOrtak — PDD, kaynak ve kanıt denetimi

## Güncel Doğrulama ve Kabul Durumu

> **Güncel kullanım / okuma eki** · 27 Aralık 2026 · Commit `745933a` + çalışma dizini. Bu özet o günün koşumlarını esas alır.

| Kontrol | Sonuç | Kanıt türü |
|---|---|---|
| Flutter statik analiz | 0 bulgu | `flutter analyze --no-pub` |
| Tam Flutter test paketi | 390 geçti / 0 başarısız / 5 atlandı | `flutter test --no-pub` çıktısı. Beş wire testi bu koşumda atlandı. |
| Gerçek Dart wire testleri | 5/5 geçti | `--dart-define=TASK_WIRE_BACKEND=true` ile ayrı otomatik koşum. 390 sayısına eklenmedi. |
| Firestore ve Storage kuralları | 1.588/1.588 geçti | Yerel `demo-evortak` emülatörlerinde 17 betik. 40 PDF backend kontrolü toplama dahil, ayrıca eklenmedi. |
| PDFKit | 8/8 geçti | macOS üzerinde yerel PDF ayrıştırıcısı |
| Finans V2 sınır testi | 1.500 işlem geçti, 15,94 sn | 500 ödeme ve 1.000 geçmiş kaydı |
| İmzalı iOS simülatör derlemesi (Debug) | Derleme ve `codesign --verify --deep --strict` geçti | `CODE_SIGNING_ALLOWED=YES`. Bundle ve Keychain grubu `com.evortak.evortakMobile`, Firebase projesi `evortak-flutter`. |
| Gerçek iPhone fatura alarmı, Türkiye saatiyle 10.00 | Geçti | Kullanıcı bildirimi |
| Bağımsız yeniden üretim denemesi | Henüz yapılmadı | Benzerlik ölçülmedi. |

Flutter’ın geçti olarak saydığı 390 testten üçü, isteğe bağlı görsel yakalama için gereken `EVORTAK_UI_CAPTURE`, `EVORTAK_DETAIL_CAPTURE` ve `EVORTAK_HOME_CAPTURE` bayrakları kapalı olduğu için erken döndü. Bu üç görsel kontrol yapılmış sayılmadı.

Storage günlüğündeki üç null uyarısı beklenen ret senaryolarıyla uyumlu ve düşük önemlidir. Her uyarı belirli bir isteğe kesin bağlanamadı.

**DR-01…DR-08 denetimi** · 6 geçti, 2 uyarı, 0 kaldı. DR-01…DR-06 geçti. Eski arşive 0 aktif dosya bağımlılığı bulundu.

- **DR-07 · Uyarı.** Geriye dönük hazırlanan kayıtlar açıkça etiketli. Her promptun koddan önce yazıldığı bağımsız olarak doğrulanamıyor.
- **DR-08 · Uyarı.** Üç ölçütün kanıtı kısmi. `AC-EV-31.1` için negatif tutar giriş katmanında sınandı. `AC-EV-38.10` için boş durum ayrı sınanmadı. `AC-47.5` için gerçek cihazda PDF kaydırma ve yakınlaştırma ayrı ayrı raporlanmadı.

## PDD kapsamı
Tek ana prompt bankası `docs/prompts/` ve kaynak/testte kullanılan özgün P-EV/AC kimlikleridir. 50 özgün küme, 188 küçük P ve 333 özgün AC kimliği korunur. 51 gerçek DEV girdisi aynı bankanın `kayitlar/` bölümündedir; bunlar ikinci aktif sözleşme seti değildir.

Öğretmenin örnek yöntemi: amaç, bağlam, sıralı küçük promptlar, ölçülebilir AC, çıktı ve kapsam dışı; kod değişmeden ilgili sözleşmenin güncellenmesi; analiz/test ve gerçek sonuç izi. Özgün kompakt kümelerde eksik şablon başlıkları açık bir teslim düzenleme ekiyle tamamlandı. Bu ekler eski tarihli talimat veya test sonucu diye sunulmaz. Başlangıç sözleşmeleri, yardımcı kapsam referansları ve koddan önce hazırlanmış değişiklikler kendi özgün niteliğiyle ayrılır.

## Düzeltilen düzen sorunu
İkinci bir aktif P-FL seti kaldırıldı. Özgün metinleri ve önceki eşleştirme raporları önceki belgeler arşivinde korundu; gerekli ürün ayrıntıları tek bankanın BAGLAM belgesine alındı. Aktif gereksinim/veri/ekran belgeleri ve 08 matrisi gerçek EV bankasına yönelir. Kod/testte numara değişmedi. Özgün DEV metni, prompt gövdesi, AC koşulu ve test sonucu değiştirilmedi; taşımalarda göreli link hedefleri güncellendi.

## Ders kapıları

**Güncel kullanım / okuma eki** · Envanter 15 farklı kullanıcı amacını sayar. E02 Görev ve E04 Ürün, [showModalBottomSheet](../../lib/app/swift_style.dart#L101) üzerinden açılan bağımsız veri giriş formlarıdır. Her biri doğrulama, kaydetme ve vazgeçme sorumluluğu taşır. Yeni/düzenle varyantları, onay panelleri, zoom ve rol farkları ek ekran sayılmaz. [Ev ayarları ve Ev davetleri](../../lib/features/household/presentation/household_page.dart#L507) ayrı rotalardır ve E06 kapsamında kalır.

- **E14** · Evim → Ev ayarları → Yönetici devri.
- **Yönetici** · Birden fazla üyede Evim → Ev ayarları → Evi sil. Son üye ve arşiv özelliği etkinse Evim → Ev ayarları → Evi arşivle. Açık finans kapanışı engeller.

| Kapı | Mevcut kanıt ve sınır |
|---|---|
| DR-01 Flutter/iOS | Gerçek Flutter kaynağı ve kayıtlı imzalı mobil koşular; Android tam kabulü yok |
| DR-02 ≥15 yapı | 16 anlamlı repository/rules iş yapısı; state/proof/kota ayrı yapı sayılmaz |
| DR-03 ≥15 ekran | 15 kullanıcı amacı; form/route kaynağı var, iki bağımsız modal form dahil, zoom ve rol varyantları hariç |
| DR-04 Online CRUD | Auth/Firestore/Storage adaptörleri ve kayıtlı backend kontrolleri; bu belge turunda canlı işlem yok |
| DR-05 Yetki/rol | Üye/owner, ev/sahiplik/taraf sınırları ve doğrudan ret testleri; yalnız buton gizleme değil |
| DR-06 UI durumları | Loading/error/empty/retry ve 320px/2x assertion'ları; yeni cihaz testi yapılmadı |
| DR-07 Önce PDD | Gerçek DEV/sözleşme sürümleri mevcut. Sonradan uzlaştırılmış metin, geçmişte koddan önce kullanılmış sayılmaz; toplu Git commiti tek başına zaman sırasını kanıtlamaz |
| DR-08 İz | 08 tablosunda test, kaynak incelemesi, süreç ve geçmiş bağlantıları ayrı gösterilir. Tüm koşulların geçtiği sonucu çıkarılamaz. |

## Tarihsel Koşum ve Belge Kayıtları

> **Güncel kullanım / okuma eki** · Aşağıdaki sonuçlar ve bekleyen maddeler kendi kayıt anını gösterir. Son durum için en üstteki tabloyu kullan.

### Gerçek kabul durumu
Son kaynak gönderimi `62e7c10` için 8 dosyada 60 hedefli Flutter testi ve statik analiz geçti. Bu sayı tam final regresyonu değildir. Kullanıcı görev/alışveriş ve finans/devir iki cihaz kontrollerini, gerçek iPhone görev alarmı/iptali ve görsel/PDF kontrollerini geçti bildirdi. Fatura alarmının Türkiye 10.00 gerçek teslimi kayıtta bekliyor. Ayrı davet/arşiv/üyelik ve native link/paylaşım koşulları otomatik kapanmaz. Eski görev kaybolması tekrar etmedi bildirilmiştir; kesin neden kanıtlanmış sayılmaz.

Bu belge düzenlemesinde yeni Flutter/backend/cihaz testi, iOS derlemesi, deploy veya GitHub gönderimi yapılmadı. Kod/test/rules ve kişisel iOS imza/biçim farkları korunur. Gemini/yeniden üretim denemeleri proje dışındadır.

### Çalıştırma ve süreç sınırı
Runtime beklenen Firebase proje kimliğini denetler; emülatör ayrı test araçları ortamıdır. Eksik yerel seçenek dosyası derlemeyi engeller. Beş wire dosyasının özel bayrakla çalıştığı 09'da açıklanır; atlanan test geçti sayılmaz. Yeni düzen geçmişteki bütün adımların bağımsız zaman sırası kanıtı yerine geçmez; yeni değişiklikte önce ilgili P/AC sürümü hazırlanır.

[Gerçek kaynak/test matrisi](08-izlenebilirlik.md) · [Tek ana banka](../prompts/README.md) · [Gerçek DEV-051 sonucu](../dogrulama/DEV-051.md). Önceki raporların tam metni önceki belgeler arşivindedir.

### Sonradan eklenen içerik denetimi

Önceki dizin kontrolü bağlantıların açıldığını denetliyordu. Bu turda 56 ürün koşulu ilgili EV kümelerine, 188 küçük adım çıktılara veya tarihsel kapsamına bağlandı. 333 özgün kabul ölçütünün kontrol türleri aşağıdadır.

| Tür | Satır | Anlamı |
|---|---:|---|
| Etiketli test | 145 | Testteki özgün kimlik üzerinden iz |
| Test kapsamı | 110 | Davranış ile eşleştirilen kontrol. Koşulun tamamını karşıladığı ayrıca incelenir |
| İnceleme | 9 | Kaynak, yapılandırma veya ekran incelemesi |
| Süreç | 44 | Aşama kaydı, test koşumu, kullanıcı veya yayın kanıtı |
| Manuel | 4 | Kullanıcı veya cihaz kaydına başvurulur |
| Geçmiş | 21 | Taslak, referans veya aşama planı |

Bu sayılar test sonucu veya açık iş adedi değildir. Bir ölçüt birden fazla kontrol gerektirebilir. Örneğin AC-EV-04.1 için [boş ve geçerli başlık](../../test/personal_flows_test.dart#L73), AC-EV-17.2 için [geçersiz ürün paketi](../../tool/check_shopping_rules.py#L24) incelenir.

#### O aşamada açık kabul listesi

- Türkiye saatiyle 10.00 fatura alarmının gerçek teslimini yetkili ödeyen cihazında gözle. Görev alarmı sonucu bunu kapatmaz.
- Davet bağlantısının soğuk ve açık uygulamada karşılanması, yerel paylaşım, üyelik ve arşiv yarışlarını yalnız ilgili cihaz veya iki oturum kaydı varsa kapat.
- Tam final regresyonu, beş koşullu adaptör testi ve backend doğrulamasını teslim sürümü için ayrı kaydet. Önceki 60 hedefli test bu koşumun yerine geçmez.
- Önceki görev kaybolması tekrar bildirilmedi. Kesin neden doğrulanmadı. EV-49 sonucu yalnız eşzamanlı liste toparlanmasını kapsar.
- Bağımsız yeniden üretim bu belge denetiminde çalıştırılmadı. Tarihsel sıralamanın tamamı ve sayısal benzerlik doğrulanmış kabul edilmez.

#### Belge bütünlüğü

Bu turda 50 EV dosyasının önceki içeriği korundu, her birinin sonuna güncel okuma eki eklendi. 188 özgün prompt ve 333 kabul kimliği kaynak metinle karşılaştırıldı. 145 etiketli test satırında kimlik ile test başlığı eşleştirildi. Yerel bağlantı ve satır hedefleri, 51 DEV girdisi, uygulama dosyaları ve geçmiş sonuçlar kontrol edildi. Bu statik kontrol uygulama çalıştırma sonucu üretmez.

### 26 Aralık 2026 — Sonradan eklenen doğrulama kaydı

**Tam Flutter koşumu başarısız.** 19.17–19.20 (Türkiye, UTC+3) · Git HEAD `62e7c10` · macOS 27.0.1 arm64 · Flutter 3.47.6 stable · Dart 3.13.5 · Python 3.13.5 · Firebase CLI 16.0.1 · OpenJDK 26.0.1. Bu ek geçmiş DEV sonuçlarını korur.

| Kanıt | Güncel durum |
|---|---|
| Statik analiz | `flutter analyze --no-pub` çıkış 0, bulgu yok. |
| Flutter | 395 toplam, 390 çalıştı, 388 geçti, 2 başarısız, 5 atlandı. Hedefli tekrarda 3 geçti, aynı 2 hata sürdü. |
| Açık kabul ölçütleri | AC-EV-33.2/3 “Evi sil” ve AC-EV-38.10 “Yönetici devri” ekranına giriş adımlarında `Bad state: No element`. Bu iki senaryo için tekrar doğrulama gerekli. |
| Yerel Firebase | `demo-evortak` Firestore ve Storage emülatörlerinde 17/17 Python kural betiği geçti, 1.588 kontrol. Storage günlüğündeki üç null hatasının senaryolarla eşleştirilmesi açık. |
| Ayrı kabul | Beş wire testi koşul kapalı olduğu için atlandı. Gerçek iPhone'da Türkiye 10.00 fatura alarmı teslimi bekliyor. |

[Koşum ayrıntıları ve tekrar komutu](09-dogrulama-ve-calistirma.md) son bölümde yer alır. Önceki 60 hedefli test ve kullanıcı bildirimleri kendi kapsamlarında korunur. Bu koşum bağımsız yeniden üretimi veya diğer manuel kabul maddelerini kapatmaz.

### 26 Aralık 2026 — Adım 5/6 · Navigasyon güncellemesi sonrası doğrulama eki

**19.28.44–19.29.02 (Türkiye, UTC+3)** · macOS arm64, Flutter 3.47.6. Yerel çalışma ağacında `flutter test` çıkış kodu 0 ile tamamlandı. 395 testin 390'ı çalıştı, **390 geçti, 0 başarısız, 5 atlandı**. Son satır `00:15 +390 ~5: All tests passed!`

[Koşum ayrıntıları](09-dogrulama-ve-calistirma.md) son bölümde yer alır. P-EV-43.1 ile uyumlu gezinme sonrasında AC-EV-33.2/3 ve AC-EV-38.10 geçti. Önceki iki arayüz testi hatası bu koşumda kapandı. Mevcut doğrulama ve yetki kontrolleri korundu.

#### Kullanıcı tarafından ayrıca doğrulananlar

| Kontrol | Sonuç |
|---|---|
| 5 wire testi | Kullanıcı bildirimi olarak geçti |
| Gerçek iPhone’da Türkiye saatiyle 10.00 fatura alarmı | Kullanıcı bildirimi olarak geçti |

Beş wire testi bu standart koşumda atlandı. İki bildirim de kullanıcı beyanına dayanır ve 390 otomatik sonuca eklenmedi.
