# EvOrtak — Ortak görev/alışveriş — Swift referans sözleşmesi

Sürüm: 1.0 · 18 Aralık 2026 · Mevcut koddan geriye dönük tamamlanmış modül sözleşmesi. UR-03/04/05/06/12; EV-13; Flutter aktarımı bekliyor.

## Kaynak ve sorumluluk

Swift: HouseholdCollectionRepository, HouseholdTaskRepository, HouseholdShoppingRepository, FirestoreCollectionStore, FirestoreTaskRepository, FirestoreShoppingRepository, CollectionFeedEvent; TaskParticipation/TaskRotation/TaskSchedule; Firebase/OrtakGorevler.md, OrtakAlisveris.md, GorevAtama.md, DonusumluGorevler.md, firestore.rules. Son dönüşüm notu önceki “dönüşüm henüz yok” aşamasını günceller. Eski notun o zamanki sınırı güncel durum gibi okunmaz.

## Kaynak seçimi ve gizlilik

Kişisel users/<uid>/tasks ve shopping yalnız hesap sahibinindir. Eski personal=false hesabın özel verisini eve aktarma rızası değildir; Bana özel olarak korunur. Yeni ortak kayıtlar households/<home>/tasks ve shopping içinde başlar. Üyelik listener'ı home değişiminde eski ortak kaynağı bırakır, generation ile geç sonuçları eler. Yerel ortak önbellek UID+ev bazlı ayrıdır. Ana kayıt kimlikleri çakışırsa birleşik liste hata verir. Tek editör eylemi kişisel ve ortak grubu birden değiştirip sessiz taşıma yapamaz.

Üyelik eksik/bozuk/hatalıysa ortak yazma açılmaz; kişisel veriler ortak görünmez. Kaynak hazır/editable durumları UI'ya açık iletilir. Başlatılmamış üyelik veya yalnız boş önbellek, sunucu yetkisi değildir.

## Revizyon ve çevrimdışı davranış

Her evin tasks ve shopping koleksiyonunda bağımsız `_state {schemaVersion:1,revision}` belgesi vardır. Her ortak paket revision'ı bir artırır; kayıtlarda _revision yeni state ile eşleşir. Kurallar get/getAfter ile eski/yeni durumu doğrular. Aynı sürümden iki yazının yalnız biri kabul edilir; kaybeden bütün paket reddedilir. Tekrar tamamlama+successor aynı pakettir. Farklı iki görevi aynı anda değiştirmek de koleksiyon sürümünde çakışabilir; bu bilinçli referans tercihidir, kayıt bazlı çakışma çözümü iddiası yoktur.

Offline görev/alışveriş Firestore kuyruğuna gider; yerel değişim sunucuda kabul edildi diye gösterilmez. Reddedilen yazı başarı değildir; güncel kaynak/hata sunulur. Davet ve görünen ad transaction'ı aynı kuyruğun serbest işlemi değildir. Hesap/ev değişiminde kuyruk başka kaynağa taşınmaz.

## İşlem ve aktör matrisi

| İşlem | Doğrulanmış güncel üye | Ek koşul |
|---|---|---|
| Ortak görev/ürün oku/ekle/düzenle/sil | İzinli | Şema + revision + geçerli ev sınırı; başka ev reddi |
| Görevde sorumlu seç | İzinli | Yalnız güncel üye; kişisel göreve ev üyesi atanmaz |
| Üstlen | İzinli | Kendi actor kimliği; başka üstlenen varsa çakışma |
| Üstlenmeyi bırak | Yalnız üstlenen | Başkasının üstlenmesi silinemez |
| Ben yaptım | İzinli | Gerçek actor kaydedilir; üstlenme temizlenir; sorumlu değişmez |
| Dönüşümlü tamamla | İzinli | Planlanan sıraya göre bir adım; tek successor; 2–50 tekil üye |
| Geri al | Kural uygunsa | Sonraki açık silinir/yapan temizlenir; sonraki tamamlanmışsa reddet |
| Üye görünen adı | Yalnız kendi adı | 1–40; üyelerin e-postası görünmez |
| Kişisel veriyi oku | Yalnız sahibi | Aynı ev üyeliği genişletmez |

Görev aktör alanları optional'dır; eski tamamlanmış veriye sahte yapan eklenmez. completedByName tarihsel görünen ad kopyasıdır; sonradan profil değişimi eski yapan adını yeniden yazmaz. Üstlenme sırayı ilerletmez; erteleme sırayı/sorumluyu korur. Alışveriş alındı/yine lazım aynı kimlik ve miktardır; silme onaylıdır. Ortak alışverişi üstlenen kişi özelliği Swift ShoppingItem üzerinde uygulanmış varsayılmaz.

## Kabul ve kanıt

AC-EV-13.1…5. Swift notlarında yerel demo kural grupları aşamalı 54/82/108/132 kontrol ve kullanıcı iki hesaplı kabul bildirimi bulunur; bu sayılar kümülatif regresyon aşamalarıdır, toplanıp 376 ayrı test denmez. Bugün çalıştırılmadı. Flutter görev/alışverişi saf kurallar/yerel listelerdedir; bu ortak liste bulut repository/revizyon rules henüz taşınmadı. Ayrı ev/davet/üyelik rules ise EV-15/16 ile vardır. Flutter doğrudan erişim/çakışma testleri ayrı ortamda yeniden yapılmalıdır.


[Veri modeli](../04-veri-modeli.md) · [Yetki](../06-yetkilendirme.md) · [Kabul matrisi](../KABUL-MATRISI.md) · [Belge kapsamı](../GERIYE-DONUK-TAMAMLAMA.md)
