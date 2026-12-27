# DEV-003 — Görev işlemi uyarısını doğru ekranda gösterme

Tarih: 17 Aralık 2026 · Tür: hata düzeltme/regresyon · Hazırlayan: asistan.
Durum: uygulandı; analiz ve 28 otomatik test geçti. iOS build ve manuel yeniden kontrol durumu sonuç kaydındadır. Referans: UR-04/05, K-05-03 ve mevcut geri alma koruması; DEV-002 arayüzü.

## Gerçek teknik görev

Manuel görev testinde, sonraki tekrar tamamlanmışken önceki tamamlamayı geri alma reddediliyor; ancak uyarı kaydırılmış ana listede görünmüyor ve daha sonra açılan editörde eski hata görünüyor. Geri alma zinciri korumasını kaldırmadan işlem sonucunu eylemin yapıldığı görev ekranında anında iOS uyarısı olarak göster. Sunum View'da, işlem/kurallar ViewModel/domain katmanında kalsın. Gösterilmiş hatayı tüket; daha sonra açılan formda eski hata görünmesin. Editörün kendi kaydetme hatası formda kalmalı; kullanıcı girdisi ve mevcut kayıtlar korunmalı. Alışverişte de yeni form açılışına eski işlem hatası taşınmamasını koru.

Anlamlı widget regresyonuyla başarısız geri almanın aynı ekranda uyarıldığını, kayıtları değiştirmediğini ve sonraki formda eski hatanın olmadığını doğrula. Mevcut testleri ve analizi çalıştır. Kullanıcı manuel alışveriş testlerine devam ettiği için simülatörü kapatma/yeniden kurma; güncelleme ayrıca yapılacak. Push/deploy yapma.

İlk kapsamda T7 araştırma aşamasındaydı. Sonraki teknik açıklama aşağıdadır.

## Netleşen T7 için ek teknik görev

Senaryo: tamamlanan haftalık görev bir sonraki açık tekrarı üretir; açık tekrarda tarih kapatılır; önceki tamamlanma geri alınır. Mevcut geri alma, düzenlenmiş açık kaydı silip eski tarih/tekrarı geri getirerek kullanıcı değişikliğini kaybediyor.

Geri almada tek açık kayıt ve önceki kayıt kimliği korunsun. Sonraki açık tekrarda yapılan başlık/tarih/tekrar düzenlemeleri yeniden açılan göreve taşınsın. Tarih kapatıldıysa yeniden açılan görev tarihsiz/tekrarsız kalsın. Tarih elle değiştirildiyse seçilmiş tarih korunsun; yalnız otomatik ileri alınmış ve düzenlenmemiş tarih varsa önceki planlanan tarihe dönülsün. Otomatik ileri tarihi önceki görev takvimi ve tamamlanma zamanından belirle; model/şemaya gereksiz alan ekleme. Sonraki tekrar tamamlanmışsa mevcut geri alma engeli devam etsin. Kaydetme hatasında iki kayıt da korunmalı. Bu davranışı alan/ViewModel ve gerçek dosyadan yeniden okuma testleriyle doğrula. Paylaşımlı backend bu görevde uygulanmaz.

## Sonuç

TaskRules geri alma tercihlerini koruyor; RecordViewModel hata temizleme işlemi ve görev eylem uyarısı eklendi. Görev/alışveriş editörlerinde eski hata temizlenir. Alan, ViewModel, widget ve gerçek dosya regresyonları toplam 28 testten geçti. [Sonuç kaydı](../../dogrulama/DEV-003.md). Şema değişmedi; simülatöre yeniden kurulum ve push yapılmadı.

## Yükleme kapsamı güncellemesi

Otomatik regresyon ve build tamamlandıktan sonra kullanıcının yükleme talebiyle önceki bekletme sınırı kaldırıldı. Mevcut uygulama silinmeden simülatörde güncellendi, açılış ve kişisel kayıt dosyalarının korunması kontrol edildi. Manuel T6/T7 sonucu bekliyor.
