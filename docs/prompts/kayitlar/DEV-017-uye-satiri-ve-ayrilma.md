# DEV-017 — Üye satırı ve gönüllü ayrılma

20 Aralık 2026 · EV-16 v1.1 / P-EV-16.5 / AC-EV-16.8…10. Koddan önce görev kaydı.

## Gerçek görev

Kullanıcı Evden çıkar yazısının kişi yanında olmasını ve üyelerin kendi istekleriyle ayrılabilmesini istedi. Üye adı solda/eylem sağda mevcut SwiftStyle satırını düzenle. Sıradan üyenin kendi satırına açık onaylı Evden ayrıl ekle; owner ayrılamasın, ev sahipsiz kalmasın. Repository/VM/Firestore transaction ve rules'da yalnız kendi listesi/current/profili üçlü atomik kaldırmayı zorunlu tut. Kişisel veri/Auth/Swift korunur. Gerçek kullanıcı üyeliğini test için kaldırma. Dar ekran/büyük metin/onay/iptal/busy/hata/owner/yetkisiz/yarım geçiş ve yeni üyelik senaryolarını test et. Analiz/full suite/normal imzalı iOS update ve test edilmiş Flutter rules yayını, güncel PDD/kanıt kayıtları tamamla.

## Sonuç

Kişi yanında eylem ve sıradan üye gönüllü ayrılma tamamlandı. 84 Flutter / 114 demo kontrolü, analiz, normal iOS ve test edilmiş Flutter rules yayını geçti. Gerçek kullanıcı ayrılma kabulü bekliyor. [Gerçek sonuç](../../dogrulama/DEV-017.md).
