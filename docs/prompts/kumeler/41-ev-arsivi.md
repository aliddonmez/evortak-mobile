# EV-41 — Son üyeye salt okunur ev arşivi
DEV-043 v1.0 koddan önce; [tam sözleşme](../../modules/ev-arsivi.md). AGENTS/öğretmen/KALAN-PLAN, mevcut borç ve erişim kararları korunur.
1. P-EV-41.1: immutable D12 model/port ve eski veri/kimlik sözleşmesi. AC-41.1 katı sekiz alan/snapshot; AC-41.2 eski kapanmış eve otomatik yeni hak yok.
2. P-EV-41.2: son üye/finance gate ve atomik home+membership+archive, backend iki yönlü bağ. AC-41.3 son kişi/açık finans ret; AC-41.4 eksik/forged paket ret ve repeat/parallel tek sonuç.
3. P-EV-41.3: yalnız okuyucuya kaynak read, tüm closed source yazıları ret, scoped list. AC-41.5 başka/ayrılan hesap/global sorgu ret; AC-41.6 gerçek kaynak/V1-V2/history read ve aynı kimlik; işlem/yeniden açma yok.
4. P-EV-41.4: Account→E15, page-owned VM, açık archive onayı ve scope/error/empty/320-2x. AC-41.7 navigation ve onay/Vazgeç; AC-41.8 UID/late/yenile/okunamayan veri korunur.
5. P-EV-41.5: hedefli gerçek adapter/domain/widget/rules ve etkilenen regresyon, native/data/belge/iz. AC-41.9 gerçek kanıtla 15/15 (final kabul değil); AC-41.10 tek güvenli manuel paket/kullanıcı sonucunu bekle/push hatırlat.

v1.1 kapanış kapısı (ilgili kuraldan önce): Son üyeli yeni kapanışta arşiv belgesi zorunludur; eski client'ın yalnız deletedAt+üyelik silme paketi reddedilir. Böylece üç parça iki yönlü atomiktir. Çok kişili tarihsel kapatma arşiv hakkı üretmez ve eski closed kaynaklara geriye dönük hak açılmaz. Eski testlerde yalnız son-üye kapanışı beklentisi yeni açık sözleşmeyle uyarlanır; koşulsuz payload zenginleştirme yok.
