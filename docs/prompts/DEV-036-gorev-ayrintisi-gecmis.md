# DEV-036 — Görev ayrıntısı ve gerçekleşme geçmişini tamamla

23 Aralık 2026

Kullanıcının gerçek görevi: “Görev ayrıntısı ve gerçekleşme geçmişi modülünü baştan sona tamamla.” AGENTS/KALAN-PLAN/özgün öğretmen şartları/PDD örneği ve HTML referansı korunacak. Ayrı detay, gerçek backend geçmişi, doğru sorumlu/üstlenen/yapan/tekrar/sıra/undo; görev silinse/değişse geçmiş korunsun, legacy geçmiş uydurulmasın. PDD koddan önce, MVVM+Repository, gerekli hedefli ve riske göre regresyon testleri, veri korunan sürüm; sonunda tek Ali/Saner/Mert manuel paket ve kullanıcı sonucunu bekleme. Sonraki modül yok.

Teknik sözleşme [EV-34 v1.0](kumeler/34-gorev-ayrintisi-gecmis.md), P-34.1…6 koddan önce hazırlandı. Mevcut offline batch/revision korunarak optional task completionId + ayrı history event atomik bağlanacak. Generic repository'de yalnız ilgili codec yazı kancası ve default no-op related-write kancası; shopping davranışı değişmez. Finance/Storage/ücretli plan yok. [Gerçek sonuç](../dogrulama/DEV-036.md).
