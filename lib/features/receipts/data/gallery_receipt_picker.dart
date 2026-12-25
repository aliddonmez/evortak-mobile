import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../domain/expense_receipt.dart';

// P-EV-47.1: selected bytes only; original file/path/name are never uploaded as fields.
class GalleryReceiptPicker {
  static const pdfChannel = MethodChannel('evortak/documents');
  Future<ExpenseDocument?> pick() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 3000,
      imageQuality: 75,
      requestFullMetadata: false,
    );
    return file == null ? null : validate(file);
  }

  Future<ExpenseDocument?> pickFile() async {
    final file = await openFile(
      acceptedTypeGroups: [
        const XTypeGroup(
          label: 'Fiş, fatura veya belge',
          extensions: ['jpg', 'jpeg', 'png', 'pdf'],
          uniformTypeIdentifiers: [
            'public.jpeg',
            'public.png',
            'com.adobe.pdf',
          ],
        ),
      ],
    );
    return file == null ? null : validate(file);
  }

  Future<ExpenseDocument> validate(XFile file) async {
    if (await file.length() > ExpenseDocument.maxBytes) {
      throw const ReceiptFailure(
        'Belge en fazla 1 MB olabilir. Daha küçük bir dosya seç.',
      );
    }
    final document = ExpenseDocument(await file.readAsBytes());
    if (document.contentType == 'application/pdf') {
      if (defaultTargetPlatform != TargetPlatform.iOS) {
        throw const ReceiptFailure(
          'PDF desteği şu anda iOS sürümünde kullanılabilir.',
        );
      }
      try {
        final result = await pdfChannel.invokeMapMethod<String, dynamic>(
          'inspectPDF',
          document.bytes,
        );
        final pages = result?['pages'];
        if (pages is! int || pages < 1 || pages > 20) {
          throw const ReceiptFailure(
            'PDF açılamadı. En fazla 20 sayfalık, şifresiz bir PDF seç.',
          );
        }
      } on PlatformException {
        throw const ReceiptFailure(
          'PDF açılamadı. En fazla 20 sayfalık, şifresiz bir PDF seç.',
        );
      }
    } else {
      ui.Codec? codec;
      try {
        codec = await ui.instantiateImageCodec(
          document.bytes,
          targetWidth: 1600,
          targetHeight: 3000,
          allowUpscaling: false,
        );
        final frame = await codec.getNextFrame();
        frame.image.dispose();
      } catch (_) {
        throw const ReceiptFailure(
          'Görsel açılamadı. Başka bir JPEG veya PNG seç.',
        );
      } finally {
        codec?.dispose();
      }
    }
    return document;
  }
}
