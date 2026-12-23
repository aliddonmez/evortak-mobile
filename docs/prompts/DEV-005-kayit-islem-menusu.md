# DEV-005 — Swift kayıt işlem menüsüne uyarlama

Tarih: 17 Aralık 2026. Hazırlayan: asistan. Tür: sunum düzeltmesi.
Referans: AGENTS.md, ekran sözleşmesi v0.2, UR-04/06 ve DR-06.

## Kullanılan teknik görev

Görev ve alışveriş kartlarının Düzenle/Sil menülerini Swift Menu düzenine yaklaştır: normal ağırlıkta iOS yazı biçimi, yuvarlak kompakt yüzey, sağda kalem/çöp simgeleri ve kırmızı yıkıcı Sil eylemi. İki alanda ortak sunum bileşeni kullan. Tamamlanan görevde Düzenle gizli kalmalı, busy koruması ve mevcut seçim/iptal/silme onayı akışı korunmalı. Domain, ViewModel veya kayıt biçimini değiştirme. Analiz, mevcut regresyonlar ve iOS derlemesiyle kontrol et; simülatörde menüyü açıp yazma yapmadan doğrula.

## Sonuç

Uygulandı. Ortak RecordActions sunum bileşeni iki alana bağlandı; 29 regresyon testi, analiz ve iOS derlemesi geçti. Canlı görev menüsü incelendi. Ayrıntı: ../dogrulama/DEV-005.md.
