# Genel arayüz ve kullanıcı deneyimi — DEV-044

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../prompts/Rules/general_rules.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.
Uygulama özeti; koddan önceki sözleşme [EV-42](../prompts/Screen/BugunScreen.md#ev-42). HTML kaynak incelemesi [referans belgesinde](../teslim-belgeleri/05-ekranlar-ve-akislar.md); öğretmen şartları ve mevcut kararlar üstündür.

- Aynı sakin mavi/vurgulu açık-koyu palet; aynı yüzey, daha küçük bölüm başlığı, 20px grup köşeleri ve okunaklı ikincil metin. Swift/iOS çizgisi sürer; yeni kullanıcı talebi görsel düzen değişikliğine yetki verir.
- Alt sıra Bugün → Alışveriş → Masraflar → Evim → Hesabım. Mevcut Evim ekranı yeniden kullanılır; ilk ziyaretine kadar gereksiz ev sayfası yüklemesi yapılmaz. Hesabım enum indeksi artık 4; davet/masraf hesap yönü buna göre testlidir. Misafir/doğrulanmamış kullanıcı Evim’den hesap yönüne gider; doğrulanmış kullanıcı yalnız kendi UID ev modellerine bağlanır. Kişisel kayıtlar ortak eve taşınmaz.
- Bugün: gerçek profil adından karşılama, cihaz tarihinden gün, kişisel/ortak kapsam, gerçek listede bekleyen/tamamlanan özeti ve gerçek ilerleme oranı, Evim kısayolu, üstte Yeni görev. Bu liste sadece bugüne filtrelenmiş gibi sunulmaz; gelecek görevleri de sayar. Hatırlatma durumu VM’den okunur ve değişince güncellenir; bu yazı OS izni istemez/açmaz.
- Alışveriş: aynı kapsam seçimi ve gerçek alınacak/alınan özeti. Alındı/geri al/üstlen/düzenle/sil akışları aynıdır.
- Evim: ev adı, kompakt rol/üye etiketleri, üye simgeleri; çıkar/ayrıl onayları ve finans engelleri aynıdır. Hesapta büyük üst boşluk azaltıldı; isim yanında 44px erişimli küçük düzenle eylemi korunur.
- Masraflar: planlama önizlemesi kısa ikincil gezinme kartı; mevcut gerçek kayıt/ödeme/şablon/düzeltme akışları korunur. Bildirim/ayrıntı/devir/arşiv ve editörler ortak tema/grup bileşenlerinden aynı yüzey/başlık/eylem dilini alır; her alt ekran bağımsız yeni tasarım veya yeni iş özelliği sayılmaz.

HTML’deki sahte kişiler/sayılar/izinler, eski ödeme mantığı ve ek sekme “İşler” kopyalanmadı. Backend/şema/para/rol/depolama/OS alarm zamanlaması ve ücretli ortam kararı değişmedi. Envanter 15 yapı/15 ekran; 43 küme/165 prompt/281 AC, 12 UR/56 K/8 DR. [Gerçek kanıt](../dogrulama/DEV-044.md); görsel kullanıcı kabulü ayrı bekler.

## DEV-045 — Evim/Hesabım yerleşim düzeltmesi
Kullanıcı HTML ayar ayrımını özellikle istedi. Evim ana görünümü özet/üyeler; davetler ve ayarlar ayrı kapsam-korumalı alt sayfalardır. Ad/devir/kapatma-arşiv ayarlarda, owner davet işlemleri davet bölümündedir. Hesabım’da profil/tercih/ev-geçmiş ayrıdır, çıkış sonda. Yardımcı alt gezinmeler15 ekranı artırmak için sayılmaz. [Gerçek53 hedefli kontrol ve yeni kabul](../dogrulama/DEV-045.md).

## DEV-046 — Filtre ve ayrıntı hiyerarşisi
Kişi/Durum aynı sorgularla işaretli alt seçim paneline geçti. Görev/masraf başlık-durum, rol/tarih ve finans pay/geçmiş ayrı okunur kartlarda; aksiyonlar belirgin. [Sınırlar ve gerçek56 kontrol](../dogrulama/DEV-046.md), [tek üç-adımlı görsel paket](../dogrulama/FILTRE-AYRINTI-UI-MANUEL-TESTLER.md). İş şeması/para/yetki/OS ve15/15 aynı.
