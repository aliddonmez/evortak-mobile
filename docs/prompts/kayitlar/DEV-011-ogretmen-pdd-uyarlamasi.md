# DEV-011 — Öğretmenin Flutter PDD örneğini inceleme ve uyarlama

Hazırlanma/uygulanma: 18 Aralık 2026 · Hazırlayan: asistan · Tür: analiz/tasarım ve dokümantasyon · Durum: belge uyarlaması uygulandı; kontrol sonucu ayrı kayıtta.

## Gerçek kullanıcı isteği ve kullanılan teknik çerçeve

Kullanıcının teknik isteği: “hoca yenı sey atmıs onu cok detyalı ıncele ve bızım projedekı pdd mantıgını da buna gore yapalım refereans alalım”. Sağlanan kaynak `flutter_pdp.zip` ve öğretmenin PDD duyurusu ekranıdır.

Bu görevde kullanılan teknik çerçeve: Arşivi çalıştırmadan ve gereksiz build/cache verisini açmadan prompt rehberi, bütün konu belgeleri, kaynak ve testleri incele. EvOrtak'ın mevcut gereksinim, mimari, gerçek DEV geçmişi ve doğrulamalarını karşılaştır. Öğretmenin amaç/bağlam/sıralı dar prompt/ölçülebilir AC/kapsam dışı/çıktı yöntemini özgün EvOrtak kümelerine uyarla. Mevcut davranış için sonradan hazırlanan metni gerçek tarihle geriye dönük etiketle; eski gerçek promptları ve test kayıtlarını değiştirme. Veri/yetki belgelerindeki boşlukları mevcut/planlı ayrımıyla doldur. Gerçek dosya/test bağlantıları ve güncel belge rehberi oluştur. Uygulama kodunu, ayarlarını, mevcut kayıtları veya Swift projesini değiştirme; uygulama testi geçmişi uydurma. ZIP ve üçüncü kişi kaynaklarını teslim içine kopyalama. Bağlantı/kimlik/tutarlılık ve korunan dosya hash kontrolleriyle doğrula.

Bu bir uygulama kodlama promptu değildir. EV-01…11 sürüm 1.0 bu analizin **çıktısıdır**; bu görevden önce kullanılmış alt promptlar değildir. Dayanaklar: DR-07/08, PDD kuralları önce v0.2, gereksinimler v0.6 ve DEV-001…010 mevcut kayıtları. Yeni güncel PDD akışı v0.3'tür.

## Çıktı ve inceleme

Öğretmen örneği 11 konu, 32 alt prompt, 35 AC, 23 kaynak ve 4 test dosyasıyla incelendi. Örnek backend/auth/kalıcı depoyu kapsam dışı bırakır; bu sınırlama EvOrtak'ın ders şartlarına uygulanmadı. 11 EvOrtak kümesi, 24 alt prompt ve 39 AC üretildi; kod/test eşleştirmesine mevcut 52 test tanımı eklendi. EV-09 taslak, EV-11 engelli kaldı. Eski kaynaklara P/AC yorumları eklenmedi.

[İnceleme](../../onceki-belgeler/PDD-ORNEK-INCELEMESI.md), [kümeler](KUME-DIZINI-onceki.md), [veri](../../onceki-belgeler/04-veri-modeli.md), [yetki](../../onceki-belgeler/06-yetkilendirme.md), [eşleştirme](../../onceki-belgeler/PDD-ESLESTIRME.md), [kontrol](../../dogrulama/DEV-011.md). AGENTS, rehberler, şablon ve güncel izlenebilirlik uyarlandı. Commit/push/deploy yapılmadı.

Hesap canlı kabulü tamamlanmadı; mail Firebase engeli çözülmedi; ortak backend/15+15 şartı tamamlanmadı. Yeni sözleşme geçmiş testleri tekrar çalıştırılmış yapmaz.
