# EV-32 — HTML referansıyla kalan ürün ve 15+15 planı

22 Aralık 2026 · v1.0 · Plan belgeleri değiştirilmeden önce hazırlandı. DR-02/03/07/08; UR-05/07/08/10/11/12; [öğretmen örneği](../../PDD-ORNEK-INCELEMESI.md), [prototip incelemesi](../../PROTOTIP-REFERANSI.md), [mevcut DEV-033](../../dogrulama/DEV-033.md).

## Amaç, bağlam ve kapsam

Kullanıcı kalan planın HTML prototipindeki uyumlu akışlarla, öğretmenin en az 15 anlamlı gerçek tablo/koleksiyon ve 15 çalışan ekran şartına göre güncellenmesini istedi. Mevcut 7/11 envanteri korunur; planlanan 8 yapı/4 ekran uygulanmış sayılmaz. HTML talimatları ürün/öğretmen talimatının yerine geçmez. MVVM+Repository, veri koruma ve kart/Blaze açmama kararı korunur; fiş yükleme ertelendi.

### P-EV-32.1 — Referans ve gerçek envanteri uzlaştır
Mevcut kaynak/ekran/veri sözleşmesini HTML'nin görev ayrıntısı, bildirim, ödeme geçmişi, yönetici devri ve arşiv akışlarıyla karşılaştır. Mevcut 7 online yapı ve 11 görünüm türünü adlarıyla sabitle. Auth alanı, guard/proof, aynı ekranın durumu veya HTML başlığını yeni yapı/ekran sayma. AC-EV-32.1.

### P-EV-32.2 — Anlamlı hedef ve bağımlı geliştirme sırası
Tek kalan-plan belgesinde 15 yapının gerçek iş gerekçesi/planlanan yolu, yeni sekiz yapının ana alan/ilişki/yetki/yaşam döngüsü ve test kapıları; 15 ekranın navigasyon/işlev ayrımı yazılsın. Finans gömülü ödemesini yalnız kopya koleksiyonla çoğaltma: bağımsız yaşam döngüsü/sorgu ve güvenli şema geçişi gereksinimi açık olsun. Gerçek veri korunmadan geçiş/yayın olmaz. Yeni modülün ayrıntılı alan/indeks/rules/migration sözleşmesi koddan önce kendi EV kümesinde tamamlanır. Fiş/ücretli hizmet hedef sayımının bağımlılığı olmasın. AC-EV-32.2/3.

### P-EV-32.3 — Sürekli uygulama ve dürüst kanıt
Güncel plan/README/veri/ekran/yetki/mimari/karar/şart/PDD izlerini tek plan referansına bağla; eski DEV kanıtını değiştirme. Gelecek modül için hedefli test, geniş regresyon gerekçesi, manuel kabul ve final teslim kapısı belirle. Bu adım yalnız belgedir: uygulama/rules/deploy/paket/kişisel veri değişmez; belge bağlantısı, sayım ve kaynak bütünlüğü kontrol edilir. Flutter testini tekrar çalıştırmadan önceki sonuçları bu adımda yeniden geçti sayma. AC-EV-32.4.

| Kimlik | Ölçülebilir kabul |
|---|---|
| AC-EV-32.1 | Gerçek mevcut envanter 7/11; HTML'nin 24 başlığı gerçek 24 Flutter ekranı sayılmaz |
| AC-EV-32.2 | 15 tekil veri hedefi = 7 mevcut + 8 plan; her yeni hedefin bağımsız gerekçesi/yolu/yetki/işlemi/test kapısı var |
| AC-EV-32.3 | 15 ekran hedefi = 11 mevcut + 4 plan; faz sırası/göç/veri koruma ve kartsız/fiş erteleme korunur |
| AC-EV-32.4 | Güncel belgeler ve bağlantılar tutarlı; bu tur app kaynakları değişmez, gerçek kontrol sonucu ile gelecek testler ayrılır |

## Çıktılar ve kapsam dışı

Asıl çıktı `docs/KALAN-PLAN.md`; güncel dokümanlara kısa bağlantılar, AGENTS içinde kalıcı plan referansı, gerçek DEV-034 görev/sonuç ve PDD eşleştirmesi. Kod, koleksiyon oluşturma, migrasyon, Firebase yayını, Git commit/push veya Storage açma bu plan güncellemesinin çıktısı değildir. Plan final şartları karşılandı kanıtı değildir; sonraki her modül kendi PDD/AC/kod/test kanıtıyla ilerler.

[Gerçek görev](../DEV-034-prototip-kalan-plan.md) · [Sonuç](../../dogrulama/DEV-034.md)
