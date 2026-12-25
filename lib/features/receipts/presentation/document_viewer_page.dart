import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../application/receipt_view_model.dart';

// P-EV-47.2 / AC-47.4..6 — local bytes, scoped lifetime, no public URL or share.
class DocumentViewerPage extends StatefulWidget {
  const DocumentViewerPage({super.key, required this.model});
  final ReceiptViewModel model;
  @override
  State<DocumentViewerPage> createState() => _DocumentViewerPageState();
}

class _DocumentViewerPageState extends State<DocumentViewerPage> {
  final transform = TransformationController();
  Offset tap = Offset.zero;
  ImageProvider? renderedProvider;
  void reset() => transform.value = Matrix4.identity();
  void doubleTap() {
    transform.value = transform.value.getMaxScaleOnAxis() > 1.1
        ? Matrix4.identity()
        : (Matrix4.diagonal3Values(3, 3, 1)
            ..setTranslationRaw(-tap.dx * 2, -tap.dy * 2, 0));
  }

  @override
  void dispose() {
    transform.dispose();
    renderedProvider?.evict();
    renderedProvider = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.model,
    builder: (context, _) {
      final bytes = widget.model.image,
          pdf = widget.model.receipt?.contentType == 'application/pdf';
      final allowed = widget.model.active && bytes != null;
      if (!allowed) {
        renderedProvider?.evict();
        renderedProvider = null;
      } else if (!pdf) {
        renderedProvider = ResizeImage(
          MemoryImage(bytes),
          width: 1600,
          height: 3000,
          policy: ResizeImagePolicy.fit,
        );
      }
      return Scaffold(
        appBar: AppBar(
          title: const Text('Masraf belgesi'),
          actions: [
            if (allowed && !pdf)
              IconButton(
                tooltip: 'Görseli sığdır',
                onPressed: reset,
                icon: const Icon(Icons.fit_screen_rounded),
              ),
          ],
        ),
        body: SafeArea(
          child: !allowed
              ? const Center(
                  child: Text('Belge erişimi değişti. Bu görünümü kapat.'),
                )
              : Column(
                  children: [
                    Expanded(
                      child: pdf
                          ? defaultTargetPlatform == TargetPlatform.iOS
                                ? UiKitView(
                                    key: ValueKey(
                                      widget.model.receipt!.uploadID,
                                    ),
                                    viewType: 'evortak/pdf-document',
                                    creationParams: bytes,
                                    creationParamsCodec:
                                        const StandardMessageCodec(),
                                    gestureRecognizers: {
                                      Factory<EagerGestureRecognizer>(
                                        () => EagerGestureRecognizer(),
                                      ),
                                    },
                                  )
                                : const Center(
                                    child: Text(
                                      'PDF görüntüleme iOS sürümünde kullanılabilir.',
                                    ),
                                  )
                          : GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onDoubleTapDown: (d) => tap = d.localPosition,
                              onDoubleTap: doubleTap,
                              child: ClipRect(
                                child: InteractiveViewer(
                                  key: const ValueKey('document-image-zoom'),
                                  transformationController: transform,
                                  minScale: 1,
                                  maxScale: 6,
                                  child: SizedBox.expand(
                                    child: Image(
                                      image: renderedProvider!,
                                      fit: BoxFit.contain,
                                      semanticLabel: 'Masraf belgesi',
                                      errorBuilder: (_, _, _) => const Center(
                                        child: Text(
                                          'Görsel açılamadı. Dosya bozuk olabilir.',
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        pdf ? 'Sayfaları kaydır · İki parmakla yakınlaştır' : 'İki parmakla yakınlaştır · Çift dokunarak büyüt veya küçült',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
        ),
      );
    },
  );
}
