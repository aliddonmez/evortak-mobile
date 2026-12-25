import 'dart:typed_data';

// Minimal valid, original one-page PDF for byte/MIME/platform-channel fixtures.
Uint8List documentPDF() {
  const stream = 'BT /F1 16 Tf 20 250 Td (EvOrtak document test) Tj ET';
  final objects = [
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Count 1 /Kids [3 0 R] >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 320 500] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
    '<< /Length ${stream.length} >>\nstream\n$stream\nendstream',
  ];
  var text = '%PDF-1.4\n';
  final offsets = <int>[];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(text.length);
    text += '${i + 1} 0 obj\n${objects[i]}\nendobj\n';
  }
  final xref = text.length;
  text += 'xref\n0 6\n0000000000 65535 f \n';
  for (final offset in offsets) {
    text += '${offset.toString().padLeft(10, '0')} 00000 n \n';
  }
  text += 'trailer\n<< /Size 6 /Root 1 0 R >>\nstartxref\n$xref\n%%EOF\n';
  return Uint8List.fromList(text.codeUnits);
}
