# EV-30 — Prototip referansıyla Masraflar sekmesi

22 Aralık 2026 · v1.0 · Koddan önce. Kullanıcı verdiği HTML'deki Alışveriş yanındaki Masraflar sekmesini inceleyip benzer düzen istedi. [Prototip değerlendirmesi](../../PROTOTIP-REFERANSI.md), UR-07, EV-29 ve öğretmenin çalışan ekran/dürüst kanıt şartı geçerli. HTML salt okunur incelendi: alt gezinme Bugün/İşler/Alışveriş/Masraflar/Evim, Ortak masraflar başlığı, kartlar, kalan pay ve fiş/fatura grupları. Birebir kopya talebi yok; mevcut Bugün/Alışveriş/Hesabım düzenine Masraflar eklenir, İşler veya Evim adıyla yeni kopya sekme oluşturulmaz.

### P-EV-30.1 — Gerçek kapsamla sekme ve giriş
Bugün → Alışveriş → Masraflar → Hesabım; anlamlı AppTab sabitleriyle Hesabım/davet indeksi birlikte güncellensin. Masraflar sayfası prototipin başlık, kısa alt metin, receipt simgesi ve gruplu kart yaklaşımını mevcut SwiftPalette ile sunsun. Çalışan Paylaşımı hesapla eylemi EV-29 sayfasına güncel ev modeliyle gider. Guest/doğrulanmamış/evsiz kullanıcıya doğru açıklama ve Hesabıma git; kaynak yükleme/hata ve retry gerçek VM durumu. Yeni ağ okuması sırf sekme build edildi diye başlatılmaz. Ortak masraf kaydı/borç yokken sahte 0 bakiye/boş veri sorgusu/işlevsiz Masraf ekle/ödeme butonu gösterilmez; kapsam açık. Eski Evim kısayolu aynı sayfaya gider. AC-EV-30.1/2/3.

### P-EV-30.2 — Dar navigasyon kanıtı
Yeni sekme sırası, guest→Hesabım, verified/evli→gerçek paylaştırma, loading/error/evsiz, üyelik/UID değişimi ve 320/2x testleri; etkilenen hesap sekmesi şifre temizliği ve davet→Hesabım/UID route testi hedefli koşulsun. Para aritmetiği/backend değişmediği için bütün domain/security paketi tekrar yok. Analiz, normal önbellekli iOS/veri koruma; PDD/ekran/prototip izi ve gerçek sonuç güncellensin. AC-EV-30.4.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-30.1 | Masraflar Alışveriş yanında, Hesabım ve davet bağlantısı doğru sekmeye gider |
| AC-EV-30.2 | Gerçek evli kullanıcı mevcut hesaplama sayfasına ulaşır; guest/verify/evsiz/loading/hata doğru |
| AC-EV-30.3 | Kimlik/üyelik değişiminde eski kişiler/hesaplama taşınmaz; 320/2x kullanılabilir, sahte bakiye/kayıt yok |
| AC-EV-30.4 | Hedefli gerçek kanıt, normal iOS/veri ve teslim belgeleri tutarlı; finans veya 15+15 bitmiş sayılmaz |

[Gerçek görev](../DEV-032-masraflar-sekmesi.md), [sonuç](../../dogrulama/DEV-032.md). Kalıcı gider/pay, ödeme, fatura ve fiş sonraki modüllerdir; bu talep onların backend/yetki politikasını değiştirmez.
