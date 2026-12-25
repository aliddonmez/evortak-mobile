# EvOrtak — Ekranlar, gezinme ve UI/UX

## Beş ana sekme

Bugün → Alışveriş → Masraflar → Evim → Hesabım. IndexedStack seçili ekran/scroll durumunu korur. Hesap/ev değişimi eski alt rotaları kapatır. Alt seçim/onay, form varyantları ve belge zoom ayrı ekran sayılmaz.

## 15 ekran amacı

| Kimlik | Ekran | Giriş | İçerik ve eylemler | Prompt |
|---|---|---|---|---|
| E01 | Bugün | Alt sekme 1 | Alan segmenti, gerçek sayaç, yeni görev, tarih/sorumlu/sıra/üstlenme, ayrıntı, zil | [FL-06](prompts/06-gorev-domain-ve-form.md), [FL-07](prompts/07-ortak-feed-offline-ve-yaris.md) |
| E02 | Görev formu | Yeni görev / Düzenle | Başlık, tarih/saat, tekrar, ortak sorumlu ve sıra; Vazgeç/Ekle/Kaydet | [FL-06](prompts/06-gorev-domain-ve-form.md) |
| E03 | Alışveriş | Alt sekme 2 | Alan segmenti, miktar, alınacak/alınmış, claim, Yine lazım, menü | [FL-09](prompts/09-alisveris.md) |
| E04 | Ürün formu | Yeni ürün / Düzenle | Ad/miktar, kaynak etiketi, doğrulama ve açık kaydet | [FL-09](prompts/09-alisveris.md) |
| E05 | Hesabım | Alt sekme 5 | Giriş/kayıt, doğrulama, profil adı, tercihler, arşiv, cihaz, çıkış | [FL-03](prompts/03-hesap-ve-profil.md) |
| E06 | Evim | Alt sekme 4 | Ev/rol özeti, üye listesi, görünen ad, davet/ayar alt rotaları | [FL-04](prompts/04-ev-ve-uyelik.md), [FL-05](prompts/05-davet-ve-baglanti.md) |
| E07 | Cihaz hatırlatma ayarları | Bildirim merkezi→cihaz alarmları | Bu hesap/bu cihaz anahtarı, izin, durum, planlanan sayı | [FL-11](prompts/11-yerel-hatirlatmalar.md) |
| E08 | Pay hesaplayıcı | Masraflar/Evim araç satırı | Toplam, katılımcılar, eşit/özel, Hesapla; kayıt oluşturmayan sonuç | [FL-12](prompts/12-para-ve-pay-onizlemesi.md) |
| E09 | Masraflar | Alt sekme 3 | Borç/alacak, gider listesi, şablonlar, tek Kayıtlar, kişi/durum filtreleri | [FL-13](prompts/13-gider-backend-ve-ekranlar.md), [FL-14](prompts/14-odemeler-ve-duzeltmeler.md), [FL-16](prompts/16-aylik-fatura-sablonlari.md) |
| E10 | Gider formu | Yeni masraf / Düzenle | Kategori/tutar/payer/katılımcı/pay/vade/aylık; önizleme, isteğe bağlı belge | [FL-13](prompts/13-gider-backend-ve-ekranlar.md), [FL-20](prompts/20-masraf-belgesi-ve-inceleme.md) |
| E11 | Gider ayrıntısı | Gider veya ödeme bildirimi | Özet→Belge→bilgi/pay→taraf eylemleri→geçmiş | [FL-13](prompts/13-gider-backend-ve-ekranlar.md), [FL-14](prompts/14-odemeler-ve-duzeltmeler.md), [FL-20](prompts/20-masraf-belgesi-ve-inceleme.md) |
| E12 | Görev ayrıntısı ve geçmiş | Görev Ayrıntılar / geçmiş girişi | Sorumluluk, plan, işlemler, gerçek gerçekleşme/geri alma | [FL-08](prompts/08-gorev-ayrintisi-ve-gecmis.md) |
| E13 | Bildirim merkezi ve tercihleri | Bugün zil / Hesabım | Olaylar, okundu/gizle/kaynak, sayfalama, görünürlük, cihaz ayarı | [FL-17](prompts/17-bildirim-merkezi-ve-tercihler.md) |
| E14 | Yönetici devri | Evim→Yönetici devri | Hedef, teklif, role bağlı karar, bekleyen ve son50 geçmiş | [FL-18](prompts/18-karsilikli-yonetici-devri.md) |
| E15 | Ev arşivleri | Hesabım→Ev arşivleri | Arşiv ve salt okunur kategoriler, geçmiş ve belge | [FL-19](prompts/19-ev-arsivi.md) |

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
