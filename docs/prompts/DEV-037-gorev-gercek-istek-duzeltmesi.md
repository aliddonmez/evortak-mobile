# DEV-037 — Kullanıcı bulgusu: sıralı görev tamamlama reddi

23 Aralık 2026. Kullanıcı Mert hesabında Ali sorumlu sıralı görev oluşturup tamamladığında ret; sorumluyu Mert yaptığında da ret bildirdi. Ayrıca listede bulamadığı görevin gerçekleşme geçmişi görünmektedir. Geçmişin korunması mevcut görevin varlığını kanıtlamaz. DEV-036 manuel kabulü bu bulgu nedeniyle açık.

[EV-35 v1.0](kumeler/35-gorev-gercek-istek-duzeltmesi.md) koddan önce: üç küçük prompt/dört AC. Gerçek Dart save batch'ini demo backend ile birlikte kontrol et, kanıtlanmış nedeni dar düzelt; mevcut veri ve yetkileri koru. Önceki testler backend fixture ve adaptör hook'larını ayrı doğrulamıştı; birleşik yol eksikliği saklanmaz. Canlı veri yalnız salt okunur incelenebilir; okuma başarısızlığı kaybın kanıtı değildir. Yeni modüle geçme.
