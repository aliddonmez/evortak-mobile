import '../../../core/presentation/experience_widgets.dart';
import '../../../app/finance_workspace.dart';
import 'finance_panel.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/household_workspace.dart';
import '../../../app/swift_style.dart';
import '../../account/application/account_view_model.dart';
import 'expense_planner_page.dart';

// P-EV-30.1: prototype navigation and card hierarchy, only implemented actions.
class ExpensesPage extends StatelessWidget {
  const ExpensesPage({
    super.key,
    this.account,
    this.households,
    this.finance,
    required this.onAccount,
  });
  final AccountViewModel? account;
  final HouseholdWorkspace? households;
  final FinanceWorkspace? finance;
  final VoidCallback onAccount;

  @override
  Widget build(BuildContext context) {
    final home = households?.models?.home;
    return ListenableBuilder(
      listenable: Listenable.merge([?account, ?households, ?home, ?finance]),
      builder: (context, _) {
        final palette = SwiftPalette(context);
        final user = account?.ready == true ? account?.account : null;
        final activeHome = home?.household;
        final ready =
            user?.verified == true &&
            activeHome != null &&
            activeHome.memberIds.contains(user!.id) &&
            home?.userId == user.id &&
            home?.loaded == true &&
            home?.membersLoading == false;
        final notice = user == null
            ? 'Ortak masraflar için hesabına giriş yap.'
            : !user.verified
            ? 'Ortak masraflar için önce e-posta adresini doğrula.'
            : home == null
            ? 'Ev bilgilerine erişilemiyor. Hesabım bölümünden evini kontrol et.'
            : !home.loaded
            ? home.error ?? 'Ev bilgileri yükleniyor.'
            : activeHome == null
            ? 'Paylaşım için önce bir ev oluştur veya davetle katıl.'
            : home.membersLoading
            ? 'Ev üyeleri yükleniyor.'
            : 'Ev üyeliğini Hesabım bölümünden kontrol et.';
        return Scaffold(
          backgroundColor: palette.background,
          appBar: AppBar(title: const Text('Masraflar')),
          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const PageIntro(
                      title: 'Ortak masraflar',
                      subtitle: 'Paylar, ödemeler ve faturalar bir arada.',
                    ),
                    if (ready) ...[
                      NavigationTile(
                        title: 'Paylaşımı hesapla',
                        subtitle: 'Kaydetmeden önce kişi paylarını önizle.',
                        icon: CupertinoIcons.divide,
                        onTap: () => Navigator.push<void>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExpensePlannerPage(home: home!),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                    ] else
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: palette.card,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              ready
                                  ? 'Masraf paylaşımını planla'
                                  : 'Evinle bağlantı kur',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              ready
                                  ? 'Evindeki kişileri seç; toplam tutarı eşit veya özel paylarla böl.'
                                  : notice,
                            ),
                            const SizedBox(height: 16),
                            if (ready)
                              CupertinoButton.filled(
                                onPressed: () {
                                  Navigator.push<void>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ExpensePlannerPage(home: home!),
                                    ),
                                  );
                                },
                                child: const Text('Paylaşımı hesapla'),
                              )
                            else ...[
                              if (user?.verified == true &&
                                  home != null &&
                                  !home.loaded &&
                                  home.error == null)
                                const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: CupertinoActivityIndicator(),
                                ),
                              if (account != null)
                                CupertinoButton(
                                  onPressed: onAccount,
                                  child: const Text('Hesabıma git'),
                                ),
                              if (user?.verified == true && home != null)
                                CupertinoButton(
                                  onPressed: home.busy ? null : home.start,
                                  child: const Text('Ev bilgilerini yenile'),
                                ),
                            ],
                          ],
                        ),
                      ),
                    if (ready && finance?.model != null) ...[
                      const SizedBox(height: 24),
                      FinancePanel(
                        key: ValueKey(finance!.scopeKey),
                        model: finance!.model!,
                        home: home!,
                      ),
                    ],
                    const SizedBox(height: 20),
                    Text(
                      'Paylaşımı hesapla kaydetmeden önizleme içindir. Masraf ekle ile kaydedilen gider ve kişi payları evinle paylaşılır.',
                      style: TextStyle(color: palette.secondary, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
