# EV-46 — Fişi görünür ve kolay erişilir yap
DEV-048 v1.0 · Koddan önce. Kullanıcı DEV-047 fiş manuel testlerini geçti bildirdi; bu tur önerilen üç UI akışını yetkilendirdi. UR-07/09, DR-05…08, hocanın küçük PDD/AC yöntemi, mevcut MVVM+Repository ve HTML yardımcı hiyerarşisi esas. Fiş/para/sahiplik/1MiB/500 rezervasyon sözleşmesi EV-45 aynı.16 yapı/15 ekran; yeni iş yapısı/ekran yok.

## P-EV-46.1 — Ayrıntı fiş kartı
Fiş kartını masraf başlık/tutarından hemen sonra getir. Projeye uygun ikon, hafif vurgu ve tek belirgin ana eylem: yoksa creator için Fiş ekle, hazırsa Fişi görüntüle. Büyük ikincil kaldır/yenile eylemlerini başlıktaki küçük erişilebilir seçeneklere al. Dosya yalnız açık kullanıcı eylemiyle indirilir; otomatik thumbnail yok. Hata/bekleyen/kapsam kaybı ve arşiv salt okunur korunur.
- AC-46.1: gerçek fiş kartı ilk özetin altında; aynı creator/üye/arşiv yetkileri. Kaldır seçenek→açık onay/vazgeç; gider/para değişmez.
- AC-46.2: 320px/2x, uzun hata, açık/koyu görünüm, erişilebilir etiket/dokunma; görsel indirmesi yalnız basınca, kapsam kaybında önizleme temizlenir.

## P-EV-46.2 — Kaydet sonrası isteğe bağlı fiş
Yalnız yeni masraf formunda, fiş capability'si olan üretim kaynağında opsiyonel “Kaydettikten sonra fiş ekle”. Varsayılan kapalı; geçici form tercihidir, gider payload'una ek alan değildir. Başarılı server ACK'den sonra bir defa ayrıntıya geç ve fiş seçiciyi aç. Hata/iptal/scope değişiminde açılmaz. Seçici iptali masrafı geri almaz; tekrar masraf yaratmaz. Eski düzenle/boş dönem akışı ve String ID route sonucu korunur.
- AC-46.3: seçili/yok/iptal/hata; ACK öncesi dosya isteği yok; kayıt tek, payload aynı, String sonuç aynı.
- AC-46.4: geç tamamlanan kayıt/picker ve hesap/ev kaybı eski kapsama rota/yükleme başlatmaz; kullanıcı geri dönüp yeniden açınca seçici kendiliğinden tekrarlanmaz.

## P-EV-46.3 — Liste fiş işareti / maliyet
Ayrı domain ReceiptBadgeSource capability; repository tek `expenseReceipts.where(status==ready).limit(500).snapshots()` aboneliğiyle yalnız geçerli gerçek hazır fişlerin gider ID kümesini verir. Koleksiyon bir ev altında; Firestore list yalnız aktif verified member + limit1…500 + ready filtresi. Arşiv koleksiyon listesi açılmaz. Yeni alan/para kaynağı/indeks yok (tek status indeksi).500, mevcut proje toplam rezervasyon tavanıdır; keyfi sınırsız tarama yok. Görseller indirilmez; fişi olmayan her gider için boş belge okuması yok. İlk abonelik hazır fiş belgeleri kadar Firestore okuması getirir (boş sorgunun da minimum maliyeti vardır); “ücretsiz/sıfır maliyet” iddiası yok. Tek abonelik state boyunca sabit, dispose/kapsam kaybında iptal. Hata/bilinmeyen durumda simge yok, “fiş yok” iddiası değil.
- AC-46.5: yalnız ready kayıt için küçük fiş simgesi/etiket; tutar/sıralama/masrafa gitme aynı. Tek abonelik, rebuild'de yeniden sorgu ve otomatik image download yok.
- AC-46.6: doğrudan demo backend üye ready+limit sorgusuna izin verir; outsiders/unverified/limitsiz/over500/filtresiz/pending/archive reddedilir. Tekil get ve mevcut fiş yazı korumaları sürer.

## P-EV-46.4 — Hedefli kanıt ve teslim
- AC-46.7: fiş domain/VM/UI, finans form/ayrıntı/liste ve yeni sorgunun rules testleri + eski80 fiş izin/ret lifecycle regresyonu; analiz, normal imzalı iOS/kaldırmadan güncelleme/veri hash. Ortak para algoritması değişmediği için tüm uygulama/finans göç/OS testi tekrar yok. Canlı rules kaynak farkı yalnız receipt list; onaylı proje/Iowa, kayıt silme yok.
- AC-46.8: gerçek kaynak→test izi, kullanıcı önceki kabulü, yeni kısa tek görsel/akış paketi. Kullanıcı sonucu beklenir; sonraki modül ve onaysız commit/push yok.
