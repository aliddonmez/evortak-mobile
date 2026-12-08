# Ev Asistanı — Ortak Yaşam Mobil Uygulaması

Ev arkadaşlarının ortak görevlerini, alışveriş listelerini, gider ve faturalarını, borç ve ödeme takibini yönetmesini sağlayacak Flutter/Dart tabanlı mobil uygulama projesidir.

## Mevcut durum

Proje belge hazırlığı aşamasındadır. Henüz Flutter uygulaması, çalışan backend entegrasyonu veya çalıştırılmış uygulama testleri bulunmamaktadır. Kurulum ve çalıştırma adımları uygulama geliştirildikçe eklenecektir.

## Planlanan kapsam

- Kayıt, giriş, e-posta doğrulama ve oturum yönetimi.
- Ev oluşturma, davet ve yönetici/üye rollerine göre yetkilendirme.
- Kişisel ve ortak görevler, görev üstlenme ve dönüşümlü sorumluluk sırası.
- Kişisel ve ortak alışveriş listeleri.
- Gider/fatura paylaşımı, kısmi ödeme bildirimi ve alacaklı onayı.
- Fotoğraf/fiş ekleri, bildirim tercihleri ve evden ayrılma/arşiv süreçleri.
- Online backend, işlem bazında backend yetkileri ve eşitleme kuralları.

## Teknoloji ve geliştirme yaklaşımı

Flutter ve Dart kullanılacaktır. Backend seçimi henüz kesinleşmemiştir. En az bir mobil platformda çalışan, en az 15 farklı anlamlı ekran ve 15 anlamlı tablo/koleksiyon içeren bir uygulama hedeflenmektedir. Bu sayılar henüz gerçekleştirilmiş değildir.

Geliştirme, Prompt Driven Development (PDD) yaklaşımıyla yürütülecektir. Kodlamadan önce gereksinim, mimari, veri modeli, arayüz, yetkilendirme ve modül belgeleri hazırlanacak; gereksinim → prompt → kod → test ilişkisi izlenecektir. Paylaşıma uygun PDD belgeleri hazırlandıkça depoya eklenecektir.

Bu depo yalnız mobil ürün ve Mobil Uygulama Geliştirme dersi için ayrılmıştır. İleride App Store yayını hedeflenmektedir.
