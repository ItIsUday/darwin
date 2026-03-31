import 'package:collection/collection.dart';
import 'package:darwin_mobile_app/core/database/models/biomarker_result_record.dart';
import 'package:darwin_mobile_app/core/database/models/biomarker_result_with_reference_context.dart';
import 'package:darwin_mobile_app/core/database/models/lab_report_record.dart';
import 'package:darwin_mobile_app/core/database/models/reference_range_record.dart';
import 'package:darwin_mobile_app/core/database/models/reference_range_source.dart';
import 'package:darwin_mobile_app/core/services/standard_reference_range_lookup.dart';
import 'package:darwin_mobile_app/features/reports/data/datasources/reports_local_datasource.dart';
import 'package:darwin_mobile_app/features/reports/data/datasources/reports_remote_datasource.dart';
import 'package:darwin_mobile_app/features/reports/data/mappers/extraction_response_mapper.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/biomarker_result.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_detail.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/reference_range.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/selected_pdf_file.dart';
import 'package:darwin_mobile_app/features/reports/domain/repositories/reports_repository.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  ReportsRepositoryImpl({
    required ReportsLocalDataSource localDataSource,
    required ReportsRemoteDataSource remoteDataSource,
    StandardReferenceRangeLookup? standardReferenceRangeLookup,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource,
        _standardReferenceRangeLookup = standardReferenceRangeLookup ??
            const StandardReferenceRangeLookup();

  final ReportsLocalDataSource _localDataSource;
  final ReportsRemoteDataSource _remoteDataSource;
  final StandardReferenceRangeLookup _standardReferenceRangeLookup;

  @override
  Future<int> saveImportedReport(ImportedLabReportDraft draft) async {
    final DateTime timestamp = DateTime.now().toUtc();
    final int reportId = await _localDataSource.createReport(
      LabReportRecord(
        reportUuid: draft.reportUuid,
        labName: draft.labName,
        reportDate: draft.reportDate,
        sourceFilePath: draft.sourceFilePath,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
    );

    for (final ImportedBiomarkerResultDraft biomarker in draft.biomarkers) {
      final int? standardReferenceRangeId =
          await _resolveStandardReferenceRangeId(biomarker, timestamp);
      final int? reportReferenceRangeId =
          await _createReportSpecificReferenceRangeId(
        reportId: reportId,
        biomarker: biomarker,
        timestamp: timestamp,
      );

      await _localDataSource.createBiomarkerResult(
        BiomarkerResultRecord(
          reportId: reportId,
          biomarkerKey: biomarker.biomarkerKey,
          displayName: biomarker.displayName,
          valueNumeric: biomarker.valueNumeric,
          valueText: biomarker.valueText,
          unit: biomarker.unit,
          rawStatus: biomarker.rawStatus,
          standardReferenceRangeId: standardReferenceRangeId,
          reportReferenceRangeId: reportReferenceRangeId,
          createdAt: timestamp,
          updatedAt: timestamp,
        ),
      );
    }

    return reportId;
  }

  @override
  Future<int> importPdfReport(SelectedPdfFile file) async {
    final extractionResponse = await _remoteDataSource.parsePdfReport(file);
    final ImportedLabReportDraft draft =
        mapExtractionResponseToImportedLabReportDraft(
      response: extractionResponse,
      selectedFile: file,
      importedAt: DateTime.now().toUtc(),
    );
    return saveImportedReport(draft);
  }

  @override
  Future<List<LabReportSummary>> fetchReportHistory() async {
    final List<LabReportRecord> reports = await _localDataSource.fetchReports();
    final List<LabReportSummary> summaries = <LabReportSummary>[];

    for (final LabReportRecord report in reports) {
      final int reportId = report.id!;
      final List<BiomarkerResultWithReferenceContext> biomarkerResults =
          await _localDataSource.fetchBiomarkerResultsForReport(reportId);

      summaries.add(
        LabReportSummary(
          id: reportId,
          reportUuid: report.reportUuid,
          labName: report.labName,
          reportDate: report.reportDate,
          createdAt: report.createdAt,
          updatedAt: report.updatedAt,
          biomarkerCount: biomarkerResults.length,
        ),
      );
    }

    return summaries;
  }

  @override
  Future<LabReportDetail?> fetchReportDetail(int reportId) async {
    final LabReportRecord? report =
        await _localDataSource.fetchReportById(reportId);
    if (report == null) {
      return null;
    }

    final List<BiomarkerResultWithReferenceContext> biomarkerResults =
        await _localDataSource.fetchBiomarkerResultsForReport(reportId);

    return LabReportDetail(
      id: reportId,
      reportUuid: report.reportUuid,
      labName: report.labName,
      reportDate: report.reportDate,
      sourceFilePath: report.sourceFilePath,
      createdAt: report.createdAt,
      updatedAt: report.updatedAt,
      biomarkerResults:
          biomarkerResults.map(_mapBiomarkerResult).toList(growable: false),
    );
  }

  @override
  Future<void> deleteReport(int reportId) {
    return _localDataSource.deleteReport(reportId);
  }

  Future<int?> _resolveStandardReferenceRangeId(
    ImportedBiomarkerResultDraft biomarker,
    DateTime timestamp,
  ) async {
    final StandardReferenceRangeDefinition? definition =
        _standardReferenceRangeLookup
            .findByBiomarkerKey(biomarker.biomarkerKey);
    if (definition == null) {
      return null;
    }

    final List<ReferenceRangeRecord> standardRanges =
        await _localDataSource.fetchReferenceRanges(
      source: ReferenceRangeSource.standard,
    );
    final ReferenceRangeRecord? existingMatch = standardRanges.firstWhereOrNull(
      (ReferenceRangeRecord range) =>
          range.reportId == null &&
          range.biomarkerKey == definition.biomarkerKey,
    );
    if (existingMatch != null) {
      return existingMatch.id;
    }

    return _localDataSource.createReferenceRange(
      ReferenceRangeRecord(
        reportId: null,
        biomarkerKey: definition.biomarkerKey,
        displayName: definition.displayName,
        unit: definition.unit,
        rawText: definition.rawText,
        lowerBound: definition.lowerBound,
        upperBound: definition.upperBound,
        source: ReferenceRangeSource.standard,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
    );
  }

  Future<int?> _createReportSpecificReferenceRangeId({
    required int reportId,
    required ImportedBiomarkerResultDraft biomarker,
    required DateTime timestamp,
  }) {
    final ImportedReferenceRangeDraft? reportRange =
        biomarker.reportReferenceRange;
    if (reportRange == null || !reportRange.isUsable) {
      return Future<int?>.value(null);
    }

    return _localDataSource.createReferenceRange(
      ReferenceRangeRecord(
        reportId: reportId,
        biomarkerKey: biomarker.biomarkerKey,
        displayName: biomarker.displayName,
        unit: reportRange.unit ?? biomarker.unit,
        rawText: reportRange.rawText,
        lowerBound: reportRange.lowerBound,
        upperBound: reportRange.upperBound,
        source: ReferenceRangeSource.reportSpecific,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
    );
  }

  BiomarkerResult _mapBiomarkerResult(
      BiomarkerResultWithReferenceContext result) {
    return BiomarkerResult(
      id: result.result.id!,
      biomarkerKey: result.result.biomarkerKey,
      displayName: result.result.displayName,
      valueNumeric: result.result.valueNumeric,
      valueText: result.result.valueText,
      unit: result.result.unit,
      rawStatus: result.result.rawStatus,
      standardReferenceRange: _mapReferenceRange(result.standardReferenceRange),
      reportReferenceRange: _mapReferenceRange(result.reportReferenceRange),
      effectiveReferenceRange:
          _mapReferenceRange(result.effectiveReferenceRange),
    );
  }

  ReferenceRange? _mapReferenceRange(ReferenceRangeRecord? record) {
    if (record == null) {
      return null;
    }

    return ReferenceRange(
      biomarkerKey: record.biomarkerKey,
      displayName: record.displayName,
      unit: record.unit,
      rawText: record.rawText,
      lowerBound: record.lowerBound,
      upperBound: record.upperBound,
      origin: switch (record.source) {
        ReferenceRangeSource.standard => ReferenceRangeOrigin.standard,
        ReferenceRangeSource.reportSpecific =>
          ReferenceRangeOrigin.reportSpecific,
      },
    );
  }
}
