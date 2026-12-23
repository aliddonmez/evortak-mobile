import 'package:flutter/material.dart';

import '../application/task_reminder_view_model.dart';

// P-EV-28.2: no permission or task rules in the view.
class TaskReminderSettings extends StatelessWidget {
  const TaskReminderSettings({super.key, required this.model});
  final TaskReminderViewModel model;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: const Text('Görev hatırlatmaları'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kapat'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Bu hesap için bu cihazda hatırlat'),
              value: model.enabled,
              onChanged: model.ready && !model.busy ? model.setEnabled : null,
            ),
            if (model.busy) const LinearProgressIndicator(),
            Text(
              !model.ready
                  ? 'Hatırlatma hizmeti hazırlanıyor.'
                  : model.permission == 'denied'
                  ? 'iOS bildirim izni kapalı. Görevlerini kullanmaya devam edebilirsin.'
                  : !model.enabled
                  ? 'Hatırlatmalar kapalı.'
                  : model.permission != 'allowed'
                  ? 'Bildirim izni henüz verilmedi.'
                  : '${model.scheduled} hatırlatma planlandı.',
            ),
            const SizedBox(height: 16),
            const Text(
              'İleri tarihli kişisel görevlerin ve sana atanmış/üstlendiğin ev görevleri hatırlatılır. Ödeyeni olduğun ödenmemiş faturalar da vadeden bir gün önce ve vade günü Türkiye saatiyle 10.00’da hatırlatılır. En yakın 60 hatırlatma planlanır.',
            ),
            const SizedBox(height: 12),
            const Text(
              'Bu tercih yalnız bu cihazdaki hesabın içindir. Başka cihazdaki değişiklikler uygulama yeniden eşitlenince işlenir. iOS Odak ve bildirim ayarları görünme zamanını etkileyebilir.',
            ),
            if (model.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  model.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            TextButton(
              onPressed: model.busy ? null : model.refresh,
              child: const Text('Durumu yenile'),
            ),
            TextButton(
              onPressed: model.openSettings,
              child: const Text('iOS bildirim ayarlarını aç'),
            ),
          ],
        ),
      ),
    ),
  );
}
