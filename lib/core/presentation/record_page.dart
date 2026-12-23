import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../app/swift_style.dart';
import '../application/record_view_model.dart';

class RecordPage<T> extends StatelessWidget {
  const RecordPage({
    super.key,
    required this.model,
    required this.content,
    this.backgroundColor,
    this.appBar,
    this.recoveryAction,
    this.padding = const EdgeInsets.all(24),
  });
  final RecordViewModel<T> model;
  final List<Widget> Function() content;
  final Color? backgroundColor;
  final PreferredSizeWidget? appBar;
  final Widget? recoveryAction;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) => Scaffold(
      backgroundColor: backgroundColor ?? SwiftPalette(context).background,
      appBar: appBar,
      body: SafeArea(
        bottom: false,
        top: appBar == null,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              children: [
                if (model.showProgress)
                  const LinearProgressIndicator(minHeight: 2),
                RecordConnectionNotice(model: model),
                Expanded(
                  child: !model.loaded
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: model.showProgress
                                ? const CupertinoActivityIndicator()
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(model.error ?? 'Liste yüklenemedi.'),
                                      CupertinoButton(
                                        onPressed: model.load,
                                        child: const Text('Yeniden dene'),
                                      ),
                                      ?recoveryAction,
                                    ],
                                  ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: model.load,
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: padding,
                            children: [
                              if (model.error != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: Semantics(
                                    liveRegion: true,
                                    child: Text(
                                      model.error!,
                                      style: const TextStyle(
                                        color: CupertinoColors.systemRed,
                                      ),
                                    ),
                                  ),
                                ),
                              ...content(),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Future<bool> confirmDelete(BuildContext context, String name) async =>
    await showCupertinoModalPopup<bool>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Bu kayıt silinsin mi?'),
        message: Text(
          '“$name” silinecek. Yalnız seçili kayıt kaldırılır. İşlem geri alınamaz.',
        ),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Vazgeç'),
        ),
      ),
    ) ??
    false;

class ListSection extends StatelessWidget {
  const ListSection({
    super.key,
    required this.title,
    required this.empty,
    required this.children,
  });
  final String title;
  final String empty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.4,
          color: SwiftPalette(context).secondary,
        ),
      ),
      const SizedBox(height: 12),
      if (children.isEmpty)
        Text(
          empty,
          style: TextStyle(
            fontSize: 15,
            color: SwiftPalette(context).secondary,
          ),
        ),
      for (final child in children)
        Padding(padding: const EdgeInsets.only(bottom: 12), child: child),
      const SizedBox(height: 24),
    ],
  );
}

// P-EV-20.3: queued is visible and retryable, without reporting cancellation.
class RecordConnectionNotice<T> extends StatelessWidget {
  const RecordConnectionNotice({super.key, required this.model});
  final RecordViewModel<T> model;
  @override
  Widget build(BuildContext context) {
    if (!model.awaitingServer &&
        !model.recovering &&
        model.syncProblem == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Semantics(
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              model.syncProblem ??
                  model.syncMessage ??
                  'Bağlantı yeniden deneniyor.',
            ),
            if (model.canReconnect)
              CupertinoButton(
                onPressed: model.recovering ? null : model.retryConnection,
                child: Text(
                  model.recovering
                      ? 'Bağlantı deneniyor…'
                      : 'Bağlantıyı yeniden dene',
                ),
              ),
          ],
        ),
      ),
    );
  }
}
