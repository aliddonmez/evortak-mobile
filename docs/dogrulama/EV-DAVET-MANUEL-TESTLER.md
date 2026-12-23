# Ev/davet — Kullanıcı manuel kabul listesi

20 Aralık 2026 · DEV-014 implementasyonu / DEV-015 Frankfurt yayını sonrası. **Aşağıdaki senaryolar henüz kullanıcı tarafından geçti olarak bildirilmedi.** Bu liste uygulama üzerinden kabul içindir; otomatik 71 Flutter testi ve 52 demo rules kontrolü ayrı kanıttır. Sonuçlar daha sonra bu dosyaya işlenir.

A: doğrulanmış yönetici hesabı. B: doğrulanmış, henüz eve katılmamış ikinci hesap. Tek cihazda çıkış/giriş yeterli; eşzamanlı/güncelleme testleri iki açık oturumla daha güçlü doğrulanır. C/D yalnız koşullu ek senaryolarda gerekir. Tek aktif ev vardır; sıradan üyeye DEV-017 ile kendi kendine ayrılma eklendi. DEV-016 ile yönetici ev silme/üye çıkarma ve bitmiş davet geçmişini kaldırma eklendi; aşağıdaki ek testler en son uygulanır. Test evi kalır; mevcut kayıtları veya Firebase belgelerini silme. Zaten evli hesapta ilk oluşturma testi tekrar yapılamıyorsa bunu uygulanamadı olarak bildir, geçti sayma.

Ortak görev/alışveriş henüz bağlanmadı; ev üyeliği kişisel listeleri paylaşmaz. İlk hesap dokuz test kabulü önceden kullanıcı bildirimiyle geçti.

## Hesap kapısı, ev ve ad

1. Misafirken Hesabım'a bak: ev oluşturma/davete katılma kullanılamamalı.
2. Henüz doğrulanmamış test hesabın varsa Evim erişimi dene: doğrulama istenmeli, ev oluşturulamamalı. Böyle hesap yoksa koşullu/bekliyor yaz.
3. Doğrulanmış ve evsiz A → Hesabım → Evim: Yeni ev/Davetle katıl alanı yüklenmeli; yetki veya hizmet hatası olmamalı.
4. Ev adı boş, yalnız boşluk ve tek harf: Ev oluştur kapalı kalmalı. 60 karakter üstü giriş sınırlandırılmalı; taşma olmamalı.
5. `  Deneme Evimiz  ` yaz, Ev oluştur'a art arda bas: tek ev oluşmalı; ad kenar boşluksuz, rol Yönetici, üye sayısı 1 olmalı. İkinci oluşturma alanı kaybolmalı.
6. Geri dön/yeniden aç; sonra uygulamayı tamamen kapat/aç: aynı ev/rol/üye sayısı korunmalı.
7. Görünen ad boş/boşluk: kaydedilememeli. 40 karakter üstü sınırlandırılmalı.
8. A görünen adını kaydet: listede kendi adı ve (Sen) görünmeli; ad alanında e-posta gösterilmemeli.
9. Adını değiştir, geri dön/yenile/kapat-aç: son ad korunmalı; yeni üye oluşmamalı.

## Yönetici davetleri

10. İlk evde henüz davet yok: açık boş durum görünmeli.
11. Yeni davet oluştur: tek kişilik davet ve gelecekte, en fazla yaklaşık 7 günlük bitiş tarihi görünmeli. Bu işlem üye sayısını artırmamalı.
12. Bağlantıyı kopyala → B'nin davet alanına yapıştır: tam bağlantı gelmeli, `evortak://invite/` ile başlamalı. Linki sonuç mesajında paylaşma.
13. Bağlantıyı paylaş → sistem paylaşım penceresini kapat: hata/üyelik/değişiklik olmamalı; teslim edilmeden gönderildi denmemeli.
14. Tekrar paylaş → kendi erişebildiğin hedefe gönder: alıcıda aynı tam bağlantı bulunmalı. Bu adım gerçek sistem paylaşımını kontrol eder.
15. Davetleri yenile ve ekranı kapat/aç: aktif davet korunmalı, yinelenmemeli.

## Evsiz B ile önizleme ve iptal

16. B'de sıradan metin, https bağlantısı, eksik davet, linke eklenen `?x=1` ve `#x`: Daveti görüntüle geçerli ev açmamalı, hata görünmeli.
17. Biçimi doğru fakat var olmayan 64 küçük hex karakterli test bağlantısı: hata olmalı; üyelik oluşmamalı. Gerçek linki bozarken A'nın davetini değiştirme.
18. A'nın geçerli davetini görüntüle: doğru ev adı görünmeli; yalnız önizleme B'yi üye yapmamalı.
19. Bu eve katıl → Vazgeç: B hâlâ evsiz; A'nın üye sayısı 1 ve davet kullanılabilir kalmalı.
20. Önizlemeden sonra link alanını değiştir: eski ev önizlemesi/katıl eylemi temizlenmeli; değiştirilmiş link eski ev için kullanılamamalı.
21. A'da aynı daveti iptal et → Vazgeç: davet aktif kalmalı; B tekrar önizleyebilmeli.
22. B bu daveti önizlesin; A bu kez iptali onaylasın: B eski önizlemedeki katılımı onaylasa bile katılamamalı. Evi yenileyince evsiz kalmalı.
23. İptal edilmiş linki yeniden görüntüle: hata; A'da Davetleri yenile sonrası kullanılabilir eylemleri olmamalı. İptal satırı listeden kalkabilir veya kullanılamaz olarak dönebilir.

## Native bağlantı ve açık kabul — B henüz evsizken

24. A yeni davet oluştursun; B bunu görüntülesin: yeni link çalışmalı, eski iptal linki düzelmemeli.
25. B oturumu açık, uygulama arka plandayken yeni linki Safari adres çubuğundan aç: uygulama/Hesabım ve bekleyen davet erişimi açılmalı. Gerekirse Bekleyen daveti görüntüle seç. Kendiliğinden eve katılmamalı.
26. Uygulamayı tamamen kapat, aynı linki tekrar Safari'den aç: uygulama açılmalı; oturum geri yüklenince davet erişilebilir olmalı; otomatik kabul olmamalı.
27. Bekleyen daveti temizle: bekleyen davet kaybolmalı; link iptal edilmemeli ve üyelik oluşmamalı. Linki tekrar yapıştırıp önizleyebilmelisin.
28. B yeni daveti önizle → Bu eve katıl → onayla: doğru eve Üye rolüyle katılmalı; art arda basmak iki üyelik oluşturmamalı.

## Üyeler, oturum ve veri ayrımı

29. B'de yönetici davet oluştur/liste/iptal alanı olmamalı; ikinci ev oluşturma alanı olmamalı.
30. B görünen adını kaydetsin: A ve B yenileme sonrası iki üyeyi aynı adlarla görmeli; her hesap yalnız kendisinde (Sen) görmeli. B'nin adı değişirse A'da da güncellenmeli; gerekirse Yenile kullan. Diğer üyenin adını düzenleme alanı olmamalı.
31. B uygulamayı tamamen kapat/aç: aynı ev, Üye rolü ve ad korunmalı. A tekrar girişte Yönetici ve üye sayısı 2 olmalı. A davetleri yenileyince kullanılmış davet artık kullanılabilir olmamalı.
32. A → çıkış → misafir → B → A sırayla: herkes kendi kişisel görev/ürünlerini görmeli; önceki hesabın açık Evim ekranı yeni hesaba taşınmamalı. Önceden oluşturulan kişisel kayıtlar korunmalı. Evimiz görev/alışveriş alanında ortak kayıt beklenmez.

## Bağlantı hatası ve görünüm

33. İnterneti gerçekten kapat; Evim aç/Yenile: yükleme/hata gösterilmeli; hata yeni ev yokmuş gibi başarıya dönmemeli. Uzun sürüyorsa bekleme süresini bildir. macOS Wi-Fi kapatmak kablolu ağı kapatmayabilir.
34. İnternet kapalıyken ad kaydet veya yönetici daveti oluştur dene: tamamlanmamış işlem başarılı gösterilmemeli. Ağı geri açınca önce Yenile/Davetleri yenile ile gerçek sonucu kontrol et; tekrar tekrar gönderme.
35. İnterneti açıp yenile: önceki ev/üyeler/davetler yüklenmeli; gereksiz yeni ev/üye oluşmamalı.
36. Klavye açıkken ev/ad/link alanları, kaydırma ve düğmeler; ayrıca açık/koyu tema/dar ekran: taşma, kaybolan metin veya erişilemeyen eylem olmamalı. İptal/geri mevcut kaydı değiştirmemeli.

## Koşullu ileri testler

37. Evsiz C hesabı varsa B'nin kullandığı linki dene: katılamamalı. B zaten evli olduğu için bu testi B üzerinden geçti sayma.
38. Başka eve üye C varsa A'nın yeni linkini native aç: zaten evli açıklaması/temizleme görünmeli; ikinci eve geçiş veya kişisel veri karışması olmamalı.
39. Henüz doğrulanmamış C varsa native link aç → giriş/doğrulama → bekleyen daveti görüntüle: önce doğrulama kapısı; sonra doğru önizleme; otomatik kabul yok.
40. İki evsiz hesap C/D ve iki ayrı açık cihaz varsa aynı yeni daveti aynı anda onayla: yalnız biri katılmalı; kaybeden yenileyince evsiz kalmalı. Tek cihazda sırayla denemek eşzamanlı yarış kabulü değildir.
41. Son geçerliliği gerçekten dolmuş bir link varsa evsiz hesapta dene: katılım reddedilmeli. Cihaz saatini değiştirme/7 gün beklemek zorunda değilsin; yoksa koşullu/bekliyor yaz. Bu kural demo emulator'da otomatik doğrulandı.

Koşullu testleri yapamamak hata değildir; geçti yerine Bekliyor/Uygulanamadı yaz. Backend belge/alan değiştirme, yarım transaction, sahte owner, başka UID yolu ve yarış kontrollerinin 52 demo sonucu DEV-014'tedir; bunları Firebase konsolunda veri değiştirerek tekrar yapma.

## Önceden geçen dokuz hesap testi — isteğe bağlı regresyon

H1 mail bağlantısı + uygulamada doğrulama; H2 hesaba özel görev; H3 çıkış iptali; H4 onaylı çıkış/guest kayıtları; H5 yanlış/doğru parola ve hesabın görevinin dönmesi; H6 tam kapat-aç oturumu; H7 giriş/kayıt geçişinde parola temizliği; H8 şifre sıfırlama + yeni şifreyle giriş; H9 ikinci hesap kişisel veri ayrımı. Önceki kabul HESAP-MANUEL-SONUCLAR içindedir; bu sürümde yeniden koşulursa yeni sonuç olarak kaydedilir.

## Sonuç formatı

`1 geçti, 2 bekliyor (doğrulanmamış hesap yok), 3 geçti, ... 18 hata: ...` biçimini kullan. Hata olduğunda numara, hesap rolü, işlem, görünen tam hata ve yaklaşık saati bildir. Parola, doğrulama/davet bağlantısı veya token paylaşma. Bağımlı adımları bir engelden sonra geçti sayma.

## DEV-016 kullanıcı bulgusu ve yeni hedefli tekrar — henüz geçti değil

Kullanıcı 20 Aralık ad/üye satırı titremesi ve offline sonrası uzun Yenile+bağlantı hatası bildirdi; ev silme/üye çıkarma/geçmiş kaldırma istedi. Bütün önceki 41 adım topluca geçti sayılmadı.

42. Adı Ali yap; Evim'de 20–30 saniye bekle ve art arda Yenile/geri-gir yap: ad kaybolup gelmemeli. Gerçek hesap değişiminde eski ad kalmamalı.
43. Ağı kapatıp Yenile: en geç yaklaşık 15 saniyede sonuç/hata; spinner sonsuz kalmamalı. Ağı açıp Yenile: ev/adlar geri gelmeli. İşlem sonucu belirsizse tekrar yazmadan yenile.
44. Owner, kullanılmayan daveti iptal etsin; bitmiş davette Geçmişten kaldır → önce Vazgeç, sonra onay: ilkinde kalsın, ikincide yenile/kapat-aç sonrası kalksın; mevcut üyelikler etkilenmesin. Aktif davette geçmiş silme yerine önce iptal gerekir.
45. Owner diğer üyede Evden çıkar → Vazgeç: üye kalsın. Sonra onay: üye listeden kalksın, hedef hesapta Yenile/yeniden aç sonrası Evim evsiz olsun; kişisel kayıtları kalsın. Hedefin yeni ev kurması veya yeni davetle katılması mümkün olmalı. Üye rolünde yönetim düğmeleri olmamalı.
46. **En son:** Owner Evi sil → Vazgeç: ev kalsın. Ardından gerçekten denemek istiyorsan onay: owner evsiz olsun; diğer üyeler Yenile/yeniden aç sonrası evsiz olsun, eski davetler çalışmasın, kişisel görev/ürünler korunsun. Her hesap yeni ev kurabilsin/katılabilsin. Bu işlem ev erişimini kapatır; eski evin fiziksel belge purge'ü yapılmaz.

## DEV-017 — kullanıcı isteği sonrası ek testler (henüz geçti değil)

47. Owner ile Evim'e gir: ad solda, Evden çıkar aynı kişinin sağında olmalı. Uzun ad/dar ekran/büyük yazıda taşma olmamalı; owner'ın kendi yanında çıkar/ayrıl olmamalı.
48. Üye ile kendi satırındaki Evden ayrıl → Vazgeç: üyelik ve kişisel kayıtlar korunmalı. Gerçekten ayrılmak istersen onay: evsiz görünmeli; owner Yenile sonrası o üyeyi görmemeli. Kişisel görev/ürünler ve Auth hesabı korunmalı.
49. Ayrılan hesap kullanılan eski linkle katılamamalı; yeni geçerli davetle katılabilmeli veya yeni ev kurabilmeli. Owner gönüllü ayrılma yapamaz; evi sahipsiz bırakmamak için mevcut Evi sil akışı vardır, bu tüm üyeleri etkiler. Gerçek ayrılma testini yapamadıysan bekliyor yaz.

## Son hedefli tekrar — kullanıcı bildirimi

21 Aralık 2026: kullanıcı son verilen beş testin tamamını geçti bildirdi. Ad kararlılığı (42), offline→online yenileme (43), kişi/çıkarma satırı (47), ayrılma iptal/onayı (48) ve eski/yeni davetle dönüş (49) kabul edildi. Bu bildirim 44–46 davet geçmişi/owner çıkarma/ev silme veya koşullu yarış/expired/native testlerinin tümünü geçmiş saymaz. Önceki “bekliyor” ifadeleri liste oluşturma tarihinin durumudur.
