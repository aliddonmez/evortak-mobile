# DEV-004 — Çalışan Swift uygulamasından ekran/akış incelemesi

Tarih: 17 Aralık 2026 · Tür: referans inceleme ve görsel uyarlama · Hazırlayan: asistan.
Durum: erişilebilir referans incelemesi ve ilk form düzeltmeleri tamamlandı; tam ekran eşliği bekliyor. Referans: aktarım planı, ekran sözleşmesi ve mevcut Flutter kodu.

## Teknik görev

Kurulu Swift uygulamasını çalıştırarak ekranları ve akışları incele. Salt kaynak koddaki SwiftUI deklarasyonlarından görünümü tahmin etme; iOS'un çalışan sürümündeki yerleşim ve sistem kontrollerini esas al. Mevcut Swift hesabından çıkma; ev/görev/alışveriş/davet verisini değiştirme. Formları açıp incele ve kaydetmeden kapat. Mevcut oturumdan erişilemeyen durumları erişildi diye gösterme; kaynak koduyla bulunan ve canlı görülen durumları ayır.

Gerekirse giriş ekranını incelemek için aynı imzalı referans uygulamayı ayrı, mevcut Swift oturumundan bağımsız simülatöre kur; yeni hesap veya davet üretme, canlı Firebase'e yazma. Görev/alışverişin farklılıklarını, hesap/ev/davet eksiklerini ve gerçek iOS alt sekme/modal biçimini kayıt altına al. Görünüm karşılaştırmasında mümkün olduğunca aynı cihaz boyutu kullan. Flutter işlevlerini ve mevcut testleri koru; henüz uygulaması olmayan alanları sahte başarıyla doldurma. Eski kaynaklar ve Swift kodu değiştirilmez; public belgelere kişisel ad/e-posta/davet kimliği yazılmaz.

Bu çalışma kullanıcıdan ekran görüntüsü istemeden erişilebilir çalışan referansı kullanma yöntemidir. Ekran listesi ve doğrulama sonuca eklenecek. Uzak push/deploy yapılmayacak.

## Sonuç

Canlı erişilebilir referans ekranları incelendi; gözlemler ve kalan farklar ekran sözleşmesine işlendi. Mevcut görev/alışveriş editörlerine büyük sol başlık ve kapsül kontroller eklendi. Alışveriş formu kompakt ve klavyeye uyarlanır oldu; gruplar/başlıklar referansa yaklaştırıldı. Hesap/ev backend aktarımı ve sistem cam alt çubuğu tamamlanmadı. Ayrıntılar: ../05-ekranlar-ve-akislar.md ve ../dogrulama/DEV-004.md.
