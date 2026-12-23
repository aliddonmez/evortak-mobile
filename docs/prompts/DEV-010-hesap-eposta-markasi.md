# DEV-010 — Hesap e-postalarının EvOrtak markasına uyarlanması

18 Aralık 2026. Hazırlayan: asistan. Referans: UR-01, hesap modülü v0.1, DEV-009 ve resmi Firebase e-posta özelleştirme belgeleri.

## Kullanılan teknik görev

Kullanıcının aldığı doğrulama e-postası varsayılan Firebase proje adı/göndereni gösteriyor. Swift'teki mevcut marka ayarlarını referans alarak yeni Flutter Firebase e-posta ayarlarını EvOrtak adıyla düzenlemeye hazırlan. Eski Swift projesini değiştirme. Yerel Swift kaynaklarında gönderici/konu/şablon kaydı bulunamazsa aynısını gördüğünü iddia etme; kullanıcıdan eski projenin Authentication/Templates doğrulama ayarını salt okunur karşılaştırma için iste. Konsol işlemlerini kullanıcı kendisi yapacak.

Gönderen görünen adı EvOrtak ve teknik proje adı içermeyen Türkçe konu metni somut taslak olarak hazırlanabilir. Sahipliği doğrulanmamış gönderen adresi/domain uydurma. Yerleşik doğrulama e-posta gövdesinin düzenlenememe sınırını belirt; tam tasarımlı HTML/özel gönderim için ayrı Admin SDK/posta sağlayıcısı gereksinimini şimdiden kurulmuş gibi sunma. SMTP sırrı veya servis hesabı isteme; yeni sağlayıcı, ücretli servis veya deploy başlatma. Link/doğrulama kodunu, alıcı adresini ve ekran görüntüsündeki kişisel bilgileri belgeye kopyalama. Ayarlar sonrasında yeni e-postanın görünümü ve doğrulama bağlantısı ayrıca kontrol edilecek.

## Sonuç

Yerel Swift kaynaklarında mail şablonu bulunmadı; konu/gönderen ayarı çalışma zamanı Firebase konfigürasyonudur. Resmi belge doğrulandı: gönderici adı, from/reply-to, konu özelleştirilebilir; yerleşik doğrulama gövdesi düzenlenemez. Konsolda henüz ayar değiştirilmedi. Eski Swift ayarı sonraki kullanıcı ekranında görüldü; güncel engel aşağıdadır.

Taslak: görünen gönderici `EvOrtak`; konu `EvOrtak hesabınızın e-posta adresini doğrulayın`. Eski referans/gerçek alanlara göre uyarlanacak; bu değerler henüz kaydedilmedi.

Kaynak: https://firebase.google.com/docs/auth/customize-auth-emails

## Canlı konsol referansı ve engel

Kullanıcı eski Swift projesinin doğrulama şablonunu gösterdi. Görünen gönderici adı tanımlanmamış, konu APP_NAME yer tutuculu ve içerik varsayılan Türkçe Firebase metniydi. Özel kurumsal şablon bulunduğu varsayımı doğrulanmadı. Eski ayarlar değiştirilmedi.

Yeni Flutter projesinde kullanıcı sender/subject düzenlemesini denediğinde Firebase, proje için e-posta şablonu güncellemelerinin kullanılamadığını ve Firebase Support'a başvurulması gerektiğini bildirdi. Bu görünür engel nedeniyle değişiklik kaydedildi sayılmaz. Kilidin neden/kalkma süresi/plan değişikliğiyle çözüleceği doğrulanmadı; tahmin edilmez.

Sonraki somut adım kullanıcı tarafından destek formundan yalnız sender adı ve konu değişimi talep edilmesidir. Asistan destek başvurusu göndermedi; örnek metin aşağıdadır. API üzerinden kısıtı aşma veya ücretli SMTP/deploy başlatma yapılmadı.

### Destek talebi taslağı

Project ID: evortak-flutter

Email template updates are currently unavailable for my project. For the Email address verification template, please enable editing or apply these branding changes:
Sender name: EvOrtak
Subject (Turkish): EvOrtak hesabınızın e-posta adresini doğrulayın
Please keep the existing sender address, verification link and default message body unchanged.

Bu taslak henüz gönderilmedi. Destek yanıtından sonra yeni doğrulama maili ve bağlantı işlevi kullanıcı tarafından kontrol edilecek.

Benzer backend kısıtına ilişkin rapor: https://github.com/firebase/firebase-tools/issues/10188 . Kullanıcının uyarısındaki resmi destek bağlantısı sonraki işlem içindir.
