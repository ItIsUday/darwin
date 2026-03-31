import 'package:darwin_mobile_app/features/reports/domain/entities/selected_pdf_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

abstract class ReportPdfPicker {
  Future<SelectedPdfFile?> pickPdf();
}

class LocalReportPdfPicker implements ReportPdfPicker {
  const LocalReportPdfPicker();

  @override
  Future<SelectedPdfFile?> pickPdf() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const <String>['pdf'],
      allowMultiple: false,
      withData: true,
    );
    if (result == null || result.files.isEmpty) {
      return null;
    }

    final PlatformFile file = result.files.single;
    if (file.bytes == null) {
      throw StateError('The selected PDF could not be read into memory.');
    }

    return SelectedPdfFile(
      filename: file.name,
      bytes: file.bytes!,
      path: resolveSelectedPdfPath(file, isWeb: kIsWeb),
    );
  }
}

String? resolveSelectedPdfPath(
  PlatformFile file, {
  required bool isWeb,
}) {
  if (isWeb) {
    return null;
  }

  return file.path;
}
