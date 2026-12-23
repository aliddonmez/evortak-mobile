# DEV-020 — Ortak görev temeli

21 Aralık 2026 · Kullanıcı ilerlemeye devam edilmesini istedi. Ortak alışveriş 1–7 ve 9 kullanıcı kabulü geçti; 8 bekliyor. Sonraki sıra ortak görevdir.

## Fiilen kullanılan görev
Asistanın koddan önce hazırladığı [EV-18 v1.0](kumeler/18-ortak-gorev-temeli.md) P-EV-18.1…5 tam metinleri sırayla uygulanır. İlgili öğretmen şartı gerçek online CRUD, rol/yetki, PDD ve kanıttır; gerçek ekran/veri yapısı sayısı şişirilmez. İlk görev dilimi tek seferlik görev ve gerçek yapanla sınırlı; atama/üstlenme/dönüşüm ayrıca koddan önce sözleşme gerektirir. Mevcut TaskRules ve alışveriş adaptörü incelendi; ikinci ortak kaynakta listener/revision/workspace kodunu kopyalamamak için sınırlı ortaklaştırma bu görev kapsamıdır. Sonuç [DEV-020](../dogrulama/DEV-020.md) içinde gerçek komut/kanıt/engel olarak yazılır. Eski DEV kayıtları değişmez.

## Uygulama sırasında çıktı yeri netleştirmesi

Ortak Firestore adaptörü core'un feature'a bağımlı olmaması için `features/household/data/firestore_record_repository.dart` içinde; yaşam döngüsü koordinatörü `app/household_record_workspace.dart` içinde tutulur. Talimat: aynı codec/revision/feed davranışını bu konumlarda uygula, alışveriş public entry point ve wire şemasını koru. Şema veya ürün kapsamı değişmez.

Kaynak incelemesinde adsız üyenin “Ev üyesi N” sunum adının gerçek profil adı gibi completion'a yazılmaması gerektiği bulundu. Talimat: HouseholdMember'a yalnız sunum/metadata hasProfileName/recordedName ayrımı ekle; Firestore members okuyucusu gerçek profil varlığını işaretlesin, main completion adı için recordedName kullansın. Eski constructor kullanımı geriye uyumlu kalsın; UID yine gerçek actor'dır, sahte ad üretilmez. AC-18.2 kapsamında test et.
