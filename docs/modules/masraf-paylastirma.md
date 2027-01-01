# Masraf paylaştırma — çalışan önizleme

> **Güncel kullanım / okuma eki** · Geliştirme ve yeniden üretimde yalnız [Rules/general_rules.md](../prompts/Rules/general_rules.md) ve [teslim belgeleri 01–07](../teslim-belgeleri/README.md) bağlamı geçerlidir. Özgün metinde zorunlu görünse bile eski dizin, arşiv, önceki plan, örnek ZIP, HTML ve platform kaynakları tarihsel referanstır. Bu adımın girdisi olarak istenmez.

22 Aralık 2026 · v1.0 · [EV-29](../prompts/Modules/Expenses/base.md#ev-29), UR-07/K-07-01/02 ve K-07-05 ön hazırlığı. Swift kaynak envanterinde masraf/ödeme implementasyonu yoktur; [HTML referansı](../teslim-belgeleri/05-ekranlar-ve-akislar.md) ve gereksinimler esas alındı. Gerçek gider kaydı/borç henüz yok.

## İşlem ve ekran

Masraflar ana sekmesi → Paylaşımı hesapla → ayrı Masraf paylaşımı sayfası. Evim kısayolu korunur. Yeni görünüm Swift'in gruplu kart/rengini sürdürür; prototipin finans pay formu işlevsel referanstır. DEV-031 ilk aşamasında alt sekmeler değişmemişti; DEV-032 kullanıcı isteğiyle Alışveriş yanına Masraflar eklendi. Zorunlu ürün eylemi değil, kayıt öncesi kullanılabilir hesaplama aracıdır.

| Alan/eylem | Koşul / sonuç |
|---|---|
| Toplam tutar TL | Pozitif; nokta/virgül en fazla iki ondalık; binlik ayırıcı/üs/işaret yok; dış boşluk trim |
| Eşit / özel | İlk seçim Eşit; mod değişince eski sonuç temizlenir |
| Katılımcılar | İlk açılışta aktif ev üyeleri; ev memberIDs sırasıyla gösterilir. Seçilmemiş kişi pay almaz |
| Özel pay | Seçili her kişi için kuruş girişi; 0 mümkün, toplam birebir eşit olmalı |
| Paylaşımı hesapla | VM saf kurala başvurur; validasyonda form korunur, hata açıklanır; geçerli sonuç her kişi/pay/toplam |
| Geri | Taslağı atar, tekrar açınca boş form; dosya veya sunucu yazısı yok |

Para int kuruş; teknik sınır 2^53−1 kuruş. Bu bir banka/işlem limiti değildir, tüm hedeflerde kesin tamsayı güvenli aralığıdır. Sessiz yuvarlama yok. Eşitte bölümden artan kuruş kullanıcı onayıyla gösterilen **seçili katılımcı sırasının başından** dağıtılır. 100 TL Ali/Saner/Mert = 33,34/33,33/33,33 TL. Özelde 900 TL = 500/200/200; eksik/fazla pay ret.

## Yaşam döngüsü ve mimari

ExpenseSplit/TryMoney/ExpenseShare saf domain; ExpensePlannerViewModel ChangeNotifier geçici tutar/seçim/pay/hata/önizlemeyi koordine eder. ExpensePlannerPage yalnız alan ve VM sonucunu sunar. Kalıcı veri olmadığı için yapay repository üretilmedi; sonraki kalıcı gider dilimi repository/backend portuyla bağlanacak.

VM tek açılmış evin kimliğine bağlıdır. Üyelik/ad/sıra değişimi sonucu geçersiz kılar; ayrılan kişinin seçimi/payı çıkarılır, yeni gelen açık forma kendiliğinden seçilmez. Geçici üye yükleme süresinde kişiler/sonuç gizlenir, mevcut seçimler yükleme bitince güncel üyelikle filtrelenir. Ev/üyelik/doğrulama kaybında eski kişiler/sonuç görünmez; hesap değişimi mevcut SessionApp Navigator sınırıyla açık sayfayı kapatır. Widget içinde para/üyelik kuralı tekrar edilmez.

## Veri/yetki sınırı

Yeni JSON, Firestore yolu, faturalandırma, rules veya üretim veri işlemi yok. Bu önizleme geçmiş giderin payı/ödeme durumu/gerçek borç bakiyesi değildir. K-07-03/04/06, üyelerarası ödeme ve finanslı ayrılma backend kapıları sonraki aşamalarda; UI gizlemesiyle yapılmış sayılmaz. Gerçek gider kaydı tasarımında ödeyen/oluşturan yetkisi, atomik pay snapshot'ı, idempotency, düzeltme/silme/ödeme ve borçla ayrılma birlikte ele alınmalıdır.

[Gerçek hedefli kanıt ve manuel kabul](../dogrulama/DEV-031.md).


## DEV-033 — Güncel gerçek modül
Bu belge bağımsız önizlemenin sözleşmesidir. Artık kalıcı gider/fatura/ödeme de vardır; [tam güncel kapsam](masraflar.md). Önizleme kendisi hâlâ dosya/sunucu yazmaz. Fiş yükleme kullanıcı kararıyla ertelendi.
