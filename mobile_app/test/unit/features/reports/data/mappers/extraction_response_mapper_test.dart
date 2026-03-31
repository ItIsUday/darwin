import 'dart:typed_data';

import 'package:darwin_mobile_app/features/reports/data/mappers/extraction_response_mapper.dart';
import 'package:darwin_mobile_app/features/reports/data/models/extraction_response_model.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/selected_pdf_file.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps extraction payload into an imported report draft', () {
    final ImportedLabReportDraftLike result =
        _buildMappedDraftForExpectations();

    expect(result.reportUuid, 'report::abc123');
    expect(result.labName, 'Northline Diagnostics March');
    expect(result.reportDate, DateTime.utc(2026, 3, 29, 8, 0));
    expect(result.sourceFilePath, '/tmp/northline_diagnostics_march.pdf');
    expect(result.biomarkerKey, 'hemoglobin');
    expect(result.valueNumeric, 12.8);
    expect(result.rangeLower, 12.4);
    expect(result.rangeUpper, 16.2);
  });
}

class ImportedLabReportDraftLike {
  const ImportedLabReportDraftLike({
    required this.reportUuid,
    required this.labName,
    required this.reportDate,
    required this.sourceFilePath,
    required this.biomarkerKey,
    required this.valueNumeric,
    required this.rangeLower,
    required this.rangeUpper,
  });

  final String reportUuid;
  final String? labName;
  final DateTime reportDate;
  final String? sourceFilePath;
  final String biomarkerKey;
  final double? valueNumeric;
  final double? rangeLower;
  final double? rangeUpper;
}

ImportedLabReportDraftLike _buildMappedDraftForExpectations() {
  final response = ExtractionResponseModel(
    report: const ExtractionReportModel(
      reportId: 'report::abc123',
      parserVersion: 'phase-5',
      processingStatus: 'parsed_with_heuristic',
      upload: UploadMetadataModel(
        filename: 'northline_diagnostics_march.pdf',
        contentType: 'application/pdf',
        sizeBytes: 2048,
      ),
    ),
    biomarkers: const <ExtractedBiomarkerModel>[
      ExtractedBiomarkerModel(
        key: 'hemoglobin',
        name: 'Hemoglobin',
        value: '12.8',
        unit: 'g/dL',
        status: 'low',
        referenceRange: ExtractedReferenceRangeModel(
          rawText: '12.4 - 16.2',
          source: 'report',
          lowerBound: 12.4,
          upperBound: 16.2,
        ),
      ),
    ],
  );

  final draft = mapExtractionResponseToImportedLabReportDraft(
    response: response,
    selectedFile: SelectedPdfFile(
      filename: 'northline_diagnostics_march.pdf',
      bytes: Uint8List.fromList(const <int>[1, 2, 3]),
      path: '/tmp/northline_diagnostics_march.pdf',
    ),
    importedAt: DateTime.utc(2026, 3, 29, 8),
  );

  return ImportedLabReportDraftLike(
    reportUuid: draft.reportUuid,
    labName: draft.labName,
    reportDate: draft.reportDate,
    sourceFilePath: draft.sourceFilePath,
    biomarkerKey: draft.biomarkers.single.biomarkerKey,
    valueNumeric: draft.biomarkers.single.valueNumeric,
    rangeLower: draft.biomarkers.single.reportReferenceRange?.lowerBound,
    rangeUpper: draft.biomarkers.single.reportReferenceRange?.upperBound,
  );
}
