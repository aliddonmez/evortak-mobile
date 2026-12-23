# EV-38 — Karşılıklı yönetici devri
23 Aralık 2026 · v1.0 koddan önce DEV-040. [Tam sözleşme](../../modules/yonetici-devri.md); AGENTS/KALAN-PLAN, öğretmen PDD ve UR-11/K-11-02/DR-02/03/04/07/08. HTML yardımcı; finans/üyelik/alarmlar korunur. Hedef yalnız gerçek kanıtla 11/14.

### P-EV-38.1 — Saf talep ve durum kuralları
D11 on alan, pending/terminal/revision/tarih/aktör, target membership nesli; eski optional pointer/epoch uyumu. Kendi/ayrılmış hedef ve stale karar tanımlı. AC-38.1/2.
### P-EV-38.2 — Atomik yönetici ve backend yetki
Offer+pointer, accept+owner+epoch+pointer, reject/cancel+pointer aynı transaction. Tek pending/UUID history, yalnız rolün gerçek aktörü, immutable final. Ayrılıp yeniden gelen hedefe eski karar yok; kapanmış ev ret. Borç devirle silinmez. AC-38.3/4/5/6.
### P-EV-38.3 — Eski davet ve bildirim entegrasyonu
Kabulde adminEpoch ilerler; yeni invite.ownerEpoch, eski belgede default. Önceki dönem aktif davet preview/accept ret, eski owner geri gelince de canlanmaz; mantıksal superseded history. Aynı source transaction D10 target/sender bildirimini ekler ve devir route'una götürür; metadata yetki vermez. AC-38.7/8.
### P-EV-38.4 — MVVM ve ayrı ekran
UID factory/port/repository + page-owned VM; server membership/live/cache/pending/error/late guard. Evim'den E14, aktif hedef/teklif, pending ve rol kararları, terminal liste/yenile/iptal ve 320/2x. Backend rolü UI'da erken yazma. AC-38.9/10.
### P-EV-38.5 — Gerçek hedefli ve etkilenen regresyon
Saf/VM/widget/gerçek adapter→backend; self/outsider/yanlış actor/iki yönlü eksik atomik parça, departed/rejoin, duplicate/stale/paralel/kapalı ev; mevcut finans/üyelik/davet/bildirim korumaları ve byte invariants. Analiz ve normal imzalı veri koruyan iOS. AC-38.11.
### P-EV-38.6 — Belgeler/yayın/tek kabul
Gerçek kaynak-test izi, veri/UI/UR/yetki/karar/envanter; yalnız kanıtla 11/14, final 15/15 değil. Yalnız evortak-flutter rules yayını; tek Ali yönetici/Saner-Mert üye manuel paket, sonucu bekle; sonraki modül yok. AC-38.12.

| Kabul | Ölçülebilir koşul |
|---|---|
| AC-EV-38.1 | Katı 10 alan/revision/tarih model; eski missing pointer/epoch uyumlu |
| AC-EV-38.2 | Teklif sadece başka aktif aynı ev üyesine, rol henüz değişmez |
| AC-EV-38.3 | Teklif ve pointer iki yönlü atomik; tek pending, paralel teklif ezmez |
| AC-EV-38.4 | Yalnız aynı nesilde hedef kabul/reddeder; yalnız gönderen manager iptal; kendine/yetkisiz ret |
| AC-EV-38.5 | Kabulde request+owner+epoch atomik; üye listesi/finans aynı, eski manager üye |
| AC-EV-38.6 | Terminal/stale/tekrar/paralel karar, target leave-rejoin ve kapalı ev ret/tek sonuç |
| AC-EV-38.7 | Eski dönem davetleri kabul/preview ve eski manager'a dönüşte geçersiz; yeni manager daveti çalışır |
| AC-EV-38.8 | Doğru alıcıya tekil source bildirim, link yalnız devir ekranı; tıklama karar vermez |
| AC-EV-38.9 | UID/home/verified/dispose/late/offline eski veri veya rol başarısı sızdırmaz |
| AC-EV-38.10 | Ayrı E14/nav, role controls, confirm/iptal/hata/empty/320-2x işlevli |
| AC-EV-38.11 | Gerçek gerekli test/analiz/native/Keychain ve kişisel hash; eski finans kapısı korunur |
| AC-EV-38.12 | Tam belge/iz/yayın/gerçek 11/14, tek manuel paket, sonraki modül yok |

Çıktı: admin_transfers feature, household factory/page ve invitation epoch compatibility, notification types/proof/route, ilgili rules/tests/tools/docs. Finans canonical şema/ödemeler/yerel alarmlar, Storage/Blaze/Swift/Git veya gerçek kullanıcı verisini otomatik değiştirme dışarıda.

## v1.1 — Bildirimdeki talebe odak (ilgili değişiklikten önce)
AC-38.8: devir bildirimi sourceID'yi E14'e geçirir. Son 50 dışında da olsa aynı evde o talep server'dan okunur ve ayrıca gösterilir; tıklamak yeni/başka teklife karar değildir. Varsayılan Evim girişi son 50/pending görünümüdür. Yetki/UID/nesil ve terminal immutable sınırları aynı; yeni ekran veya P/AC yok.

v1.1 UI ayrıntısı (ilgili değişiklikten önce): Household modelinde optional adminEpoch okunur; Evim açıkken owner veya dönem değiştiğinde eski davet listesi temizlenip yeni yönetici için tekrar yüklenir. A→B→A snapshot birleşmesinde de eski aktif davet kartı kalmaz; metadata ayrı yapı sayılmaz.
