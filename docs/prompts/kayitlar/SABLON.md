# Teknik görev kaydı şablonu

**Bu dosya boş şablondur. Henüz hazırlanmış veya uygulanmış bir görevi temsil etmez.** Köşeli alanlar gerçek görev oluşturulduğunda doldurulur; doğrulanmamış alanlar bekliyor olarak bırakılır.

## Kimlik ve bağlam

- Görev kimliği: [DEV-NNN]
- Başlık: [Teknik görevin konusu]
- Tür: [Analiz/tasarım, kodlama, hata düzeltme veya test]
- Durum: [Taslak / uygulandı / düzeltme gerekli / doğrulandı]
- Hazırlanma ve uygulanma tarihleri: [Gerçek tarihler; uygulanmadıysa belirt]
- Prompt'u hazırlayan: [Kullanıcı veya asistan; görev bağlamındaki rol]
- Gereksinimler ve kabul senaryoları: [UR/DR/K kimlikleri]
- Kullanılan küme / sürüm / alt promptlar / AC kimlikleri: [EV-NN vX; P-EV-NN.n; AC-EV-NN.n. Eski sözleşme geriye dönükse bunu belirt.]
- Referans belgeler: [Göreli dosya yolları ve kullanılan sürümler]

## Gerçek teknik prompt

[Görevin gerçekten uygulanacak/kullanılmış tam teknik metni. Amaç ve kapsam; modeller/ilişkiler; ekran davranışları; iş kuralları; backend iletişimi ve yetkiler; hata/validasyon; bağımlılıklar; mimari/kodlama sınırları; izin verilen dosyalar ve beklenen testler ilgili olduğu ölçüde belirtilir. Sonradan üretilmiş görev özetiyle değiştirilmez.]

Kullanılan ortak bağlam ve alt prompt metnini burada sabitle. Yalnız güncel kümeye bağlantı vermek geçmişte hangi talimatın kullanıldığını korumaz. Sonraki küme değişikliği bu metni değiştirmez.

## Çıktı ve inceleme

- Değişen belge/kod dosyaları: [Gerçek göreli yollar veya henüz yok]
- Commit: [Gerçek kimlik veya henüz yok]
- İnceleme sonucu ve düzeltmeler: [Gerçekte incelenenler]
- Bilinen eksikler: [Açıkça belirt]

## Doğrulama

| Senaryo | Ortam | Beklenen sonuç | Gerçek sonuç / durum | Kanıt |
|---|---|---|---|---|
| [K-NN-NN veya belge kontrolü] | [Gerçek ortam] | [Beklenti] | [Sonuç veya çalıştırılmadı] | [Gerçek kayıt yolu veya henüz yok] |

Analiz/tasarım görevinde kod veya uygulama testi üretmek zorunlu değildir; bu alanlar doğru biçimde “uygulanmaz” olarak belirtilir. Kodlama görevinde test yapılmadıysa “çalıştırılmadı” yazılır; belge kontrolü yerine geçirilmez.
