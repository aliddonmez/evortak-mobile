# Ev arşivi — tek güvenli manuel paket

**Canlı kurallar açık kullanıcı onayıyla yayımlandı; manuel test yapılabilir.** Test yalnız yeni modül içindir; finansın bütün testlerini tekrar istemez.

Başlangıç: asıl evde Ali yönetici, Saner/Mert üye. **Bu gerçek evi kapatma; sırf test için Saner/Mert'i çıkarma veya evden ayırma.** Hesabın aynı anda tek aktif eve üye olabilir; gerçek evdeyken aynı hesapla ikinci deneme evi açmaya çalışma.

1. **Üç kişilik asıl ev:** Ali → Hesabım → Evim. Üç kişi varken yeni “Evi arşivle” işlemi sunulmamalı. Eski “Evi sil” işlemini bu testte kullanma. Saner ve Mert'te arşivleme yetkisi olmamalı.
2. **Arşiv girişi:** Üç hesabın her birinde Hesabım → Ev arşivleri yolunu aç. Henüz o kişinin arşivi yoksa açık boş durum görülmeli; başka kişinin arşivi listelenmemeli. Kişisel görevler/alışveriş ve asıl ev değişmemeli.
3. **Tam kapanış için güvenli koşul:** Zaten aktif gerçek evi olmayan ayrı bir deneme hesabın varsa onu kullan. Yoksa bu kısmı **“ayrı deneme hesabı/ev olmadığı için bekliyor”** bırak; asıl evi riske atma. Deneme hesabının görünen adı “Ali — Arşiv denemesi”, yeni evin adı “Arşiv deneme evi” olabilir. Bu, asıl Ali hesabından farklı bir hesaptır. Tek üye/yönetici bu deneme hesabı olsun.
4. **Kaynak kayıt hazırla:** Yalnız bu ayrı deneme evinin ortak alanında bir görev ve alışveriş ürünü oluştur. İstersen tek katılımcısı/ödeyeni kendin olan 10 TL deneme masrafı ekle; kendi payın başkasına borç değildir. Başlık, tutar ve durumları not et. Kişisel alanda oluşturulan kayıtları ev arşivinde bekleme.
5. **Vazgeç:** Deneme hesabı → Evim → Evi arşivle. Önce Vazgeç de. Ev ve kayıtlar aynı kalmalı; yeni arşiv oluşmamalı.
6. **Onayla:** Yine yalnız bu deneme evinde Evi arşivle → Arşivle de. Aktif ev kapanmalı, üyelik bitmeli. Hesabım → Ev arşivleri içinde “Arşiv deneme evi” ve kapanış zamanı görünmeli. Görev/alışveriş/masraf kategorilerini aç; önceki kayıtlar/tutarlar/durumlar aynı olmalı. Olmayan geçmiş için sahte kayıt gösterilmemeli. Açıklamalara dokunarak ayrıntıları açabilirsin; düzenle/tamamla/ödeme onayı/sil/yeniden aç gibi işlem düğmeleri olmamalı.
7. **Kalıcılık ve erişim:** Uygulamayı kapat/aç; deneme hesabının arşivi kalmalı. Deneme hesabı yeni boş ev oluşturursa eski arşiv yine okunmalı. Asıl Ali/Saner/Mert hesaplarına dönünce bu ayrı deneme hesabının arşivi onların listesine gelmemeli; asıl ev aynen durmalı.

Açık borç/alacak/bekleyen ödeme veya düzeltmeyle kapatma ve önceden ayrılan UID'nin doğrudan okuma/yazma saldırısı demo backendde test edildi. Bunları göstermek için gerçek eve borç ekleyip üyeleri çıkarma. Eski kapatılmış evlerin otomatik arşivlenmemesi beklenen davranıştır; bu özellik kayıp/silinmiş geçmişi geri üretmez.

İki cihaz varsa yalnız deneme evinde aynı anda arşivlemeyi dene: tek arşiv/tek kapanış olmalı, tekrar sonucu değiştirmemeli. Yoksa bu adım bekler; önceki gerçek OS bildirimi kabulü de bu modülle kapanmaz.

“1–2 geçti; 3–7 geçti/bekliyor; iki cihaz bekliyor” şeklinde bildir. Sonraki aşamaya geçilmez. GitHub push onayı ayrı; otomatik push yapılmaz.

## Son manuel kabul bildirimi

Kullanıcı, sohbette verilen sade dokuz adımlı arşiv testinin tamamını “hepsi gecti” diyerek kabul etti: ayrı deneme hesabı/ev, ortak görev-ürün, Vazgeç, arşivleme, salt okunur kayıtlar, yeniden açılışta kalıcılık ve asıl Ali hesabına dönüşte ev/hesap ayrılığı. Bu bildirim ayrı iki cihaz yarışını, isteğe bağlı masrafı veya yeni ev oluşturduktan sonra arşiv okuma koşulunu ayrıca doğrulamaz; bunlar bu kabulden türetilmez.

Sonraki aşama başlatılmadı; GitHub commit/push yapılmadı. Önceki bekleme ifadeleri bu bildirimin öncesindeki durumu anlatır.
