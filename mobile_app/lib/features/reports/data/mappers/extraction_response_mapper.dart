import 'package:darwin_mobile_app/features/reports/data/models/extraction_response_model.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/selected_pdf_file.dart';
import 'package:path/path.dart' as path;

ImportedLabReportDraft mapExtractionResponseToImportedLabReportDraft({
  required ExtractionResponseModel response,
  required SelectedPdfFile selectedFile,
  required DateTime importedAt,
}) {
  return ImportedLabReportDraft(
    reportUuid: response.report.reportId,
    labName: _deriveReportLabel(response.report.upload.filename),
    reportDate: importedAt,
    sourceFilePath: selectedFile.path,
    biomarkers: response.biomarkers
        .map(
          (ExtractedBiomarkerModel biomarker) => ImportedBiomarkerResultDraft(
            biomarkerKey: biomarker.key,
            displayName: biomarker.name,
            valueNumeric: _parseNumericValue(biomarker.value),
            valueText: biomarker.value,
            unit: biomarker.unit,
            rawStatus: biomarker.status,
            reportReferenceRange: ImportedReferenceRangeDraft(
              rawText: biomarker.referenceRange.rawText,
              lowerBound: biomarker.referenceRange.lowerBound,
              upperBound: biomarker.referenceRange.upperBound,
              unit: biomarker.unit,
            ),
          ),
        )
        .toList(growable: false),
  );
}

String _deriveReportLabel(String filename) {
  final String stem = path.basenameWithoutExtension(filename).trim();
  if (stem.isEmpty) {
    return 'Imported report';
  }

  return stem
      .split(RegExp(r'[_-]+'))
      .where((String segment) => segment.isNotEmpty)
      .map(_capitalize)
      .join(' ');
}

String _capitalize(String value) {
  if (value.isEmpty) {
    return value;
  }

  return '${value[0].toUpperCase()}${value.substring(1)}';
}

double? _parseNumericValue(String? value) {
  if (value == null) {
    return null;
  }

  final String normalized = value.replaceAll(',', '').trim();
  if (normalized.isEmpty) {
    return null;
  }

  return double.tryParse(normalized);
}
