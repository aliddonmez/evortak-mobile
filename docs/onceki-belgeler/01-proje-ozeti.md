# EvOrtak — Proje özeti

Sürüm: 0.6 · Güncelleme: 22 Aralık 2026 / DEV-034. Güncel ürün sırası [KALAN-PLAN](KALAN-PLAN.md); mevcut kapsamın başlangıçtan PDD belgeleri korunur.

EvOrtak, ev arkadaşlarının ortak görevlerini, alışveriş listelerini, giderlerini ve borçlarını tek yerden yönetmesini sağlayacak mobil uygulama projesidir. Kişisel alan ile evin ortak alanı ayrı tutulur.

## Kapsam

- Kayıt, giriş/çıkış, oturum ve e-posta doğrulama.
- Ev oluşturma, süreli/iptal edilebilir/tek kullanımlık davet ve yönetici/üye rolleri.
- Kişisel/ortak görevler, atama ve üstlenme, gerçek yapan ile sorumlu ayrımı, günlük/haftalık dönüşüm, erteleme ve geri alma.
- Kişisel/ortak alışveriş, miktar, alındı işareti ve yeniden ekleme.
- Gider/fatura, eşit/özel paylaştırma, kuruş tutarlılığı ve aylık tekrar.
- Kısmi ödeme bildirimi, alacaklı onayı, ret/geri çekme ve karşılıklı düzeltme.
- Fotoğraf/fiş, sahiplik ve kota; bildirim tercihleri.
- Borçla ayrılma engeli, yönetici devri, evden ayrılma ve arşiv.
- Desteklenen işlemlerde offline kuyruk, online eşitleme ve çakışma kuralları.

İş kuralları ve açık kararlar [gereksinim belgesinde](02-gereksinimler.md) tanımlanır. Tasarımda eksik kararlar tamamlanmış varsayılmaz.

## Teknoloji ve süreç kararları

Flutter/Dart kullanılıyor. İlk doğrulama platformu iOS simülatörüdür. Backend hedefi Swift canlı ortamından ayrı Firebase ortamıdır. Flutter iOS Core/Auth ve ev/üyelik/davet Firestore bağlıdır. Kişisel görev/ürünler UID yerel JSON; ortak görev/ürünler ve finans ayrı Flutter Firestore ortamına bağlıdır. Uygulama gerçek online backend ve CRUD içermeli; yönetici/üye erişim ayrımı backend tarafında da uygulanmalıdır. En az 15 anlamlı veri yapısı ve 15 farklı çalışan ekran hedefi ders şartıdır; henüz karşılanmış değildir.

Geliştirme PDD ile izlenir. Mevcut Swift kapsamı aktarılırken gerçek teknik görevler ve test sonuçları kaydedilir; kullanıcı tarafından aktarılan öğretmen izniyle mevcut kapsamın ayrıntılı belgeleri 18 Aralık 2026 tarihinde geriye dönük tamamlandı. Sonraki yeni özelliklerde gereksinim → ayrıntılı tasarım → ilgili prompt → kod incelemesi → test/kanıt sırası uygulanır. Uzun vadede App Store yayını hedeflenir; ders için Android veya iOS'tan en az birinde çalışma yeterlidir.

## Mevcut durum ve sınırlar

Kişisel ve ortak görev/alışveriş, Auth ve UID ayrımı, verified ev/üyelik/davet/yönetim, atama/üstlenme/tekrar/dönüşüm, yerel görev/fatura alarmları ve fiş hariç kalıcı masraf/ödeme uygulandı. [DEV-033](../dogrulama/DEV-033.md) son gerçek otomatik/native/yayın kanıtıdır; finans manuel kabulü bekler. Gelişmiş yönetici devri/arşiv, bildirim merkezi ve bağımsız geçmiş/finans yapıları [yeni planda](KALAN-PLAN.md) henüz uygulanmamış fazlardır. Gerçek sayı 7 online yapı/11 görünüm türü; hedef 15/15. Fiş kullanıcı kararıyla ertelendi; kart/Blaze açılmayacak. Bu plan final şartları karşılandı beyanı değildir. Başlangıç Flutter ve Swift referans belgeleri [geriye dönük tamamlanmış](GERIYE-DONUK-TAMAMLAMA.md) kalır.

Bu proje yalnız mobil ürünü ve Mobil Uygulama Geliştirme dersini kapsar. Başka dersin uygulaması ve geçmiş mobil kaynak kodu bu teslim köküne alınmaz. Banka transferi yapılmaz; ödeme bildirimi ve mutabakat yönetilir. Kesin final teslim tarihi henüz bilinmiyor.

## Değişiklik kaydı

- 16 Aralık 2026: Mevcut ürün kararlarının teslim belgelerine uygun özeti oluşturuldu. Yeni işlev eklenmedi.

- 17 Aralık 2026: DEV-001 kişisel kullanım dilimi ve iOS ilk açılış doğrulaması eklendi. Ayrıntılı durum aktarım planındadır.

- 18 Aralık 2026: DEV-012 ile eski Flutter/Swift kapsamının ayrıntılı PDD belgeleri tamamlandı; Auth güncel durumu düzeltildi.

- 18 Aralık 2026, v0.4 / DEV-013: İlk proje şartları ve öğretmen örneğiyle tüm belgeler denetlendi. Flutter başlangıçtan geliştirme zinciri, tekil AC kanıtları ve güncel kurulum/mimari uzlaştırıldı. [Şart denetimi](SARTLARA-UYGUNLUK.md).


20 Aralık v0.5 / DEV-018: güncel gerçek kapsam, yerel/bulut ayrımı ve son kanıt düzeltildi; yeni işlev eklenmedi.
