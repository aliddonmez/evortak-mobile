# EvOrtak — Proje özeti

## Problem ve hedef
Ev arkadaşları ortak işleri ve giderleri farklı mesajlardan takip ederken sorumluluk, kimin yaptığı, kimin ne kadar ödediği ve evden ayrılma sırasında açık borçlar karışır. EvOrtak kişisel alanı ortak evden ayırır; görev planını, gerçekleşmeleri, alışverişi ve karşılıklı ödeme mutabakatını tek mobil akışta yönetir.

## Kullanıcılar
Misafir kişisel görev ve alışverişini cihazda tutar. Hesap sahibi e-posta/parolayla oturum açar. Doğrulanmış ev üyesi kendi evinin ortak işlemlerine katılır. Yönetici üye yetkilerine ek olarak davet, ev ayarları, üye çıkarma ve devir teklifi yönetir. Rol merkezi ownerID ile belirlenir; ad veya e-posta rol değildir. Son uygun üye arşivleyince yalnız kendisine salt okunur hak tanınır.

## Ürün kapsamı
Kayıt/giriş/doğrulama/profil; ev oluşturma/davet/üyelik; kişisel ve ortak görev CRUD; sorumlu/üstlenme/gerçek yapan ayrımı; günlük/haftalık tekrar ve dönüşümlü sıra; güvenli geri alma ve gerçekleşme geçmişi; ayrılan üye görevlerinin önizlemeli toplu onarımı; alışveriş; tam kuruşlu eşit/özel pay; gider ve fatura; kısmi ödeme ve karşılıklı düzeltme; sürümlü finans; aylık boş dönem şablonları; alıcıya özel bildirim merkezi; hesap görünürlük tercihleri ve ayrı cihaz alarmları; karşılıklı yönetici devri; son üye arşivi; masrafa tek JPEG/PNG/PDF belgesi ve dokunmatik inceleme.

## Platform ve veri sınırı
Gerçek çalışma hedefi iOS'tur. Android proje iskeleti bulunabilir; PDF, alarmlar ve Firebase akışları Android'de doğrulanmadan tam Android desteği beyan edilmez. Kişisel kayıtlar cihazda hesaplara ayrılır; ortak işlevler gerçek Firebase Auth/Firestore/Storage üzerinden çalışır. Bu ayrım online ders şartını statik/demo verilerle karşılama anlamına gelmez.

## Teslim sınırı
Banka transferi, OCR/LLM, uzaktan push, hesap silme/Apple ile giriş, çoklu belge, Word/Excel, arşivi yeniden açma ve App Store yayını bu kabul kapsamına dahil değildir. Kullanıcıya gerçek olmayan kontrol veya tamamlandı izlenimi gösterilmez. Alarmlar cihaz koşullarına; gerçek online çalışma yetkili backend yapılandırmasına bağlıdır.

## Başarı ölçütü
Dersin bütün DR kapıları, 16 veri yapısının iş gerekçesi/kalıcılığı, 15 ekranın navigasyonu, pozitif/negatif backend yetki testleri ve gerçek iOS kullanım kabulü birlikte değerlendirilir. Geliştirme promptları, gerçek uygulama davranışı ve test kanıtları arasında tutarlılık aranır.

## Sonradan eklenen okuma kılavuzu

Güncel ürün için [gereksinimleri](02-gereksinimler.md) ve [uygulama sırasını](../prompts/README.md) izle. Tarihsel bir talimatın etkisini araştırırken [gerçek girdiyi](../prompts/kayitlar/README.md) ve [sonuç bağlantısını](08-izlenebilirlik.md) birlikte aç. Örneğin ortak alışverişte bir üye ürünü üstlenir, ikinci üye aynı adı görür. Bu akış K-06-03 ve EV-26 ile izlenir.
