import 'package:darwin_mobile_app/core/database/app_database.dart';
import 'package:darwin_mobile_app/core/database/models/biomarker_result_record.dart';
import 'package:darwin_mobile_app/core/database/models/lab_report_record.dart';
import 'package:darwin_mobile_app/core/database/models/reference_range_record.dart';
import 'package:darwin_mobile_app/core/database/models/reference_range_source.dart';
import 'package:darwin_mobile_app/features/reports/data/datasources/reports_local_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase appDatabase;
  late ReportsLocalDataSource dataSource;
  final DateTime now = DateTime.utc(2026, 3, 29, 12);

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() {
    appDatabase = AppDatabase(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    dataSource = ReportsLocalDataSource(appDatabase: appDatabase);
  });

  tearDown(() async {
    await appDatabase.close();
  });

  LabReportRecord buildReport() {
    return LabReportRecord(
      reportUuid: 'report-001',
      labName: 'Darwin Diagnostics',
      reportDate: now,
      sourceFilePath: '/tmp/report-001.pdf',
      createdAt: now,
      updatedAt: now,
    );
  }

  ReferenceRangeRecord buildRange({
    int? reportId,
    required ReferenceRangeSource source,
    String? rawText,
    double? lowerBound,
    double? upperBound,
  }) {
    return ReferenceRangeRecord(
      reportId: reportId,
      biomarkerKey: 'hemoglobin',
      displayName: 'Hemoglobin',
      unit: 'g/dL',
      rawText: rawText,
      lowerBound: lowerBound,
      upperBound: upperBound,
      source: source,
      createdAt: now,
      updatedAt: now,
    );
  }

  test('creates, reads, updates, and deletes a report record', () async {
    final int reportId = await dataSource.createReport(buildReport());

    final LabReportRecord? storedReport =
        await dataSource.fetchReportById(reportId);
    expect(storedReport, isNotNull);
    expect(storedReport!.labName, 'Darwin Diagnostics');

    await dataSource.updateReport(
      storedReport.copyWith(
        labName: 'Darwin Labs',
        updatedAt: now.add(const Duration(hours: 2)),
      ),
    );

    final LabReportRecord? updatedReport =
        await dataSource.fetchReportById(reportId);
    expect(updatedReport!.labName, 'Darwin Labs');

    await dataSource.deleteReport(reportId);
    expect(await dataSource.fetchReportById(reportId), isNull);
  });

  test('prefers a report-specific reference range over the standard range',
      () async {
    final int reportId = await dataSource.createReport(buildReport());
    final int standardRangeId = await dataSource.createReferenceRange(
      buildRange(
        source: ReferenceRangeSource.standard,
        lowerBound: 13.0,
        upperBound: 17.0,
      ),
    );
    final int reportRangeId = await dataSource.createReferenceRange(
      buildRange(
        reportId: reportId,
        source: ReferenceRangeSource.reportSpecific,
        rawText: '12.4 - 16.2',
      ),
    );

    await dataSource.createBiomarkerResult(
      BiomarkerResultRecord(
        reportId: reportId,
        biomarkerKey: 'hemoglobin',
        displayName: 'Hemoglobin',
        valueNumeric: 12.8,
        valueText: '12.8',
        unit: 'g/dL',
        rawStatus: 'low',
        standardReferenceRangeId: standardRangeId,
        reportReferenceRangeId: reportRangeId,
        createdAt: now,
        updatedAt: now,
      ),
    );

    final results = await dataSource.fetchBiomarkerResultsForReport(reportId);

    expect(results, hasLength(1));
    expect(
      results.single.effectiveReferenceRangeSource,
      ReferenceRangeSource.reportSpecific,
    );
    expect(results.single.effectiveReferenceRange?.rawText, '12.4 - 16.2');
  });

  test('falls back to the standard range when no report-specific range exists',
      () async {
    final int reportId = await dataSource.createReport(buildReport());
    final int standardRangeId = await dataSource.createReferenceRange(
      buildRange(
        source: ReferenceRangeSource.standard,
        lowerBound: 13.0,
        upperBound: 17.0,
      ),
    );

    await dataSource.createBiomarkerResult(
      BiomarkerResultRecord(
        reportId: reportId,
        biomarkerKey: 'hemoglobin',
        displayName: 'Hemoglobin',
        valueNumeric: 14.1,
        valueText: '14.1',
        unit: 'g/dL',
        rawStatus: 'normal',
        standardReferenceRangeId: standardRangeId,
        createdAt: now,
        updatedAt: now,
      ),
    );

    final results = await dataSource.fetchBiomarkerResultsForReport(reportId);

    expect(results, hasLength(1));
    expect(results.single.effectiveReferenceRangeSource,
        ReferenceRangeSource.standard);
    expect(results.single.effectiveReferenceRange?.lowerBound, 13.0);
    expect(results.single.effectiveReferenceRange?.upperBound, 17.0);
  });

  test(
      'deleting a report cascades its linked biomarker results and report ranges',
      () async {
    final int reportId = await dataSource.createReport(buildReport());
    final int reportRangeId = await dataSource.createReferenceRange(
      buildRange(
        reportId: reportId,
        source: ReferenceRangeSource.reportSpecific,
        rawText: '12.4 - 16.2',
      ),
    );
    final int biomarkerResultId = await dataSource.createBiomarkerResult(
      BiomarkerResultRecord(
        reportId: reportId,
        biomarkerKey: 'hemoglobin',
        displayName: 'Hemoglobin',
        valueNumeric: 12.8,
        valueText: '12.8',
        unit: 'g/dL',
        rawStatus: 'low',
        reportReferenceRangeId: reportRangeId,
        createdAt: now,
        updatedAt: now,
      ),
    );

    await dataSource.deleteReport(reportId);

    expect(
        await dataSource.fetchBiomarkerResultById(biomarkerResultId), isNull);
    expect(await dataSource.fetchReferenceRangeById(reportRangeId), isNull);
  });
}
