# DEV-002 — Mevcut ekranları Swift görünümüne uyarlama

Hazırlama: 17 Aralık 2026 · Tür: arayüz uyarlama ve regresyon · Hazırlayan: asistan.
Durum: uygulandı; analiz, 23 test ve iOS simülatör build/açılış doğrulandı. Referans: gereksinimler v0.4, aktarım planı v0.1, DEV-001 kodu.

## Gerçek teknik görev

DEV-001'de sadeleştirilmiş olan görev/alışveriş arayüzlerini, mevcut Swift ContentView, HomeTaskCard, ShoppingView, TaskEditorView ve ShoppingEditorView düzenlerine göre yeniden oluştur. Yeni tasarım üretme. Üst boşluk, 24 piksel içerik, Swift renkleri, Merhaba başlığı, alan seçimi, yumuşak mavi özet kartı, bölüm tipografisi, beyaz yuvarlak görev kartları ve liste içi tam genişlik Yeni görev düğmesini koru. Material 3 yüzen düğme ve büyük kapsüllü alt navigasyonu kaldır; Swift'in sade iOS alt sekme görünümüne uy. Alışveriş ve editörlerde iOS gruplu liste/form düzenini koru.

Mevcut kişisel JSON kayıtlarını ve alan kurallarını değiştirme veya sıfırlama. Evimiz seçilirse henüz backend'i olmayan alanı kişisel verilerle doldurma; ortak yazmayı açma. Hesap/ev/davet ve gerçek bildirimler bu görsel uyarlamayla tamamlanmış sayılmaz; eksikler aktarım planında kalsın. Sahte hesap/üye/örnek veri oluşturma. Genel görsel benzerlik ile tam işlevsel eşliği ayır.

Gerçek kişisel görev ve alışveriş işlemleri korunmalı. Formlarda iptal/kaydet akışı, hatada açık kalma, loading/error/empty, küçük ekran ve büyük metin davranışı çalışmalı. Var olan widget akışlarını yeni gerçek kontrol/semantiklere uyarla; alan/depolama testlerini koru. Ortak alana geçince kişisel kaydın görünmemesi/yazılamaması ve geri dönünce korunması için anlamlı regresyon ekle. Analiz/test/iOS build çalıştır; yeni ekranı simülatörde görsel olarak incele. Swift kaynakları ve canlı veritabanı salt okunur kalacak. Uzak push/deploy yapma.

## Sonuç ve doğrulama

`lib/app/swift_style.dart`, uygulama teması/alt sekmeleri, ortak RecordPage ve görev/alışveriş ekran/editörleri güncellendi. Mevcut JSON veri modeli, repository ve iş kuralları korunmuştur. `cupertino_icons` eklendi. Gerçek sonuçlar [DEV-002 doğrulamasında](../../dogrulama/DEV-002.md), görsel sözleşme [ekran belgesinde](../../teslim-belgeleri/05-ekranlar-ve-akislar.md) tutulur. Tam Swift işlevsel eşliği henüz tamamlanmadı. Commit/push yapılmadı.

## Widget regresyon düzeltme talimatı

Yeni iOS formu boş alan için Ekle düğmesini devre dışı bırakıyor ve kullanıcı girişi sonrası durum bir sonraki karede güncelleniyor. Testte metin girişinden/kaydırmadan sonra kareyi bekle, yeni gerçek kontrolleri kullan ve tooltip aramasında RawTooltip yerine IconButton'ı seç. Veri/iş kurallarını bu test hataları için değiştirme. Aynı regresyonları yeniden çalıştır.
