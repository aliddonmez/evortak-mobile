import '../../../core/presentation/experience_widgets.dart';
import '../../archives/presentation/home_archive_page.dart';

import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/swift_style.dart';
import '../../../app/household_workspace.dart';
import '../../../app/invitation_inbox.dart';
import '../../household/presentation/household_page.dart';
import '../application/account_view_model.dart';
import 'account_name_editor.dart';
import '../../../app/notification_workspace.dart';
import '../../notifications/domain/notification_models.dart';
import '../../notifications/presentation/notification_entry.dart';
import '../../reminders/application/task_reminder_view_model.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({
    super.key,
    required this.model,
    required this.visible,
    this.households,
    this.inbox,
    this.notifications,
    this.reminders,
    this.onNotificationOpen,
  });
  final AccountViewModel model;
  final bool visible;
  final HouseholdWorkspace? households;
  final InvitationInbox? inbox;
  final NotificationWorkspace? notifications;
  final TaskReminderViewModel? reminders;
  final Future<void> Function(BuildContext, InboxNotification)?
  onNotificationOpen;
  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> with WidgetsBindingObserver {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _registering = false;
  bool _showPassword = false;
  bool _presenting = false;
  bool _editingName = false;
  bool _active = true;
  Timer? _verificationTimer;
  AccountViewModel get model => widget.model;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    model.addListener(_changed);
    _emailFocus.addListener(_focusChanged);
    _syncTimer();
    _changed();
  }

  void _focusChanged() {
    if (mounted) setState(() {});
  }

  void _clearPasswords() {
    _password.clear();
    _confirmation.clear();
    _showPassword = false;
  }

  @override
  void didUpdateWidget(AccountPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visible && !widget.visible) {
      _clearPasswords();
      _emailFocus.unfocus();
      _passwordFocus.unfocus();
    }
    if (!oldWidget.visible && widget.visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.visible && _active) {
          model.refresh(silent: true);
        }
      });
    }
    _syncTimer();
    _changed();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    _syncTimer();
    if (_active && widget.visible) model.refresh(silent: true);
  }

  void _syncTimer() {
    _verificationTimer?.cancel();
    _verificationTimer = null;
    if (widget.visible && _active && model.account?.verified == false) {
      _verificationTimer = Timer.periodic(
        const Duration(seconds: 15),
        (_) => model.refresh(silent: true),
      );
    }
  }

  void _changed() {
    _syncTimer();
    if (!widget.visible ||
        model.message == null ||
        _presenting ||
        _editingName ||
        !mounted) {
      return;
    }
    _presenting = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !widget.visible) {
        _presenting = false;
        return;
      }
      final message = model.message;
      model.clearMessage();
      if (message != null) {
        await showCupertinoDialog<void>(
          context: context,
          builder: (context) => CupertinoAlertDialog(
            title: const Text('Hesap'),
            content: Text(message),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(context),
                child: const Text('Tamam'),
              ),
            ],
          ),
        );
      }
      _presenting = false;
      if (mounted) _changed();
    });
  }

  Future<void> _authenticate() async {
    final saved = await model.authenticate(
      email: _email.text,
      password: _password.text,
      registering: _registering,
      confirmation: _confirmation.text,
    );
    if (saved && mounted) setState(_clearPasswords);
  }

  Future<void> _signOut() async {
    final confirmed = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Hesabından çıkılsın mı?'),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Çıkış yap'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Vazgeç'),
        ),
      ),
    );
    if (confirmed == true && mounted) await model.signOut();
  }

  Future<void> _editName() async {
    if (model.account == null || model.busy || _editingName) return;
    _editingName = true;
    final ownerId = model.account!.id;
    model.clearMessage();
    try {
      final saved = await showRecordEditor<bool>(
        context,
        AccountNameEditor(model: model),
      );
      if (saved != true && model.account?.id == ownerId) model.clearMessage();
    } finally {
      _editingName = false;
      if (mounted) _changed();
    }
  }

  void _openArchives() {
    final factory = widget.households?.models?.archives;
    final uid = model.account?.id;
    if (factory == null || uid == null || model.account?.verified != true) {
      return;
    }
    final repo = factory();
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ListenableBuilder(
          listenable: model,
          builder: (context, _) =>
              model.account?.id == uid && model.account?.verified == true
              ? HomeArchivePage(repository: repo)
              : const Scaffold(
                  body: Center(
                    child: Text('Hesap değişti. Bu alanı yeniden aç.'),
                  ),
                ),
        ),
      ),
    );
  }

  void _openHome() {
    final models = widget.households?.models;
    final inbox = widget.inbox;
    if (models == null ||
        inbox == null ||
        model.account?.verified != true ||
        models.home.userId != model.account?.id) {
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => HouseholdPage(
          home: models.home,
          invitations: models.invitations,
          adminTransfers: models.adminTransfers,
          archives: models.archives,
          inbox: inbox,
        ),
      ),
    );
  }

  Widget _text(String text, {IconData? icon}) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      children: [
        if (icon != null) ...[Icon(icon, size: 21), const SizedBox(width: 12)],
        Expanded(child: Text(text, style: const TextStyle(fontSize: 17))),
      ],
    ),
  );
  Widget _action(
    String label,
    VoidCallback action, {
    bool destructive = false,
  }) => SizedBox(
    width: double.infinity,
    child: CupertinoButton(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.all(16),
      onPressed: model.busy ? null : action,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 17,
          color: destructive
              ? CupertinoColors.systemRed.resolveFrom(context)
              : SwiftPalette(context).accent,
        ),
      ),
    ),
  );
  Widget _field(
    TextEditingController controller,
    String hint, {
    bool password = false,
    bool confirm = false,
  }) => TextField(
    controller: controller,
    focusNode: controller == _email
        ? _emailFocus
        : controller == _password
        ? _passwordFocus
        : null,
    enabled: !model.busy,
    obscureText: password && (confirm || !_showPassword),
    autocorrect: false,
    enableSuggestions: !password,
    textCapitalization: TextCapitalization.none,
    keyboardType: password
        ? TextInputType.visiblePassword
        : TextInputType.emailAddress,
    textInputAction: confirm || (password && !_registering)
        ? TextInputAction.done
        : TextInputAction.next,
    autofillHints: [
      password
          ? (_registering ? AutofillHints.newPassword : AutofillHints.password)
          : (_registering ? AutofillHints.email : AutofillHints.username),
    ],
    onSubmitted: (_) {
      if (confirm || (password && !_registering)) {
        _authenticate();
      } else {
        FocusScope.of(context).nextFocus();
      }
    },
    style: const TextStyle(fontSize: 17),
    decoration: InputDecoration(
      hintText: hint,
      contentPadding: const EdgeInsets.all(16),
      suffixIcon: password && !confirm
          ? IconButton(
              tooltip: _showPassword ? 'Şifreyi gizle' : 'Şifreyi göster',
              onPressed: model.busy
                  ? null
                  : () => setState(() => _showPassword = !_showPassword),
              icon: Icon(
                _showPassword ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
                color: SwiftPalette(context).accent,
              ),
            )
          : null,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final palette = SwiftPalette(context);
    return ListenableBuilder(
      listenable: Listenable.merge([
        model,
        if (widget.households != null) widget.households!,
        if (widget.inbox != null) widget.inbox!,
      ]),
      builder: (context, _) {
        final account = model.account;
        return Scaffold(
          backgroundColor: palette.grouped,
          body: SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                  children: [
                    const PageIntro(
                      title: 'Hesabım',
                      subtitle: 'Profilin, tercihlerin ve kişisel alanın.',
                    ),
                    if (widget.inbox?.link != null)
                      GroupedSection(
                        title: 'Bekleyen ev daveti',
                        children: [
                          _text(
                            account?.verified == true
                                ? 'Bir ev daveti aldın. Görüntülemek otomatik katılım sağlamaz.'
                                : 'Davetin bekliyor. Giriş yapıp e-postanı doğruladıktan sonra görüntüleyebilirsin.',
                          ),
                          if (account?.verified == true &&
                              widget.households?.models != null)
                            _action('Bekleyen daveti görüntüle', _openHome),
                          _action(
                            'Bekleyen daveti temizle',
                            () => widget.inbox?.clear(),
                          ),
                        ],
                      ),
                    if (!model.available)
                      GroupedSection(
                        children: [
                          _text(
                            'Hesap hizmeti şu an kullanılamıyor. Yeniden denemek için uygulamayı tekrar aç. Kişisel listelerin bu cihazda korunuyor.',
                          ),
                        ],
                      )
                    else if (account == null)
                      AutofillGroup(
                        child: GroupedSection(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: SizedBox(
                                width: double.infinity,
                                child: CupertinoSlidingSegmentedControl<bool>(
                                  groupValue: _registering,
                                  children: const {
                                    false: Text('Giriş yap'),
                                    true: Text('Kayıt ol'),
                                  },
                                  onValueChanged: (value) {
                                    if (model.busy) return;
                                    if (value != null) {
                                      setState(() {
                                        _registering = value;
                                        _clearPasswords();
                                        model.clearMessage();
                                      });
                                    }
                                  },
                                ),
                              ),
                            ),
                            _field(_email, 'E-posta'),
                            if (!_registering &&
                                _emailFocus.hasFocus &&
                                model.recentEmails.isNotEmpty) ...[
                              _text('Bu cihazda kullanılan hesaplar'),
                              for (final email in model.recentEmails)
                                Row(
                                  children: [
                                    Expanded(
                                      child: CupertinoButton(
                                        alignment: Alignment.centerLeft,
                                        onPressed: model.busy
                                            ? null
                                            : () {
                                                _email.text = email;
                                                _clearPasswords();
                                                _passwordFocus.requestFocus();
                                              },
                                        child: Text(
                                          email,
                                          style: const TextStyle(fontSize: 15),
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip:
                                          '$email adresini giriş geçmişinden kaldır',
                                      onPressed: model.busy
                                          ? null
                                          : () => model.forgetEmail(email),
                                      icon: const Icon(
                                        CupertinoIcons.xmark_circle,
                                        size: 22,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                            _field(_password, 'Şifre', password: true),
                            if (_registering) ...[
                              _field(
                                _confirmation,
                                'Şifre tekrar',
                                password: true,
                                confirm: true,
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  'En az 6 karakter kullan.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: palette.secondary,
                                  ),
                                ),
                              ),
                            ],
                            _action(
                              _registering ? 'Hesap oluştur' : 'Giriş yap',
                              _authenticate,
                            ),
                            if (!_registering)
                              _action(
                                'Şifremi unuttum',
                                () => model.resetPassword(_email.text),
                              ),
                          ],
                        ),
                      )
                    else ...[
                      GroupedSection(
                        title: 'Profil',
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                            child: Row(
                              children: [
                                Icon(
                                  CupertinoIcons.person_crop_circle,
                                  size: 32,
                                  color: palette.accent,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    account.displayName ?? 'Ad soyad ekle',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Tooltip(
                                  message: 'Ad soyadı düzenle',
                                  child: SizedBox(
                                    width: 104,
                                    child: TextButton(
                                      onPressed: model.busy ? null : _editName,
                                      style: TextButton.styleFrom(
                                        minimumSize: const Size(44, 44),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(CupertinoIcons.pencil, size: 16),
                                          SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              'Düzenle',
                                              style: TextStyle(fontSize: 13),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _text(account.email),
                          _text(
                            account.verified
                                ? 'E-posta doğrulandı'
                                : 'E-posta doğrulanmadı',
                            icon: account.verified
                                ? CupertinoIcons.checkmark_seal
                                : CupertinoIcons.envelope_badge,
                          ),
                          if (!account.verified) ...[
                            _text(
                              'Ev işlemlerini kullanabilmek için e-postanı doğrulaman gerekiyor.',
                            ),
                            _action(
                              'Doğrulama e-postasını yeniden gönder',
                              () => model.resendVerification(),
                            ),
                            _action(
                              'Doğruladım, kontrol et',
                              () => model.refresh(),
                            ),
                          ],
                        ],
                      ),
                      if (account.verified && widget.notifications != null)
                        GroupedSection(
                          title: 'Tercihler',
                          children: [
                            NotificationEntry(
                              workspace: widget.notifications!,
                              reminders: widget.reminders,
                              onOpen:
                                  widget.onNotificationOpen ?? (_, _) async {},
                            ),
                          ],
                        ),
                      GroupedSection(
                        title: 'Ev ve geçmiş',
                        children: [
                          if (account.verified &&
                              widget.households?.models != null)
                            NavigationTile(
                              title: 'Evim',
                              subtitle: 'Üyeler, davetler ve ev ayarları.',
                              icon: CupertinoIcons.house,
                              onTap: _openHome,
                            )
                          else
                            _text(
                              account.verified ? 'Ev bağlantısı hazırlanıyor.' : 'Ev oluşturmak veya davetle katılmak için e-postanı doğrula.',
                            ),
                          if (account.verified &&
                              widget.households?.models?.archives != null)
                            NavigationTile(
                              title: 'Ev arşivleri',
                              subtitle: 'Kapattığın evlerin geçmiş kayıtları.',
                              icon: CupertinoIcons.archivebox,
                              onTap: _openArchives,
                            ),
                        ],
                      ),
                    ],
                    GroupedSection(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            account == null
                                ? 'Girişsiz görevlerin ve alışveriş listen bu cihazda saklanır. Giriş yaptığında bu kayıtlar hesabına otomatik aktarılmaz.'
                                : 'Bu hesaba ait kişisel listeler bu cihazda ayrı saklanır. Bulut eşitleme henüz kullanıma açık değil. Girişsiz kayıtların ayrı kalır.',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: palette.secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (account != null)
                      GroupedSection(
                        children: [
                          _action('Çıkış yap', _signOut, destructive: true),
                        ],
                      ),
                    if (model.busy)
                      const Center(child: CupertinoActivityIndicator()),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _verificationTimer?.cancel();
    model.removeListener(_changed);
    _emailFocus.removeListener(_focusChanged);
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }
}
