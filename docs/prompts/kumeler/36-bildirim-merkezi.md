# EV-36 — Bildirim merkezi ve hesaba bağlı tercihler
23 Aralık 2026 · güncel v1.1; ilk v1.0 koddan önce DEV-038, v1.1 ilgili toplu sınır değişikliğinden önce. [Tam veri/olay/yetki/UI sözleşmesi](../../modules/bildirim-merkezi.md), AGENTS/KALAN-PLAN, UR-10/K-10-01…03 ve DR-02/03/04/07/08 esas. Üçüncü kişi HTML yardımcı referans; demo üretim değildir.

### P-EV-36.1 — Domain ve ölçülebilir olay planı
Sözleşmedeki D09/D10 tip/alan/null/ID kuralları ve saf görev/ödeme/join alıcı planı; actor/alıcı ayrımı, deterministic ID, tercihler yalnız görünürlük. AC-36.1/2.
### P-EV-36.2 — Atomik üretim ve backend yetki
Gerçek task save/finance transaction/invite accept aynı atomik pakete plan ekler; rules aynı kaynak geçişi ve alıcıyı doğrular. Private içerik immutable, recipient metadata dışında update yok. Mevcut yetki/borç/history korunur; 10/20/1000 bütçe hedefli ölçülür. AC-36.3/4/5.
### P-EV-36.3 — Repository/VM ve UID kapsamı
Firestore inbox live page+cursor, cache/pending/hata, transaction tercih revision, okundu/gizle/restore; eski hesap sonuçları atılır. Server güncel üyelik ile open guard, bozuk kaynak boş başarı değil. AC-36.6/7.
### P-EV-36.4 — Gerçek navigasyon ve tercihler
Hesabım girişi/rozet, bildirim listesi/filtre/ayarlar ve görev/masraf/Evim route'u; 320/2x, loading/error/empty/iptal, scope kaybında içerik gizleme. Cihaz alarmı ayrı, push iddiası yok. AC-36.8/9.
### P-EV-36.5 — Hedefli test ve korunmuş sürüm
Domain/VM/widget/adaptör + doğrudan rules alıcı/olay/sahte mesaj/duplicate/yarış/üyelik/eski veri, max finans ve görev/alarm regresyonu; analiz ve imzalı native veri koruyan sürüm. Etkilenmeyen tüm uygulama gereksiz tekrar değil. AC-36.10/11.
### P-EV-36.6 — Kanıt ve tek kabul paketi
Kaynak-test izi/veri/UI/yetki/envanter ve gerçek DEV sonucu. Ancak uygulandı/doğrulandıysa 10/13; final 15+15 değil. Ali yönetici, Saner/Mert üye açıklamalı tek manuel paket; sonuç beklenir, devir modülü yok. AC-36.12.

| Kabul | Ölçülebilir sonuç |
|---|---|
| AC-EV-36.1 | Katı D09/D10 codec; missing prefs default, bozuk belge hata; OS alanı yok |
| AC-EV-36.2 | Mert Saner sorumlu task'ı üstlenir→yalnız Saner; self/ilgisiz alıcı yok; ödeme karşı tarafı/join yönetici doğru |
| AC-EV-36.3 | Gerçek batch/transaction'da doğrulanan kaynak olmadan create ret, forged actor/type/alıcı/zaman ret |
| AC-EV-36.4 | Aynı olay duplicate/replay çoğalmaz; yeni revision yeni olay; notification immutable ve private |
| AC-EV-36.5 | Önceki görev/history/finans/borç/join yetkileri geçer; ilgili en büyük batch bütçede |
| AC-EV-36.6 | Tercih/read/hidden kalıcı; UID/ev değişiminde eski callback içerik/yazı sızdırmaz |
| AC-EV-36.7 | Güncel server üyelik doğrulanmadan link açılmaz; üyelik kaybı/başka ev/eski kaynak engelli |
| AC-EV-36.8 | E13 giriş/rozet/okundu/gizle/restore/sayfalama/ilgili kayıt gerçek; iptal yazmaz |
| AC-EV-36.9 | 320/2x ve loading/error/empty/cache/pending durumları açık |
| AC-EV-36.10 | Yerel görev/fatura alarmı/izin davranışı korunur; tercih uzaktan OS açmaz; push yok |
| AC-EV-36.11 | Hedefli test/analiz/normal imzalı native/yayın ve veri koruma gerçek kanıtlı |
| AC-EV-36.12 | Belgeler/iz/gerçek 10/13 ve tek manuel paket; kullanıcı sonucu bekler |

Çıktı sınırı: notifications feature/workspace, main/session/EvOrtak/account composition; task/finance/invite repository entegrasyonu; ilgili rules/test/tool/docs. Finans şeması/para politikası, Storage/Functions/Blaze/push, Swift, veri silme ve izinsiz Git dışarıda.

## v1.1 — Toplu görev alıcı sınırı (ilgili düzeltmeden önce)
Toplu görev onarımında aynı işlemde aynı alıcıya yönelen aynı tür atama olayları tek bildirimde birleştirilir; kaynak ilk gerçek değişen görevdir, UI görev sorumluluğu güncellendi der ve o ayrıntıyı açar. Görevlerin tamamının asıl atomik onarımı korunur; bildirim sayısı görev sayısıyla büyümez. Birleştirme mesajı görev adedi veya bütün görevler için tamamlanma iddiası içermez. Normal tek görev claim/complete ve farklı yeni tekrar olayları kendi türleriyle kalır. AC-36.2/5 gerçek çok görevli batch ile doğrulanır. Yeni P/AC/yapı yok.
