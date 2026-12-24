import '../../archives/domain/home_archive.dart';
import '../../archives/application/home_archive_view_model.dart';

import 'dart:async';

import '../../expenses/presentation/expense_planner_page.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/invitation_inbox.dart';
import '../../../app/swift_style.dart';
import '../application/household_view_model.dart';
import '../application/invitation_view_model.dart';
import '../domain/household.dart';
import 'invitation_list.dart';
import '../../admin_transfers/domain/admin_transfer_repository.dart';
import '../../admin_transfers/presentation/admin_transfer_page.dart';

// P-EV-15.4: Swift's grouped household form, with explicit invitation consent.
class HouseholdPage extends StatefulWidget {
  const HouseholdPage({
    super.key,
    required this.home,
    required this.invitations,
    required this.inbox,
    this.adminTransfers,
    this.archives,
  });
  final HomeArchiveRepository Function()? archives;
  final HouseholdViewModel home;
  final InvitationViewModel invitations;
  final InvitationInbox inbox;
  final AdminTransferRepository Function(String homeId)? adminTransfers;
  @override
  State<HouseholdPage> createState() => _HouseholdPageState();
}

class _HouseholdPageState extends State<HouseholdPage> {
  final _name = TextEditingController();
  final _memberName = TextEditingController();
  final _link = TextEditingController();
  String? _shownHome, _shownOwner, _shownAdminEpoch;
  bool _settingLink = false;
  HouseholdViewModel get home => widget.home;
  InvitationViewModel get invitations => widget.invitations;

  @override
  void initState() {
    super.initState();
    _link.addListener(_linkEdited);
    home.addListener(_homeChanged);
    widget.inbox.addListener(_incoming);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _refresh();
      if (mounted) _incoming();
    });
  }

  void _homeChanged() {
    if (!mounted) return;
    final current = home.household;
    if (_shownHome == current?.id) {
      if (_shownOwner != current?.ownerId ||
          _shownAdminEpoch != current?.adminEpoch) {
        _shownOwner = current?.ownerId;
        _shownAdminEpoch = current?.adminEpoch;
        invitations.clearForHome();
        if (current != null && home.isOwner) {
          scheduleMicrotask(() {
            if (mounted && home.isOwner && home.household?.id == current.id) {
              invitations.load(current.id);
            }
          });
        }
      }
      return;
    }
    _shownOwner = current?.ownerId;
    _shownAdminEpoch = current?.adminEpoch;
    final previousHome = _shownHome;
    _shownHome = home.household?.id;
    _memberName.clear();
    if (previousHome != null) {
      invitations.clearForHome();
    } else {
      // Joining can deliver the first home snapshot before accept returns.
      // Keep that in-flight acceptance valid so its explicit inbox is cleared.
      invitations.clearPreview();
    }
  }

  void _linkEdited() {
    if (!_settingLink) invitations.clearPreview();
    if (mounted) setState(() {});
  }

  void _incoming() {
    final link = widget.inbox.link;
    if (!mounted) return;
    if (link == null) {
      setState(() {});
      return;
    }
    if (_link.text == link) {
      if (home.loaded &&
          home.household == null &&
          invitations.preview == null &&
          !invitations.busy) {
        invitations.inspect(link);
      }
      return;
    }
    _settingLink = true;
    _link.text = link;
    _settingLink = false;
    invitations.clearPreview();
    if (home.loaded && home.household == null) invitations.inspect(link);
  }

  Future<void> _refresh() async {
    await home.start();
    final current = home.household;
    if (mounted && home.isOwner && current != null) {
      await invitations.load(current.id);
    }
  }

  Future<void> _create() async {
    FocusScope.of(context).unfocus();
    if (await home.create(_name.text)) {
      final current = home.household;
      if (mounted && current != null && home.isOwner) {
        _name.clear();
        await invitations.load(current.id);
      }
    }
  }

  Future<void> _join() async {
    final shown = invitations.preview;
    if (shown == null) return;
    final confirmed = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text('${shown.householdName} evine katılınsın mı?'),
        message: const Text(
          'Kişisel görevlerin ve alışveriş kayıtların paylaşılmayacak.',
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Bu eve katıl'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Vazgeç'),
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    if (await invitations.accept(expectedId: shown.id)) {
      widget.inbox.clearIfMatches(shown.link);
      if (mounted) await home.load();
    }
  }

  // P-EV-16.3: destructive features require explicit confirmation on this home.
  bool _archiving = false;
  Future<void> _archiveHome() async {
    final current = home.household;
    final factory = widget.archives;
    if (_archiving || current == null || factory == null || !home.isOwner) {
      return;
    }
    final yes = await showCupertinoDialog<bool>(
      context: context,
      builder: (c) => CupertinoAlertDialog(
        title: const Text('Evi arşivle?'),
        content: const Text(
          'Ev kapanacak. Geçmiş kayıtlar yalnız senin Hesabım → Ev arşivleri bölümünde görüntülenebilecek. Kayıtlar silinmez; bu işlem geri alınmaz.',
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Vazgeç'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Arşivle'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted || home.household?.id != current.id) return;
    setState(() => _archiving = true);
    final vm = HomeArchiveViewModel(factory());
    final ok = await vm.archiveHome(current.id);
    final message = vm.error;
    vm.dispose();
    if (!mounted) return;
    setState(() => _archiving = false);
    if (ok) {
      await home.load();
      if (mounted) Navigator.pop(context);
    } else {
      await showCupertinoDialog<void>(
        context: context,
        builder: (c) => CupertinoAlertDialog(
          title: const Text('Ev arşivlenemedi'),
          content: Text(message ?? 'Evini yenileyip tekrar dene.'),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(c),
              child: const Text('Tamam'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _manage({HouseholdMember? member}) async {
    final current = home.household;
    if (current == null || !home.isOwner) return;
    final deleting = member == null;
    final confirmed = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text(
          deleting
              ? '${current.name} silinsin mi?'
              : '${member.displayName} evden çıkarılsın mı?',
        ),
        message: Text(
          deleting
              ? 'Tüm üyelerin bu eve erişimi kapanır ve davetler geçersiz olur. Herkes yeni bir ev oluşturabilir. Kişisel görev ve alışveriş kayıtları korunur.'
              : 'Bu üyenin eve erişimi kapanır. Yeniden katılması için yeni davet gerekir. Kişisel kayıtları korunur.',
        ),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: Text(deleting ? 'Evi sil' : 'Üyeyi çıkar'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Vazgeç'),
        ),
      ),
    );
    if (!mounted || confirmed != true || home.household?.id != current.id) {
      return;
    }
    final attempted = home;
    if (deleting) {
      if (await attempted.deleteHome()) {
        invitations.clearForHome();
      } else {
        await _operationFailed(attempted, current.id, 'Ev silinemedi');
      }
    } else {
      if (!await attempted.removeMember(member.id)) {
        await _operationFailed(attempted, current.id, 'Üye çıkarılamadı');
      }
    }
  }

  // P-EV-16.5: only a member may confirm departure from their current home.
  Future<void> _leave() async {
    final current = home.household;
    if (current == null || home.isOwner) return;
    final confirmed = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text('${current.name} evinden ayrılsın mı?'),
        message: const Text(
          'Bu eve erişimin kapanır. Yeniden katılmak için yeni davet gerekir. Kişisel görev ve alışveriş kayıtların korunur.',
        ),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Evden ayrıl'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Vazgeç'),
        ),
      ),
    );
    if (!mounted || confirmed != true || home.household?.id != current.id) {
      return;
    }
    final attempted = home;
    if (await attempted.leaveHome()) {
      invitations.clearForHome();
    } else {
      await _operationFailed(attempted, current.id, 'Evden ayrılamadın');
    }
  }

  // P-EV-33.2: show the repository's reason without scrolling to the footer.
  Future<void> _operationFailed(
    HouseholdViewModel attempted,
    String expectedHome,
    String title,
  ) async {
    if (!mounted ||
        !identical(home, attempted) ||
        home.household?.id != expectedHome) {
      return;
    }
    final message =
        attempted.lastOperationError ??
        attempted.error ??
        'İşlem tamamlanamadı. Evini yenileyip yeniden dene.';
    await showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  // P-EV-16.5: the name and its action share one accessible, wrapping row.
  Widget _memberRow(HouseholdMember member) {
    final isMe = member.id == home.userId;
    final canRemove = home.isOwner && !isMe;
    final canLeave = !home.isOwner && isMe;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${member.displayName}${isMe ? ' (Sen)' : ''}',
              style: const TextStyle(fontSize: 16, height: 1.35),
            ),
          ),
          if (canRemove || canLeave) ...[
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 128),
              child: Tooltip(
                message: canRemove
                    ? '${member.displayName} kişisini evden çıkar'
                    : 'Bu evden ayrıl',
                child: CupertinoButton(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  onPressed: home.busy || invitations.busy
                      ? null
                      : canRemove
                      ? () => _manage(member: member)
                      : _leave,
                  child: Text(
                    canRemove ? 'Evden çıkar' : 'Evden ayrıl',
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontSize: 14,
                      color: CupertinoColors.systemRed,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String text, {Color? color}) => Padding(
    padding: const EdgeInsets.all(16),
    child: Text(
      text,
      style: TextStyle(fontSize: 16, color: color, height: 1.35),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String hint, {
    int? maxLength,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: TextField(
      controller: controller,
      enabled: !home.busy && !invitations.busy,
      maxLength: maxLength,
      decoration: InputDecoration(hintText: hint, counterText: ''),
      onChanged: (_) => setState(() {}),
    ),
  );

  Widget _button(String label, VoidCallback action, {bool enabled = true}) =>
      Align(
        alignment: Alignment.centerLeft,
        child: CupertinoButton(
          onPressed: home.busy || invitations.busy || !enabled ? null : action,
          child: Text(label),
        ),
      );

  bool _valid(String text, String Function(String) rule) {
    try {
      rule(text);
      return true;
    } on HouseholdFailure {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([home, invitations]),
    builder: (context, _) {
      final palette = SwiftPalette(context);
      final current = home.household;
      return Scaffold(
        backgroundColor: palette.grouped,
        appBar: AppBar(title: const Text('Evim')),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  20,
                  16,
                  24 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                children: [
                  if (current != null && home.loaded) ...[
                    if (widget.inbox.link != null)
                      GroupedSection(
                        children: [
                          _row(
                            'Zaten bir eve üyesin. Başka bir eve katılmak için mevcut üyeliğin değişmeden devam edemezsin.',
                          ),
                          _button(
                            'Bekleyen daveti temizle',
                            widget.inbox.clear,
                          ),
                        ],
                      ),
                    GroupedSection(
                      title: 'Evim',
                      children: [
                        _row('Ev adı: ${current.name}'),
                        _row('Rolün: ${home.isOwner ? 'Yönetici' : 'Üye'}'),
                        _row('Üye sayısı: ${current.memberIds.length}'),
                      ],
                    ),
                    GroupedSection(
                      title: 'Ev üyeleri',
                      children: [
                        if (home.membersLoading)
                          if (home.members.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(16),
                              child: CupertinoActivityIndicator(),
                            ),
                        for (final member in home.members) _memberRow(member),
                        _field(_memberName, 'Evde görünen adın', maxLength: 40),
                        _button(
                          'Görünen adımı kaydet',
                          () => home.saveName(_memberName.text),
                          enabled: _valid(
                            _memberName.text,
                            HouseholdRules.memberName,
                          ),
                        ),
                        _row(
                          'Bu ad ev üyelerine görünür; e-posta adresin paylaşılmaz.',
                          color: palette.secondary,
                        ),
                      ],
                    ),
                    if (widget.adminTransfers != null)
                      GroupedSection(
                        children: [
                          _button('Yönetici devri', () {
                            final current = home.household;
                            if (current == null) return;
                            Navigator.push<void>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AdminTransferPage(
                                  home: home,
                                  homeId: current.id,
                                  repository: widget.adminTransfers!(
                                    current.id,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    if (home.isOwner) ...[
                      InvitationList(model: invitations, homeId: current.id),
                      GroupedSection(
                        title: 'Ev yönetimi',
                        children: [
                          _row(
                            current.memberIds.length == 1 &&
                                    widget.archives != null
                                ? 'Son üye olarak borç kalmadığında evi arşivleyip geçmişini görüntüleyebilirsin.'
                                : 'Yönetici evi sahipsiz bırakarak ayrılamaz. Evi silmek tüm üyelerin erişimini kapatır.',
                            color: palette.secondary,
                          ),
                          if (current.memberIds.length == 1 &&
                              widget.archives != null)
                            _button(
                              _archiving ? 'Arşivleniyor…' : 'Evi arşivle',
                              _archiveHome,
                            )
                          else
                            _button('Evi sil', () => _manage()),
                        ],
                      ),
                    ],
                    // P-EV-29.2: a working calculator, no unsaved financial record implied.
                    GroupedSection(
                      title: 'Masraflar',
                      children: [
                        _button('Masraf paylaşımını hesapla', () {
                          Navigator.push<void>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ExpensePlannerPage(home: home),
                            ),
                          );
                        }),
                      ],
                    ),
                    GroupedSection(
                      children: [
                        _row(
                          'Ortak görevlerin Bugün, ürünlerin Alışveriş ekranındaki Evimiz alanında. Kişisel kayıtların ayrı kalır.',
                          color: palette.secondary,
                        ),
                      ],
                    ),
                  ] else if (home.loaded) ...[
                    GroupedSection(
                      title: 'Yeni ev',
                      children: [
                        _field(_name, 'Ev adı', maxLength: 60),
                        _button(
                          'Ev oluştur',
                          _create,
                          enabled: _valid(_name.text, HouseholdRules.name),
                        ),
                        _row(
                          'Ev oluşturmak internet bağlantısı gerektirir. Mevcut kişisel kayıtların otomatik paylaşılmaz.',
                          color: palette.secondary,
                        ),
                      ],
                    ),
                    GroupedSection(
                      title: 'Davetle katıl',
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: TextField(
                            controller: _link,
                            enabled: !invitations.busy && !home.busy,
                            autocorrect: false,
                            textCapitalization: TextCapitalization.none,
                            decoration: const InputDecoration(
                              hintText: 'Davet bağlantısını yapıştır',
                            ),
                          ),
                        ),
                        _button(
                          'Daveti görüntüle',
                          () => invitations.inspect(_link.text),
                          enabled: _link.text.trim().isNotEmpty,
                        ),
                        if (invitations.preview case final invite?) ...[
                          _row('Katılacağın ev: ${invite.householdName}'),
                          _row(
                            'Bağlantıyı görüntülemek eve katılmak değildir. Katılmak için onay vermen gerekir.',
                            color: palette.secondary,
                          ),
                          _button('Bu eve katıl', _join),
                        ],
                      ],
                    ),
                  ],
                  if (home.error case final error?)
                    GroupedSection(
                      children: [_row(error, color: CupertinoColors.systemRed)],
                    ),
                  if (invitations.error case final error?)
                    GroupedSection(
                      children: [_row(error, color: CupertinoColors.systemRed)],
                    ),
                  if (invitations.message case final message?)
                    GroupedSection(children: [_row(message)]),
                  if (home.busy || invitations.busy)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: CupertinoActivityIndicator(),
                    ),
                  GroupedSection(children: [_button('Yenile', _refresh)]),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  @override
  void dispose() {
    home.removeListener(_homeChanged);
    widget.inbox.removeListener(_incoming);
    _link.removeListener(_linkEdited);
    _name.dispose();
    _memberName.dispose();
    _link.dispose();
    super.dispose();
  }
}
