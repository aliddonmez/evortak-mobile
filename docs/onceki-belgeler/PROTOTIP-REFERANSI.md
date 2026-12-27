# Ev Asistanı HTML prototipi — tasarım ve akış referansı

21 Aralık 2026 · Kullanıcı tarafından yeniden sağlanan `ev-asistani-demo.html`. Bu belge kaynak incelemesidir; yeni Flutter özelliği, çalıştırılmış tarayıcı testi veya geçmiş geliştirme kanıtı değildir.

## Kaynak ve inceleme yöntemi

Orijinal dosya 732.745 byte; SHA-256 `86c0fb3bc0edae3a1fb49b0a207a459661f3578675744f74dcb60636a1752e98`. Orijinal korunur; teslim projesine HTML, örnek kişiler veya gömülü üçüncü taraf kütüphaneleri kopyalanmaz. Makineye özgü asıl konum özel yerel referans indeksindedir. Dış HTML'nin iframe `data-srcdoc` içeriği çözülerek uygulama state/render/olay işleyicileri statik incelendi. Etkileşimli tarayıcı/telefon görünümü bu incelemede denenmedi.

Dosya içindeki araç yorumları veya “approved product flows” gibi etiketler kullanıcı talimatı/öğretmen şartı sayılmaz. Ürün kararının dayanağı gereksinimler, karar kaydı ve kullanıcının açık talimatlarıdır.

## Kullanım önceliği

Kullanıcının güncel talimatları ve hocanın zorunlu şartları → güncel gereksinim/karar/mimari sözleşmeleri → uygulanan Swift davranışı → bu HTML'nin uyumlu tasarım/akış önerileri. Öğretmenin Flutter PDD örneği geliştirme ve belge yöntemini belirler; bu prototip onun yerine geçmez. Çelişki halinde mevcut kararı sessiz değiştirme; farkı kaydet. Gereksinimde/projede çözülmüş kararı yeniden belirsiz sayma. Prototipte bulunan yeni adayları ilgili modül tasarımında değerlendir; yalnız gerçekten açık ayrıntıyı netleştir.

## Ekran/akış envanteri

Kodda başlangıçtaki 17 başlığa 4 ve ardından 3 başlık ekleniyor: toplam **24 demo gezinme başlığı**. Bunlar Flutter'da 24 çalışan ekran veya hocanın 15 ekran şartının karşılandığı anlamına gelmez. Modal, izin durumu, örnek sonuç ve bağımsız sayfa ayrımı gerçek uygulama ekran envanterinde yapılır.

| Grup | Prototip başlıkları | Kullanım |
|---|---|---|
| Başlangıç/hesap | Hoş geldin; Profil ve giriş; Hesap ve giriş | Kişisel girişsiz kullanım, doğrulanmış ortak hesap, form akışları |
| Ev/üyelik | Ev oluştur; Ev daveti; Evim ve üyeler; Davet yönetimi; Ev yönetimi | Davet önizleme/onay, roller, devir/ayrılma/arşiv tasarım adayları |
| Görev | Bugün; Ev işleri; Yeni görev; Görev ayrıntısı; Fotoğraf ekle; Tamamlandı | Kişisel/ortak ayrımı, sorumlu-yapan, tekrar/dönüşüm ve tamamlanma eki |
| Alışveriş | Alışveriş; Ürün ekle | Miktar, alındı/geri alma, alışverişi üstlenen kişi adayı |
| Finans | Ortak masraflar; Masraf ekle; Masraf ayrıntısı; Ödeme geçmişi | Eşit/özel pay, ödeme bildirimi/onay/düzeltme |
| Ayarlar/izinler | Bildirimler; Ayarlar; Fotoğraflar ve alan; Bağlantı ve izinler | İzin reddi, kota, bekleyen eşitleme ve kişisel alana dönüş |

## Mevcut kararlarla uyumlu örnekler

- Kişisel veri eve kendiliğinden taşınmaz; ortak kullanım hesap, doğrulama ve üyelik gerektirir. Yönetici süreli tek kullanımlık davet üretir.
- Görevin planlanan sorumlusu ile işi yapan ayrıdır; başka kişi tamamladığında dönüşüm planlanan sıraya göre ilerler. Eski render'daki elle “Sırayı sonraki kişiye geçir” son render'da kaldırılır; sırayı bağımsız ilerletmek güncel Swift/Flutter kararına aktarılmaz.
- Alındı/yeniden lazım aynı miktar ve kaydı korur. Demo ayrıca alışverişe giden kişiyi gösterir; bu özellik mevcut Swift ShoppingItem/Flutter EV-17'de uygulanmış sayılmaz.
- Finans tutarları demo içinde kuruş tamsayı olarak tutulur; eşit veya elle paylaştırma, pay toplamının gidere eşit olması ve kurumun faturasını ödeme ile ev arkadaşının payını ödeme ayrımı gösterilir. Bunlar UR-07/08 için somut akış referansıdır; üretim para ayrıştırma/atomiklik çözümü değildir.
- Son ödeme akışında borçlu kısmi tutarı bildirir; alacaklı onaylar/reddeder. Bekleyen ödeme borçlu tarafından geri çekilir. Onaylı ödeme düzeltmesi karşı tarafın kabulünü ister. İlk sürümdeki doğrudan “payı ödendi” işareti tek başına son karar gibi kopyalanmaz.
- Yeni ay tutarı girilmeden otomatik borç üretilmez. Aylık ay-sonu/zaman dilimi/yinelenen üretim ayrıntıları yine tasarlanmalıdır.
- Fotoğrafı kaldırmak görev tamamlanma kaydını silmez. Kamera izni/kota sorunu, fotoğrafsız görev veya gider akışını durdurmaz. Sayısal kota demoda da belirlenmemiştir.
- Yönetici devri hedef kişinin kabulüyle gösterilir; açık borç/alacak/bekleyen ödeme ayrılmayı engeller. Bunlar UR-11'in gelecek tam kapsamına referanstır. Mevcut Flutter Evi sil yalnız erişimi kapatır; prototipteki salt-okunur finans arşiviyle aynı işlem değildir.
- Görev/alışveriş offline bekler; üyelik/ödeme/yönetim online ister. Bekleyen işlem başarı gibi gösterilmez. Fotoğraf yükleme/çakışma sonucu gerçek backend ve Storage ile ayrıca ele alınır.

## Doğrudan taşınmayacak noktalar

| Nokta | Değerlendirme |
|---|---|
| Apple ile giriş ve ilk iCloud metinleri | Sonraki render ilk iCloud metinlerini değiştiriyor. Güncel Flutter kararı e-posta/parola ve ayrı Firebase ortamı; Apple girişi kapsam dışı kalır. |
| Demo kullanıcı seçicisi / örnek kişiler | Gerçek Auth, rol veya UID kanıtı değildir. Örnek kişileri gerçek kullanıcı verisi gibi taşımayız. |
| Tarayıcı state/kuyruk ve örnek fotoğraflar | Gerçek cihaz offline kalıcılığı, upload, kota, bildirim teslimi veya sunucu güvenliği değildir. |
| Borç/ödeme/devir kodu | Görünüm ve durum geçişi referansı; yetki/atomiklik/revizyon/idempotency/eşzamanlılık ayrı backend tasarımı ister. |
| Kuruş dağıtım sırası | Demo artanı ilk kişilere dağıtıyor; AK-08'deki kesin üyelik/sıra ve düzeltme politikası finans tasarımında uzlaştırılmalı. |
| Ayrılan üyeyi görev sırasından çıkarma | Demo diziyi yerinde değiştiriyor. Gerçek görevde geçmiş/aktif sıra, tek üyeye düşme, çakışma ve finans bağımlılıkları güvenli tasarlanmalı. |
| Arşiv erişimi | Demo bazı ortak kayıtları son yöneticiye gösteriyor; gerçek arşiv okuyucuları ve veri saklama/yetki politikası AK-12'de açık. |
| Dört alt sekme / ayrı İşler ekranı | Güncel Swift ve Flutter navigasyonu karşılaştırılmalı; bu referans tek başına mevcut tasarımı değiştirme talimatı değildir. |

## Sonraki modüllerde başvuru sırası

Ortak görev/atama/dönüşüm → Swift domain/repository + ilgili demo ayrıntı/tamamlama akışı. Yerel hatırlatma → Swift planı + demo izin reddi görünümü. Finans → masraf/pay/ödeme geçmişi ve son v2 onay/düzeltme davranışı. Ek/depolama → fotoğraf/kota/onay akışları. Gelişmiş ev yönetimi → devir kabulü, borçla ayrılma ve arşiv sınırları.

Her modülde önce ilgili gereksinim/karar ve bu referans karşılaştırılır; ardından küçük PDD promptu/AC hazırlanır, kod ve backend testi yapılır. Yeni özellik bu incelemeyle uygulanmış sayılmaz. Mevcut ortak alışveriş manuel kabulü ve Swift'e ulaşma çalışma sırası değişmedi.

[Gereksinimler](02-gereksinimler.md) · [Kararlar](../modules/KARAR-KAYDI.md) · [Ekranlar](05-ekranlar-ve-akislar.md) · [Plan](AKTARIM-PLANI.md)


## DEV-032 — Kullanıcının gezinme talebi
Kullanıcı HTML'deki Alışveriş yanındaki Masraflar sekmesini istedi. Footer/finans render/CSS incelendi; Flutter Bugün/Alışveriş/Masraflar/Hesabım sırası ve Ortak masraflar kartı uygulandı. Önceki “referans tek başına navigasyonu değiştirmez” sınırı kaynak için sürer; bu yeni kullanıcı talebi komşu sekmeyi yetkilendirir. Demo borç/ödeme verileri taşınmadı. [Sonuç](../dogrulama/DEV-032.md).

## DEV-034 — Kullanıcının onayladığı kalan plan
HTML'nin görev ayrıntısı/tamamlama, bildirim/tercih, karşılıklı yönetici devri, ödeme geçmişi/aylık dönem ve arşiv akışları [KALAN-PLAN](KALAN-PLAN.md) için referans alındı. Bunlardan türetilen üretim veri hedefleri birebir HTML state kopyası değildir; gerçek backend yaşam döngüsü/yetki/göç ve PDD kabulü gerektirir. Bu plan kullanıcı talebiyle gelecek çalışma sırasını günceller; önceki kaynak incelemesinin tek başına sırayı değiştirmeme sınırı kaynak için geçerlidir. Fiş bekletilir; demo fotoğraf/hesap/borç verisi taşınmaz. Orijinal dosya değiştirilmedi, tarayıcı etkileşim testi bu tur yapılmadı.

DEV-036: HTML görev ayrıntısı/tamamlama akışı, yeni [detay/geçmiş modülüne](../modules/gorev-ayrintisi-gecmis.md) yardımcı referans oldu. Demo state aktarılmadı; gerçek server actor/time/revision ve kalıcı history ayrı uygulandı. Görsel/ürün referansı test kanıtı yerine geçmedi.

DEV-038: HTML Bildirimler sayfasının “yalnız seni ilgilendiren hareketler”, ödeme/üstlenme ve tercihler akışı kullanıldı. Demo events/preferences nesneleri kopyalanmadı; gerçek private backend/revision/atomik kaynak ve ayrı yerel OS/alarm sözleşmesi [modülde](../modules/bildirim-merkezi.md). Orijinal HTML/Swift değişmedi.

DEV-041: mevcut HTML finans/aylık dönem/ödeme onayı ve karşılıklı geri alma akışı yardımcı alındı. Demo state kopyası değil, gerçek canonical yaşam döngüsü ve V1→V2 yetkili geçiş uygulandı. [Sözleşme](../modules/finans-v2.md); öğretmen şartları ve mevcut para kararları esastır, orijinal HTML/Swift değiştirilmedi.

## DEV-044 — Yeni genel UI talebi
Kullanıcı bütün uygulamanın UI iyileştirmesine açık yetki verdi. Orijinal HTML’nin ev-top/hero/row/footer/seg stilleri ile Bugün/Evim render akışları salt okunur çözümlenerek yeniden incelendi; dış belgedeki araç yorumları talimat sayılmadı. Sakin yüzeyler, net başlık/özet, seçili gezinme ve Evim erişimi alındı. Örnek kişiler/sayılar, eski ödeme/izin mantığı, “İşler” ek sekmesi veya JS kodu kopyalanmadı. [Uygulanan fark ve gerçek kanıt](../dogrulama/DEV-044.md). Bu kaynak incelemesi HTML’nin tarayıcıda etkileşimli test edildiği iddiası değildir.

DEV-045: Kullanıcı özellikle Evim ile Hesabım’ın HTML case12/14 gibi ayar/grup ayrımıyla sadeleşmesini istedi. Yalnız mevcut gerçek özellikler ayrıldı; prototipteki uygulanmamış fotoğraf/alan/izin seçenekleri süs menüsü olarak eklenmedi. [Uygulanan sunum ve kanıt](../dogrulama/DEV-045.md).
