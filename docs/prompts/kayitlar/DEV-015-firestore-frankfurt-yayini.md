# DEV-015 — Flutter Firestore Frankfurt yayını

20 Aralık 2026 · Kullanıcı Frankfurt ve ücretsiz kurulum için açık onay verdi. EV-15 v1.1 / P-EV-15.6 / AC-EV-15.10 operasyonel devamı; UI/model kodu değişmez.

## Gerçek teknik görev

Yalnız evortak-flutter projesinde billingEnabled=false durumunu kontrol et; ücretli plan veya billing hesabı ekleme. Gerekli Firestore API'yi etkinleştir, (default) STANDARD veritabanını europe-west3 konumunda PITR kapalı oluştur. Daha önce yerelde 52 doğrudan kontrolden geçen firebase/firestore.rules ve mevcut boş index config'ini firebase.rules.json ile yayımla. Bölge/freeTier/billing ve yayımlanan kural kaynak eşitliğini kontrol et; gerçek hesap/ev verisi üretme. Swift projesi/kuralları/verisi değişmesin. Geçmiş DEV sonuçlarını koru, güncel belge durumlarını ve kalan iki hesap manuel kabulünü kaydet.

## Sonuç

Frankfurt default Standard veritabanı oluşturuldu; freeTier=true ve billingEnabled=false doğrulandı. Test edilmiş kurallar yayımlandı; kaynak eşitliği ve canlı kimliksiz 403 reddi geçti. Gerçek iki hesap ev/davet kabulü bekliyor. [Gerçek sonuç](../../dogrulama/DEV-015.md).
