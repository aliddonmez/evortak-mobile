# DEV-013 — Flutter PDD belgelerinin tam şart ve örnek denetimi

18 Aralık 2026 · Hazırlayan: asistan · Tür: belge analizi, geriye dönük Flutter tasarım/prompt tamamlama · Durum: uygulandı; kontrol sonucu ayrı kayıtta.

## Gerçek kullanıcı talimatı

“tamam o zaman mevcut belgelerin hepsini hocanın şartlarına ve örneğine göre kontrol et, fluttera taşıdığımız kısımların belgelerini baştan itibaren eksiksiz tamamla”

Bağlam: Kullanıcı öğretmene Swift→Flutter geçişini bildirdiğini ve öğretmenin Flutter projesinin başlangıcından itibaren tam PDD belge istediğini açıkladı. Ana doküman Swift referans listesi değil, gerçek Flutter geliştirme sözleşmesi olmalıdır. Geriye dönük hazırlama izni gerçek tarih/süreç ayrımını kaldırmaz.

## Uygulanan teknik çerçeve

İlk iki proje duyurusu, kullanıcının proje kuralları/AGENTS ve öğretmen flutter_pdp.zip prompt rehberi/örnekleriyle mevcut bütün Markdown belgelerini denetle. Mevcut Flutter kaynaklarını, bütün test assertion'larını ve eski DEV sonuçlarını incele. Flutter proje başlangıcı, model/validasyon, repository/persistans, görev/ürün UI, SDK ve hesap fazlarını baştan sırala. Her modülde amaç/kapsam/model/API/ekran/iş kuralı/yetki/hata/bağımlılık/test/standart alanlarını tamamla. Küçük sıralı prompt, ölçülebilir AC ve çıktı yollarını somutlaştır. Her AC'yi gerçek kod/test satırı veya açık kontrol türüne bağla. Eski aşama açıklamalarını güncel bilgiyle çeliştirmeden uzlaştır. Swift'te kalmış özellikler ve yeni ürün planı gerçek Flutter çıktısından ayrı dursun. Test/cihaz/online sonucu uydurma. Uygulama kodu/ayar/veri ve eski gerçek DEV kayıtlarını değiştirme. Yerel link, kimlik, envanter, Markdown ve hash kontrolleri yap; yeni uygulama koşumu yapılmadıysa belirt.

## Referans sürümler ve çıktı

Başlangıçta 02 v0.7, 03 v0.5, 04 v0.2, 05 v0.4, 06 v0.2, 07 v0.4 ve 14 küme/32 P/51 AC vardı. Kaynaklar: bütün mevcut Flutter lib/test dosyaları, paket/kurulum bilgisi, DEV-001…012 ve öğretmen 32 P/35 AC örneği. Güncel sözleşmeler geriye dönük v1.1; yeni EV-00 v1.0. Kullanılan somut görev bu kayıttaki metindir; yeniden oluşturulan P metinlerinin geçmişte aynen kullanıldığı iddia edilmez.

Çıktı: [Flutter başlangıç rehberi](../../teslim-belgeleri/07-pdd-calisma-kurallari.md), [bütün şartların denetimi](../../teslim-belgeleri/12-pdd-denetimi.md), EV-00 + genişletilmiş Flutter kümeleri, 8 modül (5 mevcut Flutter/3 kaynak eki), güncel mimari/veri/UI/erişim/kurulum/rehberler, her AC için tekil eşleştirme, 26 lib dosyası ve 52 test tanımının tam envanteri.

## Doğrulama ve sınır

[DEV-013 kontrol sonucu](../../dogrulama/DEV-013.md). Bu iş dokümantasyondur; flutter analyze/test/build veya canlı Firebase/cihaz kontrolü yeniden yapılmadı. Son önceki uygulama kanıtı DEV-009. K-01…12 koşulları ve eski gerçek DEV kayıtları korunur. Yeni schema, Auth ayarı, kullanıcı verisi, Git commit/push veya deploy yok.
