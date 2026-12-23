import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/swift_style.dart';
import '../../household/application/household_view_model.dart';
import '../application/admin_transfer_view_model.dart';
import '../domain/admin_transfer_repository.dart';

// P-EV-38.4: one purpose, role-specific controls, explicit decisions.
class AdminTransferPage extends StatefulWidget {
  const AdminTransferPage({
    super.key,
    required this.home,
    required this.homeId,
    required this.repository,
    this.requestId,
  });
  final HouseholdViewModel home;
  final String homeId;
  final String? requestId;
  final AdminTransferRepository repository;
  @override
  State<AdminTransferPage> createState() => _AdminTransferPageState();
}

class _AdminTransferPageState extends State<AdminTransferPage> {
  late final AdminTransferViewModel model;
  String? target;
  @override
  void initState() {
    super.initState();
    model = AdminTransferViewModel(
      widget.repository,
      widget.home,
      widget.homeId,
      focusId: widget.requestId,
    )..start();
  }

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  Future<void> confirm(
    String title,
    String body,
    Future<bool> Function() action,
  ) async {
    final yes = await showCupertinoDialog<bool>(
      context: context,
      builder: (c) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Vazgeç'),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Onayla'),
          ),
        ],
      ),
    );
    if (yes == true && mounted && model.current) await action();
  }

  Widget action(String label, VoidCallback? callback) => TextButton(
    onPressed: callback,
    style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
    child: Text(label),
  );
  String date(DateTime? value) {
    if (value == null) return 'Sunucu onayı bekleniyor';
    final d = value.toLocal();
    return '${d.day}.${d.month}.${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  String label(String status) => switch (status) {
    'accepted' => 'Kabul edildi',
    'rejected' => 'Reddedildi',
    'cancelled' => 'İptal edildi',
    _ => 'Bekliyor',
  };
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final p = model.pending;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Yönetici devri'),
          actions: [
            IconButton(
              tooltip: 'Yenile',
              onPressed: model.busy ? null : model.refresh,
              icon: const Icon(CupertinoIcons.refresh),
            ),
          ],
        ),
        body: SafeArea(
          child: !model.current
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('Bu ev alanına erişimin değişti. Geri dön.'),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: model.refresh,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        'Mevcut yönetici: ${model.name(widget.home.household!.ownerId)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Hedef kişi kabul edene kadar roller değişmez. Kabul sonrası eski yönetici üye kalır; borçlar ve finans kayıtları değişmez. Eski yönetimden kalan davetler geçersiz olur.',
                      ),
                      if (model.busy || model.pendingWrites)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: LinearProgressIndicator(),
                        ),
                      if (model.fromCache || model.pendingWrites)
                        const Text(
                          'Cihaz kopyası veya onay bekleyen bilgi gösteriliyor. Karar vermek için sunucudan yenile.',
                        ),
                      if (model.error != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            model.error!,
                            style: const TextStyle(
                              color: CupertinoColors.systemRed,
                            ),
                          ),
                        ),
                      if (model.message != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(model.message!),
                        ),
                      if (model.focused != null && model.focused!.id != p?.id)
                        GroupedSection(
                          title: 'Bildirimdeki talep',
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${model.name(model.focused!.from)} → ${model.name(model.focused!.to)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${label(model.focused!.status)} · ${date(model.focused!.decidedAt ?? model.focused!.createdAt)}',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      if (p != null)
                        GroupedSection(
                          title: 'Bekleyen teklif',
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${model.name(p.from)} → ${model.name(p.to)}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(date(p.createdAt)),
                                  if (model.staleTarget(p))
                                    const Text(
                                      'Hedefin üyeliği sona ermiş veya yenilenmiş. Bu teklif kabul edilemez; yönetici iptal edebilir.',
                                    ),
                                  if (p.to != widget.home.userId &&
                                      !widget.home.isOwner)
                                    const Text(
                                      'Kararı yalnız hedef kişi verebilir.',
                                    ),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      if (p.to == widget.home.userId) ...[
                                        action(
                                          'Kabul et',
                                          model.canDecide(p)
                                              ? () => confirm(
                                                  'Yönetimi devral?',
                                                  'Ev yöneticisi sen olacaksın. Eski yönetici üye olarak kalır.',
                                                  () => model.decide(
                                                    p,
                                                    'accepted',
                                                  ),
                                                )
                                              : null,
                                        ),
                                        action(
                                          'Reddet',
                                          model.canDecide(p)
                                              ? () => confirm(
                                                  'Teklifi reddet?',
                                                  'Roller değişmeyecek.',
                                                  () => model.decide(
                                                    p,
                                                    'rejected',
                                                  ),
                                                )
                                              : null,
                                        ),
                                      ],
                                      if (widget.home.isOwner &&
                                          p.from == widget.home.userId)
                                        action(
                                          'Teklifi iptal et',
                                          model.canCancel(p)
                                              ? () => confirm(
                                                  'Teklifi iptal et?',
                                                  'Hedef kişi artık bu teklifi kabul edemeyecek.',
                                                  () => model.decide(
                                                    p,
                                                    'cancelled',
                                                  ),
                                                )
                                              : null,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      if (model.loaded && p == null && widget.home.isOwner)
                        GroupedSection(
                          title: 'Yeni yönetici',
                          children: [
                            if (model.targets.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text(
                                  'Devir için evde başka bir aktif üye olmalı.',
                                ),
                              ),
                            for (final id in model.targets)
                              CupertinoButton(
                                onPressed: model.canOffer
                                    ? () => setState(() => target = id)
                                    : null,
                                child: Row(
                                  children: [
                                    Expanded(child: Text(model.name(id))),
                                    if (target == id)
                                      const Icon(
                                        CupertinoIcons.check_mark,
                                        size: 20,
                                      ),
                                  ],
                                ),
                              ),
                            action(
                              'Teklif gönder',
                              model.canOffer &&
                                      target != null &&
                                      model.targets.contains(target)
                                  ? () => confirm(
                                      'Devir teklifi gönder?',
                                      '${model.name(target!)} kabul edene kadar yönetici sen kalacaksın.',
                                      () => model.offer(target!),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      if (model.loaded && p == null && !widget.home.isOwner)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Text(
                            'Bekleyen yönetici devri teklifi yok. Teklifi yalnız mevcut yönetici gönderebilir.',
                          ),
                        ),
                      if (!model.loaded && !model.busy && model.error == null)
                        const Text('Devir bilgileri hazırlanıyor.'),
                      if (model.items.any((r) => !r.pending))
                        GroupedSection(
                          title: 'Son talepler (en fazla 50)',
                          children: [
                            for (final r in model.items.where(
                              (r) => !r.pending,
                            ))
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${model.name(r.from)} → ${model.name(r.to)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${label(r.status)} · ${date(r.decidedAt)}',
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
        ),
      );
    },
  );
}
