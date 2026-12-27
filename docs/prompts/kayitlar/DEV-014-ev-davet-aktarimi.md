# DEV-014 — Hesap kabulünden sonra Flutter ev/davet aktarımı

20 Aralık 2026 · Asistan · Kodlama/entegrasyon/test · Durum: yerel implementasyon/doğrulama tamam, canlı kurulum/yayın/kabul bekliyor. Kullanıcı dokuz hesap testini sorunsuz denediğini bildirdi ve devam edilmesini istedi.

## Gerçek teknik görev

Hesap manuel testlerini kullanıcı bildirimiyle kabul kaydına işle. Mevcut Swift ev/üyelik/davet davranışını salt okunur incele; ayrı Flutter ortamında MVVM+Repository ile ev oluşturma, üye adı, owner daveti, preview ve atomik kabulü taşı. PDD modül ve EV-15 v1.0 sözleşmesini koddan önce yaz. Tek aktif ev/doğrulanmış hesap/owner/7 gün/tek kullanım ve kaynak izolasyonunu istemci ve backend kurallarında sağla. Flutter link scheme'i ayrı olsun, tokenlar kalıcı/log alanına girmesin. Kişisel JSON/Swift canlı kaynak ve eski gerçek DEV sonuçlarını koru. Demo emulator ile izin/ret/yarış ve Flutter VM/widget/regresyon testleri yap; normal imzalı iOS build ve native sonuçları kaydet. Üretim Firestore oluşturma/rules deploy adımını somut çıktı hazırlandıktan sonra ayrı yürüt; yapılmamış canlı kabulü geçmiş gösterme.

Kullanılan alt görevler: P-EV-15.1…6, modül ev-davet v1.0; UR-02/03, KD-03/04/06. Ekran/API kararları modül sözleşmesindedir. Kaynaklar Firebase resmi transaction/rules belgeleri ve mevcut Swift dosyalarıdır; kaynak değişmedi.

## Sonuç

Ev/davet Flutter implementasyonu ve PDD bağlantıları tamamlandı. 71 Flutter testi, 52 demo Firestore kontrolü, analiz ve normal iOS build/update geçti. Mevcut dört kişisel kayıt dosyası hash ile korundu. Bölge onayı ve canlı kurulum/yayın/kabul bekliyor; gerçek sınırlar [doğrulama](../../dogrulama/DEV-014.md) kaydındadır.
