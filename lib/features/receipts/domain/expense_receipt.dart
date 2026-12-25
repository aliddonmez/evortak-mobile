import 'dart:typed_data';

// P-EV-45.1/2 — one truthful attachment; money and source expense stay separate.
class ReceiptFailure implements Exception {
  const ReceiptFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

class ExpenseDocument {
  ExpenseDocument(Uint8List input) : bytes = Uint8List.fromList(input) {
    if (bytes.isEmpty || bytes.length > maxBytes) {
      throw const ReceiptFailure(
        'Belge en fazla 1 MB olabilir. Daha küçük bir dosya seç.',
      );
    }
    if (bytes.length >= 8 &&
        bytes[0] == 137 &&
        bytes[1] == 80 &&
        bytes[2] == 78 &&
        bytes[3] == 71 &&
        bytes[4] == 13 &&
        bytes[5] == 10 &&
        bytes[6] == 26 &&
        bytes[7] == 10) {
      contentType = 'image/png';
    } else if (bytes.length >= 3 &&
        bytes[0] == 255 &&
        bytes[1] == 216 &&
        bytes[2] == 255) {
      contentType = 'image/jpeg';
    } else if (bytes.length >= 5 &&
        bytes[0] == 37 &&
        bytes[1] == 80 &&
        bytes[2] == 68 &&
        bytes[3] == 70 &&
        bytes[4] == 45) {
      contentType = 'application/pdf';
    } else {
      throw const ReceiptFailure(
        'Yalnız JPEG, PNG veya PDF belge seçebilirsin.',
      );
    }
  }
  static const maxBytes = 1024 * 1024;
  final Uint8List bytes;
  late final String contentType;
}

// Retain existing repository/test API names and stored paths during additive MIME support.
typedef ReceiptImage = ExpenseDocument;

enum DocumentSelectionSource { gallery, files }

abstract interface class DocumentPickerSource {
  Future<ExpenseDocument?> pickDocument(DocumentSelectionSource source);
}

enum ReceiptStatus { pending, ready, deleting }

class ExpenseReceipt {
  const ExpenseReceipt({
    required this.homeID,
    required this.expenseID,
    required this.creatorUID,
    required this.uploadID,
    required this.path,
    required this.contentType,
    required this.size,
    required this.status,
  });
  final String homeID, expenseID, creatorUID, uploadID, path, contentType;
  final int size;
  final ReceiptStatus status;
  static String objectPath(String home, String expense, String upload) =>
      'receipts/$home/$expense/$upload/image';
  static ExpenseReceipt decode(
    Map<String, dynamic> d,
    String home,
    String expense,
  ) {
    final upload = d['uploadID'];
    if (d.length != 11 ||
        d['schemaVersion'] != 1 ||
        d['homeID'] != home ||
        d['expenseID'] != expense ||
        d['creatorUID'] is! String ||
        (d['creatorUID'] as String).isEmpty ||
        upload is! String ||
        !RegExp(r'^[a-f0-9-]{36}$').hasMatch(upload) ||
        d['path'] != objectPath(home, expense, upload) ||
        ![
          'image/png',
          'image/jpeg',
          'application/pdf',
        ].contains(d['contentType']) ||
        d['size'] is! int ||
        d['size'] < 1 ||
        d['size'] > ReceiptImage.maxBytes ||
        d['createdAt'] is! DateTime ||
        d['updatedAt'] is! DateTime ||
        !ReceiptStatus.values.any((s) => s.name == d['status'])) {
      throw const ReceiptFailure(
        'Belge kaydı okunamadı. Kayıt değiştirilmedi.',
      );
    }
    return ExpenseReceipt(
      homeID: home,
      expenseID: expense,
      creatorUID: d['creatorUID'],
      uploadID: upload,
      path: d['path'],
      contentType: d['contentType'],
      size: d['size'],
      status: ReceiptStatus.values.byName(d['status']),
    );
  }
}

abstract interface class ReceiptRepository {
  String get userID;
  bool get readOnly;
  Stream<bool> get accessChanges;
  Future<ExpenseReceipt?> load();
  Future<void> attach(ReceiptImage image);
  Future<void> recover(ExpenseReceipt receipt);
  Future<void> remove(ExpenseReceipt receipt);
  Future<Uint8List> download(ExpenseReceipt receipt);
  void close();
}

abstract interface class ReceiptSource {
  ReceiptRepository receiptRepository(String expenseID);
  Future<ReceiptImage?> pickReceipt();
}

abstract interface class ArchiveReceiptSource {
  ReceiptRepository archiveReceiptRepository(String homeID, String expenseID);
}

// P-EV-46.3: sparse home metadata; never a file download or finance projection.
abstract interface class ReceiptBadgeSource {
  Stream<Set<String>> watchReceiptExpenseIDs();
}
