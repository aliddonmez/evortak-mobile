# EV-39 — Kalan finans tek modül
DEV-041 / v1.0 koddan önce. [Tam sürümlü sözleşme](../../modules/finans-v2.md). Öğretmen şartları + AGENTS + KALAN-PLAN Faz 4–5; HTML yardımcı. Mevcut finans politikasını değiştirme. 11/14 başlangıç; kanıtla 14/14 hedef. Sonraki modül yok.

1. **P-EV-39.1 — V2 codec ve canonical domain:** V1/2 ayrımı, kayıpsız eski ID/para/history, canonical ödeme ve her karşılıklı istek ayrı kimlik, geçici hydrated aggregate. AC-39.1/2/3.
2. **P-EV-39.2 — Doğrulanmış göç:** immutable V1 archive + marker, sıralı cursor, exact payment/history adımı, resume/abort/restart/atomic active; eski istemci/yarım aktivasyon/rollback ret. AC-39.4/5/6/7.
3. **P-EV-39.3 — Canonical finans transaction:** ödeme/rezerv/onay/ret/withdraw ve request/accept/reject karşılıklı correction; gider proje/guard/canonical/notification atomik, yetki/stale/parallel koruması. AC-39.8/9/10.
4. **P-EV-39.4 — Bağımsız fatura şablonu:** eski seri/dönem ID, creator-only düzenle/durdur/devam; eski gider değişmez; yeni ay boş/borçsuz deterministik, ay sonu/ayrılan payer. AC-39.11/12.
5. **P-EV-39.5 — MVVM ve gerçek sorgu/UI:** ayrı port/codec, UID-home scope; şablon ve canonical taraf/durum geçmişi, loading/error/empty/cache/iptal/320-2x; migration progress/abort. Alarmın gerçek gidere bağlılığı. AC-39.13/14.
6. **P-EV-39.6 — Doğrudan sınır ve regresyon:** büyük history/500 ödeme, 12→12 farklı kişi, belge boyutu/write/access/expression limitleri; gerçek adapter, yetkisiz/yarış/eski şema; etkilenen ev/görev/alışveriş/alarm regresyonu. AC-39.15/16.
7. **P-EV-39.7 — Teslim ve kanıt:** kaynak-test izi, tüm değişen şema/yetki/karar ve gerçek envanter; normal imzalı veri koruyan sürüm, yalnız Flutter rules/indexler; tek manuel paket ve bekle. AC-39.17/18.

| Kabul | Ölçülebilir koşul |
|---|---|
| AC-EV-39.1 | Eski gider/ödeme/op/series/dönem kimlikleri aynı; V1 veri boş sayılmaz |
| AC-EV-39.2 | Active V2 ödeme tek canonical kaynaktır; giderde değiştirilebilir kopya yok |
| AC-EV-39.3 | Her eski gerçek request/decision, kendi doğru correction kaydına; olmayan history uydurulmaz |
| AC-EV-39.4 | Göç init/archive/lock ve cursor adımları rules kanıtlı, skip/forgery ret |
| AC-EV-39.5 | Yarım göç resume ve retry aynı sonucu verir; source guard/borç aynı |
| AC-EV-39.6 | Abort V1'i açar, restart doğru revision'dan; active eski snapshot'a dönemez |
| AC-EV-39.7 | Tamamlanmamış göç active olamaz, eski istemci active para yazamaz |
| AC-EV-39.8 | Mevcut kuruş/rezerv/taraf/onay/ret/withdraw/borç korumaları aynı |
| AC-EV-39.9 | Karşılıklı correction sadece taraf/karşı taraf, tek pending, ayrı ret/yeni istek, stale ret |
| AC-EV-39.10 | Canonical/gider/proof/guard/bildirim atomik; çift para/tekrar olay yok |
| AC-EV-39.11 | Şablon bağımsız CRUD yaşam döngüsü; eski gider düzenlenmez, yetkisiz ret |
| AC-EV-39.12 | Yeni ay boş/ödenmemiş ve tek ID; anchor/ay sonu/ayrılmış payer doğru |
| AC-EV-39.13 | Gerçek ev/taraf/durum sorgu ve kalıcı geçmiş; hesap/ev/late/iptal sınırı |
| AC-EV-39.14 | UI 320/2x; yalnız gerçek gider alarmı, mevcut cihaz/OS davranışı aynı |
| AC-EV-39.15 | 500 ödeme/1000 history ve 12→12 değişim emulator gerçek sınır kanıtlı |
| AC-EV-39.16 | Gerekli domain/VM/widget/adapter ve etkilenen geniş backend/alarm regresyonu geçer |
| AC-EV-39.17 | İmzalı veri koruyan sürüm, ücretsiz yalnız Flutter yayın; gerçek kanıt dosyası |
| AC-EV-39.18 | Tam iz/belgeler/gerçek envanter, tek manuel Ali/Saner/Mert paketi; sonraki modül yok |

## v1.1 — İfade bütçesi ayrımı (ilgili düzeltmeden önce)
Gerçek V2 writer testinde 1000 ifade bütçesi aşıldı. V1 ödeme doğrulaması kendi değişmeyen yolunda kalır; V2 proof ödeme geçişini doğrular, atomik canonical ödeme yazısı aynı gider/state çiftine bağlı iki fCounter kontrolünü taşır. Bu kontroller kaldırılmaz; ayrı yazı doğrulamasında aynı transaction için kanıtlanır. Böylece tek yazıdaki ifade bütçesi küçülür. P/AC sayıları değişmez; doğrudan limit testleri tekrar gerekir.

## v1.2 — Dönem düğmesinin tekrar anlamı (ilgili düzenlemeden önce)
Eski gider ayrıntısındaki Sonraki ayı hazırla, her çağrıda o giderin bir sonraki ayını hedefler; aynı eski giderden tekrar aynı dönem döner, yeni ay atlamaz. Bağımsız şablon kartı ise şablonun son hazırlanmış döneminden sonraki ayı açık kullanıcı eylemiyle açar. İkisi aynı deterministic gider kimliğini/tek canonical şablonu kullanır. UI yalnız V1 kayıtta eski kaydı hazırla eylemini gösterir; aktif V2'de boş yere göç teklif etmez. Ayrıntıdaki correction geçmişi ev geneli filtreleri yüzünden sessizce eksilmiş tam geçmiş gibi sunulmaz; tüm geçmişi yenile filtresini sıfırlar. P/AC sayısı değişmez.

v1.2 son sınır ayrıntısı (ilgili kontrol eklenmeden önce): yeni V2 gider yalnız boş paymentIDs ile doğar; var olmayan canonical kayda sahte bağlantı bırakılamaz. Düzeltme revision kesin int'tir. Bağımsız liste codec'i alan/taraf/status/tutar tiplerini doğrular; bozuk kayıt boş sayılmaz.

v1.2 eski istemci kapısı (ilgili kurala eklenmeden önce): bağımsız billTemplate oluştuğunda V1'in eski giderin monthly alanından dönem açması reddedilir. Böylece durdurulmuş veya düzenlenmiş canonical şablon eski istemciyle aşılmaz. Şablon oluşmamış eski seriler V1 uyumluluğunu korur; güncel istemci V2 prepare ile canonical şablonu kullanır. Gereken iki V1 ret ve mevcut V1/V2 pozitif testleri hedefli doğrulanır.
