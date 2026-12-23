# EV-35 — Görev tamamlama gerçek istek düzeltmesi

23 Aralık 2026 · v1.0 · DEV-037; düzeltme kodundan önce. EV-34, UR-05, DR-03/04/07/08, AGENTS ve öğretmen PDD sözleşmesi geçerli. Yeni modül/ekran/yapı yok; gerçek veri silinmez.

### P-EV-35.1 — Birleşik istek ve neden
Mert'in Ali sorumlu dönüşümlü görevi tamamlamasını gerçek TaskRules → FirestoreTaskRepository.save → batch çıktısı ile demo backend üzerinde üret. Fixture helper isteğe pointer/history eklemesin. Eski tamamlanmış kayıtların bulunduğu listeyi ve profil adını dahil et. Geçmiş görünmesi aktif görevin varlığını kanıtlamaz; canlı kayıt okunamazsa belirsizliği açık bırak. AC-EV-35.1.

### P-EV-35.2 — Dar düzeltme ve koruma
Yalnız yeniden üretilebilen nedeni düzelt. Sorumlu/üstlenen/gerçek yapan ayrımı, atomik history, tekrar/sıra, legacy ve yetki korunsun. Geri alma ve yeniden tamamlama aynı birleşik yoldan doğrulansın. Reddedilen işlem veri kaybı veya başarı gibi sunulmasın. AC-EV-35.2/3.

### P-EV-35.3 — Kanıt ve teslim
Etkilenen hedefli Flutter/backend testleri ve analiz; rules değişirse ilgili görev/yetki regresyonu, yayın ve normal imzalı veri koruyan iOS güncellemesi. Gerçek sonuç tek DEV kaydında; kullanıcıya küçük tekrar paketi, sonraki modül yok. AC-EV-35.4.

| Kabul | Ölçülebilir koşul |
|---|---|
| AC-EV-35.1 | Gerçek adaptörün tam batch'i helper ile değiştirilmeden demo backend'de denenir; önceki boşluk açık |
| AC-EV-35.2 | Mert Ali'nin sıralı görevini tamamlar; sonraki sıra ve gerçek yapan/history doğru; undo/recomplete atomik |
| AC-EV-35.3 | Legacy/ilgisiz kayıt ve yetki korunur; sahte/eksik history ve stale ret sürer |
| AC-EV-35.4 | Gerçek test/analiz/native/yayın durumu, veri koruma ve belirsiz aktif görev durumu dürüst kaydedilir |
