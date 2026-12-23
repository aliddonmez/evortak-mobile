import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/swift_style.dart';
import '../application/invitation_view_model.dart';
import '../domain/household.dart';

// P-EV-15.4/5: copy and OS share are distinct explicit user actions.
class InvitationList extends StatelessWidget {
  const InvitationList({super.key, required this.model, required this.homeId});
  final InvitationViewModel model;
  final String homeId;

  Widget _button(
    String text,
    VoidCallback action, {
    bool destructive = false,
  }) => Align(
    alignment: Alignment.centerLeft,
    child: CupertinoButton(
      onPressed: model.busy ? null : action,
      child: Text(
        text,
        style: TextStyle(color: destructive ? CupertinoColors.systemRed : null),
      ),
    ),
  );

  Future<void> _revoke(BuildContext context, HouseholdInvitation invite) async {
    final confirmed = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Bu davet iptal edilsin mi?'),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Daveti iptal et'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Vazgeç'),
        ),
      ),
    );
    if (confirmed == true) await model.revoke(invite);
  }

  // P-EV-16.3: no history deletion without a separate user confirmation.
  Future<void> _removeHistory(
    BuildContext context,
    HouseholdInvitation invite,
  ) async {
    final confirmed = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Bu davet geçmişten kaldırılsın mı?'),
        message: const Text(
          'Ev üyelikleri değişmez. Bu bağlantı yeniden kullanılamaz.',
        ),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Geçmişten kaldır'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Vazgeç'),
        ),
      ),
    );
    if (confirmed == true) await model.removeHistory(invite);
  }

  @override
  Widget build(BuildContext context) {
    final palette = SwiftPalette(context);
    final locale = MaterialLocalizations.of(context);
    return GroupedSection(
      title: 'Ev davetleri',
      children: [
        _button('Yeni davet oluştur', () => model.create(homeId)),
        if (model.invitations.isEmpty && !model.busy)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Henüz bir davetin yok.'),
          ),
        for (final invite in model.invitations)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  invite.status == 'superseded'
                      ? 'Önceki yönetimden — geçersiz'
                      : invite.usable(model.now())
                      ? 'Tek kişilik davet'
                      : 'Davet artık kullanılamaz',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  'Son geçerlilik: ${locale.formatMediumDate(invite.expiresAt.toLocal())} ${locale.formatTimeOfDay(TimeOfDay.fromDateTime(invite.expiresAt.toLocal()))}',
                  style: TextStyle(color: palette.secondary),
                ),
                if (!invite.usable(model.now()))
                  _button(
                    'Geçmişten kaldır',
                    () => _removeHistory(context, invite),
                    destructive: true,
                  ),
                if (invite.usable(model.now())) ...[
                  _button('Bağlantıyı kopyala', () => model.copy(invite)),
                  Builder(
                    builder: (context) => _button('Bağlantıyı paylaş', () {
                      final box = context.findRenderObject()! as RenderBox;
                      final origin = box.localToGlobal(Offset.zero);
                      model.share(invite, (
                        x: origin.dx,
                        y: origin.dy,
                        width: box.size.width,
                        height: box.size.height,
                      ));
                    }),
                  ),
                  SelectableText(
                    invite.link,
                    style: TextStyle(fontSize: 12, color: palette.secondary),
                  ),
                  _button(
                    'Daveti iptal et',
                    () => _revoke(context, invite),
                    destructive: true,
                  ),
                ],
              ],
            ),
          ),
        _button('Davetleri yenile', () => model.load(homeId)),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Her davet en fazla 7 gün geçerli ve tek kullanımlıktır. Bağlantıyı yalnız eve katılmasını istediğin kişiyle paylaş.',
            style: TextStyle(color: palette.secondary, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
