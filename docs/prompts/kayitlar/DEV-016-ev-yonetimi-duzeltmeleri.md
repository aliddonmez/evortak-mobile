# DEV-016 — Ev yönetimi ve yenileme bulguları

20 Aralık 2026 · EV-16 v1.0 / P-EV-16.1…4. Koddan önce görev kaydı.

## Gerçek görev

Kullanıcının ad/üye satırı yanıp sönme ve offline sonrası retry takılması bulgularını düzelt. Okumalarda zorla auth yenileme döngüsünü kaldır, aynı evde eski görünen adları yüklemede koru, bounded request/late result davranışını test et. Owner ev kapatma/silme, atomik üye çıkarma ve bitmiş davet geçmişi kaldırmayı ayrı onaylı UI+VM+repository+rules olarak ekle. EV-16 sözleşmesi geçerlidir. Demo emulator/birim/widget/regresyon/normal iOS kontrolü yap; sadece test edilmiş ayrı Flutter rules yayımla. Kullanıcının gerçek evini, üyelerini veya davetlerini test için silme. Kişisel kayıt ve Swift ortamını koru. Sonuç ve manuel bulguları gerçekte oldukları şekilde kaydet.

## Sonuç

Kod ve yayın tamam; 80 Flutter testi / 89 demo rules kontrolü, analiz, normal iOS ve dört dosya hash koruması geçti. Gerçek ad/offline/yönetim manuel tekrar kabulü bekliyor. [Gerçek sonuç](../../dogrulama/DEV-016.md).
