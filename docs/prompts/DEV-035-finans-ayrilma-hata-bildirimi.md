# DEV-035 — Masraf manuel bulgusu: ayrılma/çıkarma hata görünürlüğü

22 Aralık 2026 · [EV-33 v1.0](kumeler/33-finans-ayrilma-hata-bildirimi.md), P-EV-33.1…3 koddan önce.

Gerçek kullanıcı bildirimi: “masraflar testini yaptim eksik gordugum yer borrc varken evden atma da evden cikma da calismiyor ancak bu islemler yapilirken hata vermiyor hata mesaji versin ayrica 12 yerel fatura alarmini anlamadim 13 te bekliyor”.

Teknik görev: çalışan borç engelini değiştirmeden, Repository'nin gerçek hata sonucunu UI'da hemen kapatılabilir uyarıyla sun. Hata satırı mevcut sayfanın altında kalıyor; canlı okuma error'ı temizleyebildiğinden işlem sonucu ayrı korunmalı. Evi kapatma da aynı sunum yolunu kullansın. Scope/iptal/başarı ve mevcut ev yönetimini hedefli doğrula; büyük tüm uygulama/rules testini gereksiz tekrarlama. Sonunda yalnız hata uyarısının küçük tekrarını ve anlaşılır 12. testi ver, 13 bekliyor kalsın. [Gerçek sonuç](../dogrulama/DEV-035.md).
