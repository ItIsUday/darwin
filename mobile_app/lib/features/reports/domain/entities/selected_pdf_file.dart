import 'dart:typed_data';

class SelectedPdfFile {
  const SelectedPdfFile({
    required this.filename,
    required this.bytes,
    this.path,
  });

  final String filename;
  final Uint8List bytes;
  final String? path;
}
