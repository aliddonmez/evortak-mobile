# EvOrtak — Bütün kabul koşullarının belge ve kanıt matrisi

**Güncel ek — DEV-041:** [Finans V2](../modules/finans-v2.md), [gerçek kanıt](../dogrulama/DEV-041.md). Gerçek 14 yapı/14 ekran; 12 UR/56 K/8 DR. Tarihli eski kayıtlar kendi aşamasına aittir.

20 Aralık 2026 · DEV-018 güncel kapsam denetimi. 02 belgesindeki **51 K koşulunun tamamı** aşağıda yer alır; hiçbir koşul sırf belge sayısını doldurmak için geçti işaretlenmez. K kimliğinin tam metni gereksinim belgesindedir. EV kümelerinde ilgili P ve AC ayrıntıları, PDD eşleştirmesinde eski 52 ve EV-15 ile eklenen 19 testin gerçek bağlantıları vardır. 20 Aralık durum güncellemesi DEV-014'tür.

| K koşulu | Ayrıntılı sözleşme | Prompt grubu | Uygulama durumu | Kanıt / boşluk |
|---|---|---|---|---|
| K-01-01 | [Hesap](../modules/hesap.md), [kalıcılık](../modules/kalicilik.md) | EV-03/08/15 | Flutter hesap/yerel ayrım ve ev verified kapısı var; canlı ev kabulü bekliyor | DEV-018: 84 Flutter / 114 demo; dokuz hesap testi kullanıcı kabulü geçti; yeni ev manuel kabulü bekliyor |
| K-01-02 | [Hesap](../modules/hesap.md), [kalıcılık](../modules/kalicilik.md) | EV-03/08/15 | Flutter hesap/yerel ayrım ve ev verified kapısı var; canlı ev kabulü bekliyor | DEV-018: 84 Flutter / 114 demo; dokuz hesap testi kullanıcı kabulü geçti; yeni ev manuel kabulü bekliyor |
| K-01-03 | [Hesap](../modules/hesap.md), [kalıcılık](../modules/kalicilik.md) | EV-03/08/15 | Flutter hesap/yerel ayrım ve ev verified kapısı var; canlı ev kabulü bekliyor | DEV-018: 84 Flutter / 114 demo; dokuz hesap testi kullanıcı kabulü geçti; yeni ev manuel kabulü bekliyor |
| K-01-04 | [Hesap](../modules/hesap.md), [kalıcılık](../modules/kalicilik.md) | EV-03/08/15 | Flutter hesap/yerel ayrım ve ev verified kapısı var; canlı ev kabulü bekliyor | DEV-018: 84 Flutter / 114 demo; dokuz hesap testi kullanıcı kabulü geçti; yeni ev manuel kabulü bekliyor |
| K-01-05 | [Hesap](../modules/hesap.md) | [EV-25](../prompts/25-hesap-ad-soyad.md) | Mevcut hesap profil adı implementasyonu | [DEV-027 tarihsel gerçek kanıtı](../dogrulama/DEV-027.md); bu tur yeni test değil |
| K-02-01 | [Flutter ev/davet](../modules/ev-davet.md) | EV-15; EV-09/12 kaynak | Kod/UI/atomik rules var; DEV-015 yayın tamam; canlı iki hesap kabulü bekliyor | DEV-018: 84 Flutter / 114 demo kontrollerinin ilgili alt kısmı; üretim manuel kabulü değil |
| K-02-02 | [Flutter ev/davet](../modules/ev-davet.md) | EV-15; EV-09/12 kaynak | Kod/UI/atomik rules var; DEV-015 yayın tamam; canlı iki hesap kabulü bekliyor | DEV-018: 84 Flutter / 114 demo kontrollerinin ilgili alt kısmı; üretim manuel kabulü değil |
| K-02-03 | [Flutter ev/davet](../modules/ev-davet.md) | EV-15; EV-09/12 kaynak | Kod/UI/atomik rules var; DEV-015 yayın tamam; canlı iki hesap kabulü bekliyor | DEV-018: 84 Flutter / 114 demo kontrollerinin ilgili alt kısmı; üretim manuel kabulü değil |
| K-02-04 | [Flutter ev/davet](../modules/ev-davet.md) | EV-15; EV-09/12 kaynak | Kod/UI/atomik rules var; DEV-015 yayın tamam; canlı iki hesap kabulü bekliyor | DEV-018: 84 Flutter / 114 demo kontrollerinin ilgili alt kısmı; üretim manuel kabulü değil |
| K-03-01 | [Yetki](06-yetkilendirme.md), [ortak veri](yardimci-referanslar/ortak-veri-referansi.md) | EV-09/12/13 | EV-15 ev/ad/davet yetkisi var; ortak listeler henüz yok | 114 demo kontrolünün ev/üyelik alt kısmı; liste yetkileri/manuel kabul bekliyor |
| K-03-02 | [Kalıcılık](../modules/kalicilik.md), [yetki](06-yetkilendirme.md) | EV-03/08/15 | Guest/UID yerel ayrımı testli; kişisel Firestore CRUD yok | Yerel dosya/widget ve 9 hesap kullanıcı testi; remote kişisel veri yetki kabulü henüz değil |
| K-03-03 | [Yetki](06-yetkilendirme.md), [ortak veri](yardimci-referanslar/ortak-veri-referansi.md) | EV-09/12/13 | EV-15 ev/ad/davet yetkisi var; ortak listeler henüz yok | 114 demo kontrolünün ev/üyelik alt kısmı; liste yetkileri/manuel kabul bekliyor |
| K-03-04 | [Yetki](06-yetkilendirme.md), [ortak veri](yardimci-referanslar/ortak-veri-referansi.md) | EV-09/12/13 | EV-15 ev/ad/davet yetkisi var; ortak listeler henüz yok | 114 demo kontrolünün ev/üyelik alt kısmı; liste yetkileri/manuel kabul bekliyor |
| K-04-01 | [Görev](../modules/gorevler.md), [ortak veri](yardimci-referanslar/ortak-veri-referansi.md) | EV-02/04/13 | Flutter kişisel CRUD var; ortak yok | task_rules/view_models/personal_flows; yalnız ilgili yerel alt kapsam |
| K-04-02 | [Görev](../modules/gorevler.md), [ortak veri](yardimci-referanslar/ortak-veri-referansi.md) | EV-02/04/13 | Saf aktör/domain var; ortak UI/backend yok | task_rules/view_models/personal_flows; yalnız ilgili yerel alt kapsam |
| K-04-03 | [Görev](../modules/gorevler.md), [ortak veri](yardimci-referanslar/ortak-veri-referansi.md) | EV-02/04/13 | Saf aktör/domain var; ortak UI/backend yok | task_rules/view_models/personal_flows; yalnız ilgili yerel alt kapsam |
| K-04-04 | [Görev](../modules/gorevler.md), [ortak veri](yardimci-referanslar/ortak-veri-referansi.md) | EV-02/04/13 | Kayıp kayıtta VM hata var; ayrı ayrıntı/backend erişim akışı yok | task_rules/view_models/personal_flows; yalnız ilgili yerel alt kapsam |
| K-05-01 | [Görev](../modules/gorevler.md), [ortak veri](yardimci-referanslar/ortak-veri-referansi.md) | EV-02/04/13 | Yerel/saf dönüşüm ve geri alma var; sunucu atomikliği yok | TaskRules/VM geçmiş testleri |
| K-05-02 | [Görev](../modules/gorevler.md), [ortak veri](yardimci-referanslar/ortak-veri-referansi.md) | EV-02/04/13 | Yerel/saf dönüşüm ve geri alma var; sunucu atomikliği yok | TaskRules/VM geçmiş testleri |
| K-05-03 | [Görev](../modules/gorevler.md), [ortak veri](yardimci-referanslar/ortak-veri-referansi.md) | EV-02/04/13 | Yerel/saf dönüşüm ve geri alma var; sunucu atomikliği yok | TaskRules/VM geçmiş testleri |
| K-05-04 | [Görev](../modules/gorevler.md), [ortak veri](yardimci-referanslar/ortak-veri-referansi.md) | EV-02/04/13 | Flutter çok cihaz backend tamamlaması yok | Swift tarihsel kaynak; Flutter çakışma testi yok |
| K-05-05 | [Görevler](../modules/gorevler.md) | [EV-27](../prompts/27-ayrilan-uye-toplu-gorev-duzenleme.md) | Mevcut ayrılan üye görevlerini toplu onarım | [DEV-029 tarihsel kanıtı](../dogrulama/DEV-029.md); yeni 18 backend regresyonu DEV-036 içinde |
| K-05-06 | [Görev ayrıntısı/geçmiş](../modules/gorev-ayrintisi-gecmis.md) | [EV-34](../prompts/34-gorev-ayrintisi-gecmis.md) | Gerçek history ve detay uygulandı; legacy uydurulmaz | [Gerçek kanıt](../dogrulama/DEV-036.md), [manuel bekler](../dogrulama/GOREV-AYRINTISI-GECMIS-MANUEL-TESTLER.md) |
| K-06-01 | [Alışveriş](../modules/alisveris.md), [ortak veri](yardimci-referanslar/ortak-veri-referansi.md) | EV-03/05/13 | Flutter kişisel ürün/durum/yerel kalıcılık var; online ortak yok | shopping VM/widget/dosya alt kapsamı |
| K-06-02 | [Alışveriş](../modules/alisveris.md), [ortak veri](yardimci-referanslar/ortak-veri-referansi.md) | EV-03/05/13 | Flutter kişisel ürün/durum/yerel kalıcılık var; online ortak yok | shopping VM/widget/dosya alt kapsamı |
| K-06-03 | [Alışveriş](../modules/alisveris.md), [ortak veri](yardimci-referanslar/ortak-veri-referansi.md) | EV-03/05/13 | Alışveriş üstlenme uygulanmadı | Ne Flutter ne Swift için tamamlandı kanıtı var |
| K-06-04 | [Alışveriş](../modules/alisveris.md), [ortak veri](yardimci-referanslar/ortak-veri-referansi.md) | EV-03/05/13 | Flutter kişisel ürün/durum/yerel kalıcılık var; online ortak yok | shopping VM/widget/dosya alt kapsamı |
| K-07-01 | [Finans V2](../modules/finans-v2.md) | [EV-31](../prompts/31-masraflar-tam-modul.md) + [EV-39](../prompts/39-finans-v2.md) | V1 kabulü korunur; V2 otomatik testli, yeni kullanıcı kabulü bekler | [Gerçek kanıt](../dogrulama/DEV-041.md), [tek manuel paket](../dogrulama/FINANS-V2-MANUEL-TESTLER.md) |
| K-07-02 | [Finans V2](../modules/finans-v2.md) | [EV-31](../prompts/31-masraflar-tam-modul.md) + [EV-39](../prompts/39-finans-v2.md) | V1 kabulü korunur; V2 otomatik testli, yeni kullanıcı kabulü bekler | [Gerçek kanıt](../dogrulama/DEV-041.md), [tek manuel paket](../dogrulama/FINANS-V2-MANUEL-TESTLER.md) |
| K-07-03 | [Finans V2](../modules/finans-v2.md) | [EV-31](../prompts/31-masraflar-tam-modul.md) + [EV-39](../prompts/39-finans-v2.md) | V1 kabulü korunur; V2 otomatik testli, yeni kullanıcı kabulü bekler | [Gerçek kanıt](../dogrulama/DEV-041.md), [tek manuel paket](../dogrulama/FINANS-V2-MANUEL-TESTLER.md) |
| K-07-04 | [Finans V2](../modules/finans-v2.md) | [EV-31](../prompts/31-masraflar-tam-modul.md) + [EV-39](../prompts/39-finans-v2.md) | V1 kabulü korunur; V2 otomatik testli, yeni kullanıcı kabulü bekler | [Gerçek kanıt](../dogrulama/DEV-041.md), [tek manuel paket](../dogrulama/FINANS-V2-MANUEL-TESTLER.md) |
| K-07-05 | [Finans V2](../modules/finans-v2.md) | [EV-31](../prompts/31-masraflar-tam-modul.md) + [EV-39](../prompts/39-finans-v2.md) | V1 kabulü korunur; V2 otomatik testli, yeni kullanıcı kabulü bekler | [Gerçek kanıt](../dogrulama/DEV-041.md), [tek manuel paket](../dogrulama/FINANS-V2-MANUEL-TESTLER.md) |
| K-07-06 | [Finans V2](../modules/finans-v2.md) | [EV-31](../prompts/31-masraflar-tam-modul.md) + [EV-39](../prompts/39-finans-v2.md) | V1 kabulü korunur; V2 otomatik testli, yeni kullanıcı kabulü bekler | [Gerçek kanıt](../dogrulama/DEV-041.md), [tek manuel paket](../dogrulama/FINANS-V2-MANUEL-TESTLER.md) |
| K-08-01 | [Finans V2](../modules/finans-v2.md) | [EV-31](../prompts/31-masraflar-tam-modul.md) + [EV-39](../prompts/39-finans-v2.md) | V1 kabulü korunur; V2 otomatik testli, yeni kullanıcı kabulü bekler | [Gerçek kanıt](../dogrulama/DEV-041.md), [tek manuel paket](../dogrulama/FINANS-V2-MANUEL-TESTLER.md) |
| K-08-02 | [Finans V2](../modules/finans-v2.md) | [EV-31](../prompts/31-masraflar-tam-modul.md) + [EV-39](../prompts/39-finans-v2.md) | V1 kabulü korunur; V2 otomatik testli, yeni kullanıcı kabulü bekler | [Gerçek kanıt](../dogrulama/DEV-041.md), [tek manuel paket](../dogrulama/FINANS-V2-MANUEL-TESTLER.md) |
| K-08-03 | [Finans V2](../modules/finans-v2.md) | [EV-31](../prompts/31-masraflar-tam-modul.md) + [EV-39](../prompts/39-finans-v2.md) | V1 kabulü korunur; V2 otomatik testli, yeni kullanıcı kabulü bekler | [Gerçek kanıt](../dogrulama/DEV-041.md), [tek manuel paket](../dogrulama/FINANS-V2-MANUEL-TESTLER.md) |
| K-08-04 | [Finans V2](../modules/finans-v2.md) | [EV-31](../prompts/31-masraflar-tam-modul.md) + [EV-39](../prompts/39-finans-v2.md) | V1 kabulü korunur; V2 otomatik testli, yeni kullanıcı kabulü bekler | [Gerçek kanıt](../dogrulama/DEV-041.md), [tek manuel paket](../dogrulama/FINANS-V2-MANUEL-TESTLER.md) |
| K-08-05 | [Finans V2](../modules/finans-v2.md) | [EV-31](../prompts/31-masraflar-tam-modul.md) + [EV-39](../prompts/39-finans-v2.md) | V1 kabulü korunur; V2 otomatik testli, yeni kullanıcı kabulü bekler | [Gerçek kanıt](../dogrulama/DEV-041.md), [tek manuel paket](../dogrulama/FINANS-V2-MANUEL-TESTLER.md) |
| K-08-06 | [Finans V2](../modules/finans-v2.md) | [EV-31](../prompts/31-masraflar-tam-modul.md) + [EV-39](../prompts/39-finans-v2.md) | V1 kabulü korunur; V2 otomatik testli, yeni kullanıcı kabulü bekler | [Gerçek kanıt](../dogrulama/DEV-041.md), [tek manuel paket](../dogrulama/FINANS-V2-MANUEL-TESTLER.md) |
| K-09-01 | [Gereksinimler](02-gereksinimler.md), [veri adayları](04-veri-modeli.md), [yetki sınırı](06-yetkilendirme.md) | Yeni modül koddan önce hazırlanacak | Sonraki ürün kapsamı; eski uygulamada yapılmış varsayılmaz | Kabul koşulu yazılı; uygulama/test kanıtı yok |
| K-09-02 | [Gereksinimler](02-gereksinimler.md), [veri adayları](04-veri-modeli.md), [yetki sınırı](06-yetkilendirme.md) | Yeni modül koddan önce hazırlanacak | Sonraki ürün kapsamı; eski uygulamada yapılmış varsayılmaz | Kabul koşulu yazılı; uygulama/test kanıtı yok |
| K-09-03 | [Gereksinimler](02-gereksinimler.md), [veri adayları](04-veri-modeli.md), [yetki sınırı](06-yetkilendirme.md) | Yeni modül koddan önce hazırlanacak | Sonraki ürün kapsamı; eski uygulamada yapılmış varsayılmaz | Kabul koşulu yazılı; uygulama/test kanıtı yok |
| K-09-04 | [Gereksinimler](02-gereksinimler.md), [veri adayları](04-veri-modeli.md), [yetki sınırı](06-yetkilendirme.md) | Yeni modül koddan önce hazırlanacak | Sonraki ürün kapsamı; eski uygulamada yapılmış varsayılmaz | Kabul koşulu yazılı; uygulama/test kanıtı yok |
| K-10-01 | [Bildirim merkezi](../modules/bildirim-merkezi.md) | EV-36 / AC-36.1/6/10 | UID kalıcı hesap tercihleri; cihaz alarmı ayrı | [DEV-038](../dogrulama/DEV-038.md), manuel bekler |
| K-10-02 | [Bildirim merkezi](../modules/bildirim-merkezi.md) | EV-36 / AC-36.2/3/4 | Üstlenme önceki sorumluya; gerçek kaynak/tekil/alıcı yetkisi | [DEV-038](../dogrulama/DEV-038.md), manuel bekler |
| K-10-03 | [Fatura/yerel alarm](../modules/masraflar.md) | EV-28/31; EV-36 / AC-36.10 | Yerel plan/ödeyen/ödendi iptali korundu; push değildir | DEV-033 önceki ve [DEV-038 hedefli regresyon](../dogrulama/DEV-038.md); gerçek OS kabulü ayrı |
| K-10-04 | [Bildirim merkezi](../modules/bildirim-merkezi.md) | EV-36 / AC-36.6/7/8 | Okundu/gizle/restore/guard/link | [DEV-038](../dogrulama/DEV-038.md), manuel bekler |
| K-10-05 | [Bildirim merkezi](../modules/bildirim-merkezi.md) | EV-36 / AC-36.3/4/5 | Kaynak/revision/actor/alıcı; idempotency ve kötü istemci ret | [DEV-038](../dogrulama/DEV-038.md) |
| K-11-01 | [Gereksinimler](02-gereksinimler.md), [veri adayları](04-veri-modeli.md), [yetki sınırı](06-yetkilendirme.md) | Yeni modül koddan önce hazırlanacak | Sonraki ürün kapsamı; eski uygulamada yapılmış varsayılmaz | Kabul koşulu yazılı; uygulama/test kanıtı yok |
| K-11-02 | [Devir sözleşmesi](../modules/yonetici-devri.md), [EV-38 v1.1](../prompts/38-karsilikli-yonetici-devri.md) | Domain/VM/repository/E14/rules | [Gerçek test/yayın/sürüm](../dogrulama/DEV-040.md) | Otomatik kontrol geçti; [kullanıcı kabulü bekliyor](../dogrulama/YONETICI-DEVRI-MANUEL-TESTLER.md) |
| K-11-03 | [Ev/davet](../modules/ev-davet.md), [yetki](06-yetkilendirme.md) | EV-16 P-16.6…9; gerçek DEV-017 v1.1 | Sıradan üye ayrılması ve owner çıkarma uygulandı; kişisel kayıt korunur | VM/widget/114 demo alt kapsamı; borç kapısı ve yeni canlı tekrar kabulü değil |
| K-11-04 | [Ev arşivi](../modules/ev-arsivi.md) | [EV-41](../prompts/41-ev-arsivi.md) | Kod/test/yayın tamam; sade dokuz adımlı manuel paket kullanıcı bildirimiyle geçti, iki cihaz ayrı bekler | [Gerçek sonuç](../dogrulama/DEV-043.md), [güvenli manuel](../dogrulama/EV-ARSIVI-MANUEL-TESTLER.md) |
| K-12-01 | [Gereksinimler](02-gereksinimler.md), [veri adayları](04-veri-modeli.md), [yetki sınırı](06-yetkilendirme.md) | Yeni modül koddan önce hazırlanacak | Sonraki ürün kapsamı; eski uygulamada yapılmış varsayılmaz | Kabul koşulu yazılı; uygulama/test kanıtı yok |
| K-12-02 | [Gereksinimler](02-gereksinimler.md), [veri adayları](04-veri-modeli.md), [yetki sınırı](06-yetkilendirme.md) | Yeni modül koddan önce hazırlanacak | Sonraki ürün kapsamı; eski uygulamada yapılmış varsayılmaz | Kabul koşulu yazılı; uygulama/test kanıtı yok |
| K-12-03 | [Gereksinimler](02-gereksinimler.md), [veri adayları](04-veri-modeli.md), [yetki sınırı](06-yetkilendirme.md) | Yeni modül koddan önce hazırlanacak | Sonraki ürün kapsamı; eski uygulamada yapılmış varsayılmaz | Kabul koşulu yazılı; uygulama/test kanıtı yok |
| K-12-04 | [Ev/davet](../modules/ev-davet.md), [offline gereksinimi](02-gereksinimler.md) | EV-15/16.1 | Davet kabulü online transaction; ödeme henüz yok | Kaynak/deadline testleri; gerçek offline→online tekrar bekliyor; ödeme kabulü sayılmaz |

## Kanıt okuma kuralı

DEV-001…009 tarihli gerçek sonuçlar korunur. 52 son önceki test sonucu, bütün 51 K'nin geçtiğini göstermez. Özellikle K-06-04 backend kalıcılığı ister; yerel dosya testi yalnız yerel alt kapsamı kanıtlar. K-01-01/02 ev kapısını da içerir; Auth kaydı tek başına tam K kabulü değildir. Swift tarihsel demo/kullanıcı sonuçları Flutter testine çevrilmez.

## Ders ölçütleri

| Ölçüt | Belge karşılığı | Gerçek durum |
|---|---|---|
| DR-01 platform | Çalıştırma/DEV-017/018 | iOS normal build/update/Keychain ve simülatör kanıtı; Android zorunlu değil, test edilmedi |
| DR-02 veri | 04, aday ilişkileri, gerçek Swift şeması | Flutter 15 online yapı henüz yok |
| DR-03 ekran | 05 tam mevcut akış envanteri | 15 farklı çalışan Flutter ekranı henüz yok |
| DR-04 backend CRUD | Mimari/ev-davet/yetki | Auth + ev/üyelik/davet gerçek Firestore; kişisel/ortak görev/ürün merkezi veri henüz yok |
| DR-05 rol/oturum | Hesap/ev/yetki | İki ev rolü ve 114 demo kontrolü var; hesap 9 adım kullanıcı kabulü geçti, yeni ev canlı tekrarı bekliyor |
| DR-06 durum/responsive | 05/modüller ve testler | 320 genişlik/klavye/2x/uzun ad alt kapsamı testli; gerçek offline toparlanma ve gelecek ekranlar bekliyor |
| DR-07 PDD | Mevcut kapsam için geriye dönük ayrıntılı belgeler ve küçük promptlar tamam | Kullanıcının aktardığı öğretmen izniyle; yeni kapsam koddan önce |
| DR-08 izlenebilirlik | Matris/PDD eşleştirme/gerçek DEV | 39 lib/84 test/93 AC ve görev izi tam; Git indeksinde uygulama henüz yok, commit/push/uzak teslim bağı açık |

## DEV-013 ayrıntı bağlantısı

Ürün K kimlikleri korunur. Güncel 17 küme/58 prompt/93 AC, K sayısından bağımsız özellik ölçütleridir. Her AC tek tek [gerçek test, kod ve kontrol türüne](PDD-ESLESTIRME.md) bağlıdır. Flutter başlangıç sırası [geliştirme rehberinde](GERIYE-DONUK-TAMAMLAMA.md); ilk ders şartlarının denetimi [uygunluk incelemesinde](SARTLARA-UYGUNLUK.md). Bu matrisin tam olması tüm ürün K senaryolarının geçtiği anlamına gelmez.

EV-16 / DEV-016: UR-02/03 ev yaşam döngüsü alt kapsamına owner kapatma/üye çıkarma/pasif davet geçmişi eklendi; 80 Flutter / 89 demo kontrolü. UR-11 ayrılma/devir/arşiv ürün kapsamının tamamı sayılmaz. Gerçek kullanıcı evinde silme/çıkarma koşulmadı; yeni manuel kabul bekliyor.

DEV-017 / EV-16 v1.1: UR-02/03 üyelik alt diliminde sıradan üye gönüllü ayrılması, kişi yanında eylem, owner sahipsiz kalma engeli ve atomiklik eklendi. 84 Flutter / 114 demo rules kontrolü geçti; gerçek ayrılma manuel kabulü bekliyor. UR-11 ayrılma/devir/arşiv kapsamının tamamı değildir.

DEV-018 düzeltmesi: önceki son notlardaki UR-12 finans/arşiv atfı numara hatasıydı; doğrusu UR-11. K-11-03 artık gerçek üye ayrılma koduna bağlandı. K-11-01 borç engeli, K-11-02 devir ve K-11-04 salt-okunur arşiv hâlâ uygulanmadı. Genel 51 K satırının bulunması hepsinin geçtiği anlamına gelmez.

## DEV-019 kabul sınırı

AC-EV-17.1…6: saf paket, canlı VM cache/pending/ack/ret, guest gate/ortak ekleme/alındı/widget erişim kaybı ve demo yetki/revision/yarım paket/yarış otomatik kontrol edildi. [Manuel ortak alışveriş](../dogrulama/ORTAK-ALISVERIS-MANUEL-TESTLER.md): 21 Aralık kullanıcı bildirimiyle 1–7 ve 9 geçti, gerçek iki cihazlı 8 bekliyor. Son beş ev testi kullanıcı tarafından geçti; önceki 49 adım topluca passed değildir. 15 yapı/15 ekran/ortak görev/finans/alışveriş üstlenen kişi sınırları açık kalır.


## DEV-020 kabul sınırı

EV-18 temel ortak görev CRUD/actor/undo ve shared offline metadata uygulandı; otomatik kontrol ve native kanıt [DEV-020](../dogrulama/DEV-020.md) içindedir. [Manuel kabulde](../dogrulama/ORTAK-GOREV-MANUEL-TESTLER.md) kullanıcı 1–8 geçti bildirdi; 9 gerçek iki cihaz yarışı bekliyor. Ortak atama/üstlenme/tekrar/dönüşüm, finans ve 15+15 açık kalır. Alışveriş 1–7/9 geçti, gerçek yarış 8 bekliyor durumu korunur.


## DEV-021 kabul sınırı

Görevde planlanan sorumlu/geçici üstlenen/gerçek yapan ayrımı uygulandı. 112 Flutter/228 demo ve native/koruma kanıtı [DEV-021](../dogrulama/DEV-021.md) içinde; [yeni manuel test](../dogrulama/GOREV-ATAMA-MANUEL-TESTLER.md) henüz geçti değildir. Önceki temel görev 1–8 geçti/9 bekliyor ve alışveriş 1–7/9 geçti/8 bekliyor kayıtları korunur. Ortak tekrar/dönüşüm, bildirim/finans ve 15+15 açık kalır.

## DEV-022 kabul sınırı
UR-12/K-12-01/02 offline onay/yenileme düzeltmesi uygulandı; [kanıt](../dogrulama/DEV-022.md). Atama 9 kullanıcı hatası kayıtlı; düzeltmeden sonra gerçek internet kapat/aç tekrar kabulü bekliyor. Fake/native demo bu kabulün yerine geçmez. Atama 1–8/10–11 sonucu ayrıca bildirilmemiştir; önceki temel görev/alışveriş kabulü ayrı korunur.


22 Aralık 2026 — Kullanıcı DEV-022 sonrası “oldu, devam edelim” bildirdi: atama **9 tekrar kabulü geçti**. Bu bildirim diğer bildirilmemiş/iki cihaz koşullu testleri kapatmaz. Sonraki dilim ortak günlük/haftalık tekrar, ardından dönüşümlü sıradır.

## DEV-023 — ortak tekrar güncellemesi
Atama 9 düzeltme kabulü kullanıcı bildirimiyle geçti. EV-21 ortak günlük/haftalık için yerel 130 Flutter/259 demo ve native build hazır; açık onayla canlı yayın/kurulum tamam, yeni manuel kabul bekliyor. Dönüşümlü kişi sırası, eski gerçek iki cihaz yarışları, finans ve 15+15 tamamlandı sayılmaz. [Gerçek durum](../dogrulama/DEV-023.md).

## DEV-024 — otomatik bağlantı
Ortak tekrar 1–7 kullanıcı kabulü geçti, 8 gerçek iki cihaz yarışı bekliyor. Otomatik retry iyileştirmesinin düğmesiz internet kapat/aç kabulü ayrıca bekliyor; eski sonuçlar yeni akışın geçtiği sayılmaz. [Gerçek sonuç](../dogrulama/DEV-024.md).

## DEV-025 — dönüşümlü görev
Düğmesiz otomatik ağ kabulü kullanıcı geçti bildirdi. Dönüşümlü görevde order/index/assignee, farklı actual actor, claim/erteleme/undo ve backend atomikliği yerelde doğrulanır; canlı yayın/kurulum açık onayla tamam, yeni manuel 1–8 bekler. Önceki ortak tekrar 1–7 geçti/8 bekliyor korunur. [Gerçek sonuç](../dogrulama/DEV-025.md).

## DEV-026 — ayrılan üye uyarısı
Ayrılmış üye uyarısı ve doğrudan düzeltme uygulandı; yeni manuel kabul ayrı bekliyor. Mevcut atama/sıra kuralları ve önceki gerçek yarış bekleyenleri korunur. [Gerçek sonuç](../dogrulama/DEV-026.md).

## DEV-027 — hesap ad soyad
Yeni kullanıcı K-01-05 hesabın ad-soyadını kalıcı düzenleme/doğru UID gösterimini kapsar. Hedefli domain/VM/widget ve native kanıt var; gerçek Auth save/reopen ve Ali/Saner/Mert ayrılığı manuel bekler. Güncel K toplamı 52, özgün öğretmen 51 koşul korunur. [Gerçek sonuç](../dogrulama/DEV-027.md).


| Yeni kullanıcı koşulu | Gerçek kanıt | Canlı kabul |
|---|---|---|
| K-01-05 — hesabın ad-soyadı | EV-25, 30 hedefli hesap/workspace testi, normal iOS güncellemesi ve 7 kişisel dosya korunumu | Ali/Saner/Mert gerçek profil kaydetme-kapat/aç ve hesap ayrılığı bekliyor; [DEV-027](../dogrulama/DEV-027.md) |

## DEV-028 — alışveriş üstlenme
UR-06/K-06-03 için 30 hedefli Flutter/34 shopping-only demo kanıtı var; yeni altı manuel adım ayrı bekler. Eski manuel sonuçlar bu özellik için geçerli sayılmaz. [Gerçek sonuç](../dogrulama/DEV-028.md).

## DEV-029 — K-05-05 toplu görev düzeltme
Yeni kullanıcı koşulu için domain planı→VM scope/üyelik/stale kontrolü→mevcut revision/batch ile tek save uygulanır. Önizleme/Uygula açıktır; geçmiş/kişisel/sağlam görevler silinmez/değişmez. Sıra filtrelenir, yetersiz sıra kapanır ve ayrılan sorumlu güncel kişiye atanır. Hedefli kanıt ve yeni manuel kabul ayrıdır; rules/şema/rol ve altı online yol aynı, 15+15/final açık. [Güncel sözleşme ve sonuç](../dogrulama/DEV-029.md).

DEV-033: UR-09/K-09 fiş kullanıcı ertelemesiyle açık; K-10 fatura yerel alarmı kod/testli, OS kabulü bekler; K-11-03 finans kapısı backend testli, ayrılan kişinin arşivi/devir ayrıca açık. Eski tarihli diğer satırlar kendi aşama kanıtıdır; yeni manuel sonuç yerine geçmez.

## DEV-034 — Kalan kabul kapıları
[KALAN-PLAN](KALAN-PLAN.md) mevcut K koşullarını değiştirmeden görev geçmişi, UR-10 bildirim/tercih, UR-11 devir/arşiv ve UR-07/08 bağımsız finans kayıtlarının uygulama/kabul sırasını tarif eder. İlgili satırlar yeni özellik tamamlandı diye işaretlenmez. DR-02/03 için mevcut 7/11 ve hedef 15/15 ayrıdır. Yeni sonuç [DEV-034](../dogrulama/DEV-034.md) yalnız belge kanıtıdır; mevcut finans manuel kabulü ve eski koşullu iki cihaz/OS bekleyenleri kapanmaz.

DEV-036: güncel gereksinim belgesinde 54 tekil K kimliği vardır; ilk tablonun tarihsel 51 koşuluna sonraki kullanıcı kapsamları eklenmiştir. K-05-06 gerçek detay/history alt kapsamı yeni kanıtla bağlıdır; bütün tablonun kullanıcı kabulü geçti sayılmaz.

**DEV-040 manuel sonuç güncellemesi:** Kullanıcı bildirimi: manuel paketin 1–8 adımları geçti; iki cihazda eşzamanlı kabul/iptal testi bekliyor. Bu bildirim asistanın yeni cihaz testi değildir. Otomatik yarış testlerinin sonucu değişmedi. Sonraki modül başlatılmadı.

DEV-044 güncel UI kanıtı: mevcut UR/K iş koşulları aynı, DR-06 responsive/erişim ve DR-07/08 PDD/iz [EV-42 → kaynak/test/native](../dogrulama/DEV-044.md). Yeni görsel kabul [kısa pakette](../dogrulama/GENEL-UI-MANUEL-TESTLER.md) bekler; eski bütün manuel şartlar yeniden geçti sayılmaz.


## DEV-047 — Gider fişi
UR-09 K09-01…04 → EV-45 AC45.1…10 → [80 demo backend,49 farklı hedefli Flutter ve327 etkilenen backend kanıtı](../dogrulama/DEV-047.md). Sıfır ücret garanti edilmez; canlı kurulum tamamlandı; [manuel kabul](../dogrulama/FIS-MANUEL-TESTLER.md) **bekliyor**. Bu sonuç bütün uygulamanın final kabulü değildir.


## DEV-048 — Fiş görünürlüğü
DEV-047 fiş işlevleri kullanıcı bildirimiyle geçti. Yeni UI akışı UR-07/09 ve DR-05…08 → EV-46 AC1–8 → [38 hedefli Flutter/108 backend/analiz/native/canlı sonuç](../dogrulama/DEV-048.md). Yeni [4 görsel/akış kontrolü](../dogrulama/FIS-UI-MANUEL-TESTLER.md) kullanıcı sonucunu bekler; eski koşullu kabuller kapanmadı.


## DEV-049 — Masraf belgesi ve inceleme
UR-09/DR-05…08 → EV-47 AC1–10 → [49 Flutter/120 backend/8 gerçek PDFKit parser/analiz/native/canlı](../dogrulama/DEV-049.md). Yeni PDF/gerçek Dosyalar/telefonda pinch manuel kabulü [tek pakette](../dogrulama/BELGE-MANUEL-TESTLER.md) bekler. Önceki iki cihaz/OS/DEV-037 sebebi bu tur kapanmadı.
