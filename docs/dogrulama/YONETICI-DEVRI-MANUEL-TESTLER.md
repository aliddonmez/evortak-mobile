# Yönetici devri — tek manuel test paketi

Başlangıç: aynı evde **Ali yönetici, Saner ve Mert üye**; internet açık. Güncel sürümü kullan. Gerçek ev/görev/finans kaydı silme. Borç bulunması yönetici devrine engel değildir; ayrılma/çıkarma borç korumaları sürer. Bu paket gerçek hesap kabulüdür; otomatik güvenlik testlerinin yerine geçmez.

1. **Ekran ve teklif:** Ali → Hesabım → Evim → Yönetici devri. Mevcut yönetici Ali görünmeli. Saner'i seçip teklif düğmesine bas; önce Vazgeç: teklif oluşmamalı. Tekrar teklif edip Onayla: Bekleyen teklif Ali → Saner görünmeli. Kabul gelmeden Ali yönetici kalmalı; ikinci teklif açılamamalı.
2. **Hedef ve üçüncü kişi:** Saner aynı ekranda Kabul et/Reddet görmeli. Mert bekleyen teklifi görebilmeli, kabul/ret/iptal veya yeni teklif verememeli. Saner bildirimini açınca yalnız ekran açılmalı; kendiliğinden kabul edilmemeli. Bildirim tercihi kapalıysa Evim girişini kullan.
3. **Ret:** Saner Reddet → Onayla. Geçmişte Reddedildi; Ali hâlâ yönetici. Ali/Saner ekranını yenile; bekleyen teklif kalmamalı.
4. **İptal ve eski bildirim:** Ali tekrar Saner'e teklif etsin; sonra Teklifi iptal et → Onayla. Saner eski bildirimi açsın: İptal edildi görünmeli, eski teklif kabul edilememeli. Eski bildirimin yeni teklifi otomatik kabul etmediğini kontrol et.
5. **Gerçek kabul:** Ali yeni teklif oluştursun. Önce evdeki kişileri ve mevcut masraf/borç toplamlarını not et. Saner Kabul et → Onayla. Mevcut yönetici Saner olmalı; Ali, Saner ve Mert evde kalmalı. Ali normal üye olmalı. Kişiler, görevler ve finans toplamları aynı kalmalı. Ali'nin eski yönetici düğmeleri yeni yönetici yetkisi vermemeli.
6. **Yeni yönetim ve geri devir:** Saner Evim'den yeni davet oluşturabilmeli; eski yönetimden aktif davet varsa “Önceki yönetimden — geçersiz” olmalı. Saner → Yönetici devri → Ali'ye teklif; Ali kabul etsin. Başlangıç düzenine dönmeli: Ali yönetici, diğerleri üye. Saner'in önceki yönetici döneminden davetleri de geçersiz olmalı; eski teklifler yeniden çalışmamalı. Daveti kullanmak için kimseyi mevcut evden çıkarmana gerek yok; gerçek preview/kabul koruması otomatik backend testinde doğrulandı.
7. **Kalıcılık ve hesap ayrılığı:** Uygulamayı tamamen kapat/aç. Ali yönetici ve geçmiş tekliflerin sonuçları korunmalı; Saner/Mert oturumunda doğru kişi ve aynı ev görünmeli. Başka evde/üyeliği olmayan hesapta bu evin devir bilgisi açılmamalı (böyle hesabın yoksa son kısmı bekliyor yaz).
8. **Bağlantı hatası:** Ali Saner'e bir teklif oluştursun. Saner ekranı açıkken interneti kapatıp kabul etmeyi denesin. Başarı veya yönetici değişti iddiası gösterilmemeli; hata/cihaz kopyası görülebilir. İnterneti açıp Yenile. Sunucuya ulaşmış bir karar varsa tek sonuç görünmeli; ulaşmamışsa bekleyen teklif kalmalı. Bekliyorsa Ali iptal etsin; kabul edilmişse Saner Ali'ye yeni teklif edip Ali kabul etsin. Sonunda Ali yönetici kalsın, kayıtlar silinmesin.

İki cihaz varsa ek olarak aynı bekleyen teklifte Saner kabul ederken Ali iptal etsin: yalnız bir terminal sonuç ve onunla tutarlı tek yönetici olmalı. Tek cihazda bu kısmı bekliyor yazabilirsin; yarış otomatik backend testinde geçti. Ayrılıp dönen hedef/evin kapanması için mevcut gerçek evini silme veya borçlu üyeyi çıkarma; bunlar demo backend testlerinde doğrulandı.

Sonuçları “1 geçti, …, 8 geçti; iki cihaz bekliyor” biçiminde bildir. Kullanıcı sonucu aşağıda kayıtlıdır; sonraki modül bu kayıtla kendiliğinden başlamaz.

## Kullanıcının bildirdiği sonuç

Kullanıcı bildirimi: manuel paketin 1–8 adımları geçti; iki cihazda eşzamanlı kabul/iptal testi bekliyor. Bu bildirim asistanın yeni cihaz testi değildir. Otomatik yarış testlerinin sonucu değişmedi. Sonraki modül başlatılmadı.

**İki cihaz kabul güncellemesi:** Kullanıcı Ali iptal/Saner kabul yarışını, tutarlı tek sonuç/tek yönetici ve başlangıç rollerine dönüş paketini geçti bildirdi. Önceki iki cihaz bekliyor kayıtları tarihsel; ayrı ev/üyelik kapatma koşulları bu bildirimle yeni manuel kabul sayılmaz.
