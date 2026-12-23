import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/swift_style.dart';
import '../application/notification_view_model.dart';
import '../domain/notification_models.dart';

// P-EV-36.4: inbox actions are metadata only; resource actions stay in their module.
class NotificationPage extends StatelessWidget {
  const NotificationPage({
    super.key,
    required this.model,
    required this.onOpen,
    this.onLocalSettings,
  });
  final NotificationViewModel model;
  final Future<void> Function(BuildContext, InboxNotification) onOpen;
  final VoidCallback? onLocalSettings;
  Future<void> hide(BuildContext context, InboxNotification n) async {
    if (n.hiddenAt != null) {
      await model.hide(n, false);
      return;
    }
    final yes = await showCupertinoDialog<bool>(
      context: context,
      builder: (c) => CupertinoAlertDialog(
        title: const Text('Bildirimi gizle?'),
        content: const Text(
          'Kaynak kayıt değişmez. Gizlenenler bölümünden geri gösterebilirsin.',
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Vazgeç'),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Gizle'),
          ),
        ],
      ),
    );
    if (yes == true && model.active) await model.hide(n, true);
  }

  String date(DateTime? d) {
    if (d == null) return 'Sunucu onayı bekleniyor';
    final x = d.toLocal();
    return '${x.day}.${x.month}.${x.year} ${x.hour.toString().padLeft(2, '0')}:${x.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      if (!model.active) {
        return Scaffold(
          appBar: AppBar(title: const Text('Bildirimler')),
          body: const Center(
            child: Text('Hesap değişti. Bu alanı yeniden aç.'),
          ),
        );
      }
      return Scaffold(
        appBar: AppBar(
          title: const Text('Bildirimler'),
          actions: [
            IconButton(
              tooltip: 'Yenile',
              onPressed: model.busy ? null : model.refresh,
              icon: const Icon(CupertinoIcons.refresh),
            ),
          ],
        ),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: model.refresh,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Uygulama içi merkez',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Buradaki olaylar bilgilendirme içindir. Bildirimi açmak ödeme onayı vermez. Uzaktan push gönderilmez.',
                ),
                const SizedBox(height: 12),
                GroupedSection(
                  title: 'Hesaba bağlı tercihler',
                  children: [
                    for (final pair in const [
                      ('inAppEnabled', 'Uygulama içi kayıtları göster'),
                      ('taskChanges', 'Görev hareketleri'),
                      ('payments', 'Ödeme hareketleri'),
                      ('invitations', 'Ev yönetimi hareketleri'),
                    ])
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(child: Text(pair.$2)),
                            Switch.adaptive(
                              value: model.preferences.value(pair.$1),
                              onChanged: model.preferencesReady && !model.busy
                                  ? (value) => model.preference(pair.$1, value)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Bu tercihler hesabınla saklanır. Kapalı kategorilerin olayları korunur; yeniden açınca görünür. Cihaz alarmını veya iOS iznini değiştirmez.',
                      ),
                    ),
                    if (onLocalSettings != null)
                      TextButton(
                        onPressed: onLocalSettings,
                        child: const Text(
                          'Bu cihazdaki görev / fatura alarmları',
                        ),
                      ),
                  ],
                ),
                if (model.preferencesError != null)
                  Text(
                    model.preferencesError!,
                    style: TextStyle(color: CupertinoColors.systemRed),
                  ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Gizlenenleri göster'),
                  value: model.showHidden,
                  onChanged: model.filterHidden,
                ),
                Text('Yüklenenlerde ${model.unread} okunmamış bildirim'),
                if (model.busy || model.loadingMore)
                  const LinearProgressIndicator(),
                if (model.fromCache || model.pending)
                  const Text(
                    'Cihazdaki kopya veya sunucu onayı bekleyen değişiklik gösteriliyor. Kaynak açmak için bağlantını yenile.',
                  ),
                if (model.error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      model.error!,
                      style: TextStyle(color: CupertinoColors.systemRed),
                    ),
                  ),
                if (!model.ready && model.error == null)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: CircularProgressIndicator(
                        semanticsLabel: 'Bildirimler yükleniyor',
                      ),
                    ),
                  ),
                if (model.ready &&
                    model.preferencesReady &&
                    model.visible.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Bu görünümde bildirim yok. Tercihlerini veya gizlenenler filtresini kontrol edebilirsin.',
                    ),
                  ),
                for (final n in model.visible)
                  GroupedSection(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              n.homeId == model.homeId
                                  ? n.message
                                  : 'Önceki ev bildirimi — bu eve erişim yok.',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: n.readAt == null
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(date(n.createdAt)),
                            Text(n.readAt == null ? 'Okunmadı' : 'Okundu'),
                            Wrap(
                              spacing: 8,
                              children: [
                                if (n.readAt == null)
                                  TextButton(
                                    onPressed: model.busy
                                        ? null
                                        : () => model.read(n),
                                    child: const Text('Okundu işaretle'),
                                  ),
                                TextButton(
                                  onPressed: model.busy
                                      ? null
                                      : () => hide(context, n),
                                  child: Text(
                                    n.hiddenAt == null
                                        ? 'Gizle'
                                        : 'Geri göster',
                                  ),
                                ),
                                TextButton(
                                  onPressed: model.busy || !model.canOpen(n)
                                      ? null
                                      : () async {
                                          if (await model.open(n) &&
                                              model.active &&
                                              context.mounted) {
                                            await model.read(n);
                                            if (context.mounted &&
                                                model.canOpen(n)) {
                                              await onOpen(context, n);
                                            }
                                          }
                                        },
                                  child: const Text('İlgili kaydı aç'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                if (model.hasMore)
                  TextButton(
                    onPressed: model.loadingMore ? null : model.more,
                    child: const Text('Daha eski bildirimler'),
                  ),
                const Text(
                  'İlk 50 olay canlı izlenir; eski kayıtlar sayfa sayfa yüklenir. Güncel işlem durumu ilgili kayıtta gösterilir.',
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

// P-EV-36.4: guard remains mounted over every destination while its scope changes.
class NotificationTargetGuard extends StatelessWidget {
  const NotificationTargetGuard({
    super.key,
    required this.scope,
    required this.current,
    required this.child,
  });
  final Listenable scope;
  final bool Function() current;
  final Widget child;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: scope,
    builder: (context, _) => current()
        ? child
        : Scaffold(
            appBar: AppBar(title: const Text('Erişim değişti')),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Bu kaydın güncel ev alanına erişimin yok. Geri dön.',
                ),
              ),
            ),
          ),
  );
}
