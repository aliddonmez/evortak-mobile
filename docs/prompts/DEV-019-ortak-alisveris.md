# DEV-019 — Ortak alışveriş

21 Aralık 2026 · Yeni geliştirme; asistan tarafından hazırlanmış teknik görev, kullanıcı devam talimatı kapsamında.

Kullanıcı son beş hedefli testi geçti bildirdi: ad kararlılığı, offline→online yenileme, aynı satır yönetim eylemi, ayrılma iptali ve ayrılma/yeni davetle dönüş. Bu beşli tüm eski 49 test veya ev silme kabulü değildir.

## Kullanılan gerçek görev
EV-17 v1.0 P-EV-17.1…5 tam metinleri yukarıdaki sırayla uygulanır: [koddan önceki sözleşme](kumeler/17-ortak-alisveris.md). Mevcut kişisel alışveriş UI/VM/repository ve HouseholdWorkspace incelendi; ortak alışveriş ilk sınırlı backend dilimi seçildi. Kullanıcı depolama işini bıraktı; hiçbir arşiv/taşıma/temizleme bu göreve dahil değil. Eski DEV-001…018 değiştirilmez. Sonuç [DEV-019](../dogrulama/DEV-019.md) içinde gerçek kontrollerle yazılacak.
