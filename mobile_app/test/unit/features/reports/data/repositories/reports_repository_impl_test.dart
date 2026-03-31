import 'package:darwin_mobile_app/core/database/app_database.dart';
import 'package:darwin_mobile_app/core/services/standard_reference_range_lookup.dart';
import 'package:darwin_mobile_app/features/reports/data/datasources/reports_local_datasource.dart';
import 'package:darwin_mobile_app/features/reports/data/datasources/reports_remote_datasource.dart';
import 'package:darwin_mobile_app/features/reports/data/models/extraction_response_model.dart';
import 'package:darwin_mobile_app/features/reports/data/repositories/reports_repository_impl.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/reference_range.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/selected_pdf_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:typed_data';

class FakeReportsRemoteDataSource extends ReportsRemoteDataSource {
  FakeReportsRemoteDataSource({
    this.nextResponse,
  }) : super(baseUrl: 'http://127.0.0.1:8000/api/v1');

  ExtractionResponseModel? nextResponse;
  SelectedPdfFile? lastParsedFile;

  @override
  Future<ExtractionResponseModel> parsePdfReport(SelectedPdfFile file) async {
    lastParsedFile = file;
    return nextResponse!;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase appDatabase;
  late ReportsRepositoryImpl repository;
  late FakeReportsRemoteDataSource remoteDataSource;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() {
    appDatabase = AppDatabase(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    remoteDataSource = FakeReportsRemoteDataSource();
    repository = ReportsRepositoryImpl(
      localDataSource: ReportsLocalDataSource(appDatabase: appDatabase),
      remoteDataSource: remoteDataSource,
      standardReferenceRangeLookup: const StandardReferenceRangeLookup(),
    );
  });

  tearDown(() async {
    await appDatabase.close();
  });

  test('saves imported reports and falls back to the standard lookup range',
      () async {
    final int reportId = await repository.saveImportedReport(
      ImportedLabReportDraft(
        reportUuid: 'report-001',
        labName: 'Darwin Diagnostics',
        reportDate: DateTime.utc(2026, 3, 29),
        biomarkers: const <ImportedBiomarkerResultDraft>[
          ImportedBiomarkerResultDraft(
            biomarkerKey: 'hemoglobin',
            displayName: 'Hemoglobin',
            valueNumeric: 12.8,
            valueText: '12.8',
            unit: 'g/dL',
            rawStatus: 'low',
          ),
        ],
      ),
    );

    final detail = await repository.fetchReportDetail(reportId);

    expect(detail, isNotNull);
    expect(detail!.biomarkerCount, 1);
    expect(
      detail.biomarkerResults.single.effectiveReferenceRange?.origin,
      ReferenceRangeOrigin.standard,
    );
    expect(
      detail.biomarkerResults.single.effectiveReferenceRange?.lowerBound,
      13.0,
    );
  });

  test('prefers report-specific ranges over standard lookup ranges', () async {
    final int reportId = await repository.saveImportedReport(
      ImportedLabReportDraft(
        reportUuid: 'report-002',
        labName: 'Darwin Diagnostics',
        reportDate: DateTime.utc(2026, 3, 30),
        biomarkers: const <ImportedBiomarkerResultDraft>[
          ImportedBiomarkerResultDraft(
            biomarkerKey: 'hemoglobin',
            displayName: 'Hemoglobin',
            valueNumeric: 12.1,
            valueText: '12.1',
            unit: 'g/dL',
            rawStatus: 'low',
            reportReferenceRange: ImportedReferenceRangeDraft(
              rawText: '12.4 - 16.2',
              lowerBound: 12.4,
              upperBound: 16.2,
              unit: 'g/dL',
            ),
          ),
        ],
      ),
    );

    final detail = await repository.fetchReportDetail(reportId);

    expect(detail, isNotNull);
    expect(
      detail!.biomarkerResults.single.effectiveReferenceRange?.origin,
      ReferenceRangeOrigin.reportSpecific,
    );
    expect(
      detail.biomarkerResults.single.standardReferenceRange?.origin,
      ReferenceRangeOrigin.standard,
    );
    expect(
      detail.biomarkerResults.single.effectiveReferenceRange?.rawText,
      '12.4 - 16.2',
    );
  });

  test('returns report history ordered by newest report date first', () async {
    await repository.saveImportedReport(
      ImportedLabReportDraft(
        reportUuid: 'report-older',
        labName: 'Old Lab',
        reportDate: DateTime.utc(2026, 3, 1),
        biomarkers: const <ImportedBiomarkerResultDraft>[
          ImportedBiomarkerResultDraft(
            biomarkerKey: 'glucose',
            displayName: 'Glucose',
            valueNumeric: 90,
            valueText: '90',
            unit: 'mg/dL',
          ),
        ],
      ),
    );
    await repository.saveImportedReport(
      ImportedLabReportDraft(
        reportUuid: 'report-newer',
        labName: 'New Lab',
        reportDate: DateTime.utc(2026, 3, 31),
        biomarkers: const <ImportedBiomarkerResultDraft>[
          ImportedBiomarkerResultDraft(
            biomarkerKey: 'glucose',
            displayName: 'Glucose',
            valueNumeric: 95,
            valueText: '95',
            unit: 'mg/dL',
          ),
          ImportedBiomarkerResultDraft(
            biomarkerKey: 'hdl',
            displayName: 'HDL',
            valueNumeric: 56,
            valueText: '56',
            unit: 'mg/dL',
          ),
        ],
      ),
    );

    final history = await repository.fetchReportHistory();

    expect(history, hasLength(2));
    expect(history.first.reportUuid, 'report-newer');
    expect(history.first.biomarkerCount, 2);
    expect(history.last.reportUuid, 'report-older');
  });

  test('imports a parsed PDF response and persists report-specific ranges',
      () async {
    remoteDataSource.nextResponse = const ExtractionResponseModel(
      report: ExtractionReportModel(
        reportId: 'report::api-1',
        parserVersion: 'phase-5',
        processingStatus: 'parsed_with_heuristic',
        upload: UploadMetadataModel(
          filename: 'northline.pdf',
          contentType: 'application/pdf',
          sizeBytes: 3,
        ),
      ),
      biomarkers: <ExtractedBiomarkerModel>[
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

    final int reportId = await repository.importPdfReport(
      SelectedPdfFile(
        filename: 'northline.pdf',
        bytes: Uint8List.fromList(const <int>[1, 2, 3]),
        path: '/tmp/northline.pdf',
      ),
    );

    final detail = await repository.fetchReportDetail(reportId);

    expect(remoteDataSource.lastParsedFile?.filename, 'northline.pdf');
    expect(detail, isNotNull);
    expect(detail!.reportUuid, 'report::api-1');
    expect(detail.labName, 'Northline');
    expect(
      detail.biomarkerResults.single.effectiveReferenceRange?.origin,
      ReferenceRangeOrigin.reportSpecific,
    );
    expect(
      detail.biomarkerResults.single.effectiveReferenceRange?.lowerBound,
      12.4,
    );
  });
}
