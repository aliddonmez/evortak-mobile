# FL-04 — Ev, üyelik ve ev yönetimi

Sürüm: 1.1 · EvOrtak Flutter geliştirme sözleşmesi.

## Amaç
Tek aktif ev ve gerçek yönetici/üye yetkileriyle sakin Evim ekranını kur.

## Bağlam
Gereksinim:UR-02/03/11; DR-02/04/05. Önkoşul:FL-00…03. FL-00 ortak kuralları, 01…07 analiz ve tasarım belgeleri ve bu kümenin tüm alanları geliştirme bağlamıdır; önceki adımların çıktıları korunur.

D01 households/{home}: name String trim2…60 UTF16, ownerID String, memberIDs sıralı tekil UID listesi, createdAt server Timestamp; optional deletedAt Timestamp, adminTransferId null/String, adminEpoch eksikse boş String. D02 users/{uid}/membership/current: householdID String; katılmada inviteID String üyelik nesli, kurucuda yok/boş. D03 households/{home}/members/{uid}: displayName trim1…40 UTF16; profil belgesi olmayabilir, eksik ad gerçek üye sırasına göre Ev üyesi N olarak gösterilir; e-posta paylaşılmaz.
OwnerID memberIDs içinde olmalı; rol ayrı client yazısı değil owner karşılaştırmasıdır. Bir UID aynı anda tek aktif ev. create ev+kurucu membership atomik, profile otomatik sahte ad eklenmez. Ad düzenleme yalnız kendi üye profili. Root/member/current işlemleri server verification ve aktif home/current eşleşmesiyle yetkilendirilir.
E06 Evim: üstte ev adı/kısa rol-üye özeti, üyeler listesi; ad solda, rol/(Sen) etiketi; owner'ın diğer üyelerde küçük Evden çıkar eylemi sağda. Üyenin kendisi Evden ayrıl yapabilir; owner kendini çıkaramaz. Kendi ev adını kaydetme/davetler/yıkıcı ayarlar ana görünümü doldurmaz; Ev ayarları/Davetler ayrı alt rota. Yönetici devri ve ev araçları kısa gezinme satırları. Evsizde oluştur/link önizleme; doğrulanmamışta doğrulama yolu. Aynı ev yenilenirken isimler kaybolup yanıp sönmez.
Finans kapıları FL-12/13'te gelince ayrılma/çıkarma kendi açık borç/alacak/ödeme-düzeltme rezerviyle engellenir; başka kişinin ilgisiz borcu bireyi kilitlemez. Owner başka kişi varken devretmeden ayrılamaz. Son üye arşiv FL-19; çok üyeli Evi sil/deletedAt kapatma owner-only ve evin tüm açık finansında ret, arşiv hakkı üretmez. Kaynakları hard purge etme.

## Sıralı küçük promptlar

### P-FL-04.1 — Ev repository ve atomiklik

```text
HouseholdRepository ve Firestore adaptörünü oluştur. Ev oluşturma ve kurucu üyeliği transaction; verified/evsiz kapısı backend'de. Her okuma/işlem UID/home sabit,15 sn bekleme sınırı ve belirsiz sonuç mesajı olsun. Timeout işlem iptal edildi anlamına gelmez; yeniden sunucu sonucu okunur.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-04 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-04.2 — Üye yaşam döngüsü

```text
Kendi profil adı dışında yabancı member yazısını reddet. Ayrılma/owner çıkarma home.memberIDs+ilgili current silme+varsa profil silme aynı transaction, finans guard read setinde. Owner kendi kendini çıkaramaz. Kapatma soft deletedAt; eski üyeliğe işaret kalan client kendi pasif membership'ini temizleyebilir. Başarısız eylemin hata mesajı arka plan snapshot'ında kaybolmasın; açık modal uyarı ver.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-04 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-04.3 — Ev ViewModel ve kaynak yaşam döngüsü

```text
HouseholdViewModel/Workspace portlardan aktif üyelik, home ve üye profillerini izlesin. Aynı ev yenilenirken adları koru, gerçek UID/home/owner-epoch değişiminde eski rota ve ayar eylemini kapat. Busy çift istek engeli ve15sn belirsiz sonuç/hata alanları ayrı; işlem açıklaması arka plan snapshot'ıyla kaybolmasın.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-04 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-04.4 — E06 Evim ve ayar alt rotası

```text
Yukarıdaki Evim özeti/üyeler/eylem sağda/ayrı Davetler ve Ev ayarları hiyerarşisini FL-01 ile kur. Üyenin kendisinde ayrıl, owner diğerinde çıkar, kendisinde çıkarma yok. Her yıkıcı işlem Cupertino onaylı; Vazgeç yazmaz, hata görünür modal; evsiz/doğrulanmamış/loading/error gerçek durumlar.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-04 koşullarını kaynak/test ile ilişkilendir.
```

### P-FL-04.5 — Ev ve üyelik doğrulaması

```text
Demo rules üzerinde outsider, self-role, unverified, partial create/removal/closure, closed home ve eski üyelik retlerini doğrula. VM ad kararlılığı/UID geç yanıt/timeout ve UI iptal/320px/2x testleri; FL-13 finans guard ve FL-19 arşiv geldiğinde ilgili senaryoları tekrar bağla.
Yalnız bu kümenin çıktı kapsamını değiştir; önceki kabul edilmiş davranışı koru.
İlgili AC-FL-04 koşullarını kaynak/test ile ilişkilendir.
```

## Kabul kriterleri

- **AC-FL-04.1:** Create ev+membership tek sonuçtur; ikinci aktif ev ve kısmi create backend reddi.
- **AC-FL-04.2:** Üye yalnız kendi adını yazar; owner dışında çıkarma/kapatma ret, owner kendi çıkarma ret.
- **AC-FL-04.3:** Aynı ev yenilemesinde ad sabit; scope kaybında açık alt rota/isim/eylem gizlenir.
- **AC-FL-04.4:** Borç kapıları tamamlandığında reddedilen ayrılma/çıkarma/kapatma görünür açıklama verir; kişisel JSON/Auth korunur.

## Çıktılar
- `lib/features/household/`
- `lib/app/household_workspace.dart`
- `firebase/firestore.rules`
- `test/household_domain_test.dart`
- `test/household_management_test.dart`
- `test/household_view_models_test.dart`
- `test/household_page_test.dart`
- `test/household_finance_feedback_test.dart`
- `tool/check_household_rules.py`

## Kapsam dışı
Profil adından rol verme, veri purge, gerçek kullanıcıyı test için çıkarma; yeni ev kapasitesi uydurma.
