import 'dart:typed_data';

import 'package:darwin_mobile_app/features/reports/data/services/report_pdf_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('resolveSelectedPdfPath returns null on web without touching path', () {
    final PlatformFile file = PlatformFile(
      name: 'report.pdf',
      size: 3,
      bytes: Uint8List.fromList(const <int>[1, 2, 3]),
    );

    expect(resolveSelectedPdfPath(file, isWeb: true), isNull);
  });

  test('resolveSelectedPdfPath returns the local path off web', () {
    final PlatformFile file = PlatformFile(
      name: 'report.pdf',
      size: 3,
      bytes: Uint8List.fromList(const <int>[1, 2, 3]),
      path: '/tmp/report.pdf',
    );

    expect(
      resolveSelectedPdfPath(file, isWeb: false),
      '/tmp/report.pdf',
    );
  });
}
