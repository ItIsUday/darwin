import 'package:darwin_mobile_app/core/database/app_database.dart';
import 'package:darwin_mobile_app/core/database/mappers/database_record_mappers.dart';
import 'package:darwin_mobile_app/core/database/models/biomarker_result_record.dart';
import 'package:darwin_mobile_app/core/database/models/biomarker_result_with_reference_context.dart';
import 'package:darwin_mobile_app/core/database/models/lab_report_record.dart';
import 'package:darwin_mobile_app/core/database/models/reference_range_record.dart';
import 'package:darwin_mobile_app/core/database/models/reference_range_source.dart';
import 'package:darwin_mobile_app/core/database/tables/biomarker_results_table.dart';
import 'package:darwin_mobile_app/core/database/tables/reference_ranges_table.dart';
import 'package:darwin_mobile_app/core/database/tables/reports_table.dart';
import 'package:darwin_mobile_app/core/services/reference_range_resolver.dart';
import 'package:sqflite/sqlite_api.dart';

class ReportsLocalDataSource {
  ReportsLocalDataSource({
    required AppDatabase appDatabase,
    ReferenceRangeResolver? referenceRangeResolver,
  })  : _appDatabase = appDatabase,
        _referenceRangeResolver =
            referenceRangeResolver ?? const ReferenceRangeResolver();

  final AppDatabase _appDatabase;
  final ReferenceRangeResolver _referenceRangeResolver;

  Future<int> createReport(LabReportRecord report) async {
    final Database database = await _appDatabase.database;
    return database.insert(ReportsTable.tableName, report.toDatabaseMap());
  }

  Future<LabReportRecord?> fetchReportById(int reportId) async {
    final Database database = await _appDatabase.database;
    final List<Map<String, Object?>> rows = await database.query(
      ReportsTable.tableName,
      where: '${ReportsTable.id} = ?',
      whereArgs: <Object?>[reportId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return labReportRecordFromMap(rows.single);
  }

  Future<List<LabReportRecord>> fetchReports() async {
    final Database database = await _appDatabase.database;
    final List<Map<String, Object?>> rows = await database.query(
      ReportsTable.tableName,
      orderBy: '${ReportsTable.reportDate} DESC',
    );

    return rows.map(labReportRecordFromMap).toList(growable: false);
  }

  Future<void> updateReport(LabReportRecord report) async {
    if (report.id == null) {
      throw ArgumentError('Report id is required for updates.');
    }

    final Database database = await _appDatabase.database;
    await database.update(
      ReportsTable.tableName,
      report.toDatabaseMap(),
      where: '${ReportsTable.id} = ?',
      whereArgs: <Object?>[report.id],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<void> deleteReport(int reportId) async {
    final Database database = await _appDatabase.database;
    await database.delete(
      ReportsTable.tableName,
      where: '${ReportsTable.id} = ?',
      whereArgs: <Object?>[reportId],
    );
  }

  Future<int> createReferenceRange(ReferenceRangeRecord referenceRange) async {
    final Database database = await _appDatabase.database;
    return database.insert(
      ReferenceRangesTable.tableName,
      referenceRange.toDatabaseMap(),
    );
  }

  Future<ReferenceRangeRecord?> fetchReferenceRangeById(int rangeId) async {
    final Database database = await _appDatabase.database;
    final List<Map<String, Object?>> rows = await database.query(
      ReferenceRangesTable.tableName,
      where: '${ReferenceRangesTable.id} = ?',
      whereArgs: <Object?>[rangeId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return referenceRangeRecordFromMap(rows.single);
  }

  Future<List<ReferenceRangeRecord>> fetchReferenceRanges({
    int? reportId,
    ReferenceRangeSource? source,
  }) async {
    final Database database = await _appDatabase.database;
    final List<String> whereClauses = <String>[];
    final List<Object?> whereArgs = <Object?>[];

    if (reportId != null) {
      whereClauses.add('${ReferenceRangesTable.reportId} = ?');
      whereArgs.add(reportId);
    }

    if (source != null) {
      whereClauses.add('${ReferenceRangesTable.source} = ?');
      whereArgs.add(source.storageValue);
    }

    final List<Map<String, Object?>> rows = await database.query(
      ReferenceRangesTable.tableName,
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy:
          '${ReferenceRangesTable.biomarkerKey} ASC, ${ReferenceRangesTable.id} ASC',
    );

    return rows.map(referenceRangeRecordFromMap).toList(growable: false);
  }

  Future<void> updateReferenceRange(ReferenceRangeRecord referenceRange) async {
    if (referenceRange.id == null) {
      throw ArgumentError('Reference range id is required for updates.');
    }

    final Database database = await _appDatabase.database;
    await database.update(
      ReferenceRangesTable.tableName,
      referenceRange.toDatabaseMap(),
      where: '${ReferenceRangesTable.id} = ?',
      whereArgs: <Object?>[referenceRange.id],
    );
  }

  Future<void> deleteReferenceRange(int rangeId) async {
    final Database database = await _appDatabase.database;
    await database.delete(
      ReferenceRangesTable.tableName,
      where: '${ReferenceRangesTable.id} = ?',
      whereArgs: <Object?>[rangeId],
    );
  }

  Future<int> createBiomarkerResult(
      BiomarkerResultRecord biomarkerResult) async {
    final Database database = await _appDatabase.database;
    return database.insert(
      BiomarkerResultsTable.tableName,
      biomarkerResult.toDatabaseMap(),
    );
  }

  Future<BiomarkerResultRecord?> fetchBiomarkerResultById(
      int biomarkerResultId) async {
    final Database database = await _appDatabase.database;
    final List<Map<String, Object?>> rows = await database.query(
      BiomarkerResultsTable.tableName,
      where: '${BiomarkerResultsTable.id} = ?',
      whereArgs: <Object?>[biomarkerResultId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return biomarkerResultRecordFromMap(rows.single);
  }

  Future<List<BiomarkerResultWithReferenceContext>>
      fetchBiomarkerResultsForReport(
    int reportId,
  ) async {
    final Database database = await _appDatabase.database;
    final List<Map<String, Object?>> rows = await database.query(
      BiomarkerResultsTable.tableName,
      where: '${BiomarkerResultsTable.reportId} = ?',
      whereArgs: <Object?>[reportId],
      orderBy: '${BiomarkerResultsTable.displayName} ASC',
    );

    final List<BiomarkerResultWithReferenceContext> results =
        <BiomarkerResultWithReferenceContext>[];

    for (final Map<String, Object?> row in rows) {
      final BiomarkerResultRecord result = biomarkerResultRecordFromMap(row);
      final ReferenceRangeRecord? standardRange =
          result.standardReferenceRangeId == null
              ? null
              : await fetchReferenceRangeById(result.standardReferenceRangeId!);
      final ReferenceRangeRecord? reportRange =
          result.reportReferenceRangeId == null
              ? null
              : await fetchReferenceRangeById(result.reportReferenceRangeId!);
      final ResolvedReferenceRange resolved = _referenceRangeResolver.resolve(
        reportSpecificRange: reportRange,
        standardRange: standardRange,
      );

      results.add(
        BiomarkerResultWithReferenceContext(
          result: result,
          standardReferenceRange: standardRange,
          reportReferenceRange: reportRange,
          effectiveReferenceRange: resolved.effectiveRange,
          effectiveReferenceRangeSource: resolved.source,
        ),
      );
    }

    return results;
  }

  Future<void> updateBiomarkerResult(
      BiomarkerResultRecord biomarkerResult) async {
    if (biomarkerResult.id == null) {
      throw ArgumentError('Biomarker result id is required for updates.');
    }

    final Database database = await _appDatabase.database;
    await database.update(
      BiomarkerResultsTable.tableName,
      biomarkerResult.toDatabaseMap(),
      where: '${BiomarkerResultsTable.id} = ?',
      whereArgs: <Object?>[biomarkerResult.id],
    );
  }

  Future<void> deleteBiomarkerResult(int biomarkerResultId) async {
    final Database database = await _appDatabase.database;
    await database.delete(
      BiomarkerResultsTable.tableName,
      where: '${BiomarkerResultsTable.id} = ?',
      whereArgs: <Object?>[biomarkerResultId],
    );
  }
}
