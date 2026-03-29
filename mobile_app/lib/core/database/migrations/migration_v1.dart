import 'package:darwin_mobile_app/core/database/tables/biomarker_results_table.dart';
import 'package:darwin_mobile_app/core/database/tables/reference_ranges_table.dart';
import 'package:darwin_mobile_app/core/database/tables/reports_table.dart';
import 'package:sqflite/sqlite_api.dart';

Future<void> runMigrationV1(DatabaseExecutor database) async {
  await database.execute('''
    CREATE TABLE ${ReportsTable.tableName} (
      ${ReportsTable.id} INTEGER PRIMARY KEY AUTOINCREMENT,
      ${ReportsTable.reportUuid} TEXT NOT NULL UNIQUE,
      ${ReportsTable.labName} TEXT,
      ${ReportsTable.reportDate} TEXT NOT NULL,
      ${ReportsTable.sourceFilePath} TEXT,
      ${ReportsTable.createdAt} TEXT NOT NULL,
      ${ReportsTable.updatedAt} TEXT NOT NULL
    )
  ''');

  await database.execute('''
    CREATE TABLE ${ReferenceRangesTable.tableName} (
      ${ReferenceRangesTable.id} INTEGER PRIMARY KEY AUTOINCREMENT,
      ${ReferenceRangesTable.reportId} INTEGER,
      ${ReferenceRangesTable.biomarkerKey} TEXT NOT NULL,
      ${ReferenceRangesTable.displayName} TEXT NOT NULL,
      ${ReferenceRangesTable.unit} TEXT,
      ${ReferenceRangesTable.rawText} TEXT,
      ${ReferenceRangesTable.lowerBound} REAL,
      ${ReferenceRangesTable.upperBound} REAL,
      ${ReferenceRangesTable.source} TEXT NOT NULL,
      ${ReferenceRangesTable.createdAt} TEXT NOT NULL,
      ${ReferenceRangesTable.updatedAt} TEXT NOT NULL,
      FOREIGN KEY (${ReferenceRangesTable.reportId})
        REFERENCES ${ReportsTable.tableName} (${ReportsTable.id})
        ON DELETE CASCADE
    )
  ''');

  await database.execute('''
    CREATE TABLE ${BiomarkerResultsTable.tableName} (
      ${BiomarkerResultsTable.id} INTEGER PRIMARY KEY AUTOINCREMENT,
      ${BiomarkerResultsTable.reportId} INTEGER NOT NULL,
      ${BiomarkerResultsTable.biomarkerKey} TEXT NOT NULL,
      ${BiomarkerResultsTable.displayName} TEXT NOT NULL,
      ${BiomarkerResultsTable.valueNumeric} REAL,
      ${BiomarkerResultsTable.valueText} TEXT,
      ${BiomarkerResultsTable.unit} TEXT,
      ${BiomarkerResultsTable.rawStatus} TEXT,
      ${BiomarkerResultsTable.standardReferenceRangeId} INTEGER,
      ${BiomarkerResultsTable.reportReferenceRangeId} INTEGER,
      ${BiomarkerResultsTable.createdAt} TEXT NOT NULL,
      ${BiomarkerResultsTable.updatedAt} TEXT NOT NULL,
      FOREIGN KEY (${BiomarkerResultsTable.reportId})
        REFERENCES ${ReportsTable.tableName} (${ReportsTable.id})
        ON DELETE CASCADE,
      FOREIGN KEY (${BiomarkerResultsTable.standardReferenceRangeId})
        REFERENCES ${ReferenceRangesTable.tableName} (${ReferenceRangesTable.id})
        ON DELETE SET NULL,
      FOREIGN KEY (${BiomarkerResultsTable.reportReferenceRangeId})
        REFERENCES ${ReferenceRangesTable.tableName} (${ReferenceRangesTable.id})
        ON DELETE SET NULL
    )
  ''');

  await database.execute('''
    CREATE INDEX reports_report_uuid_index
    ON ${ReportsTable.tableName} (${ReportsTable.reportUuid})
  ''');

  await database.execute('''
    CREATE INDEX reference_ranges_biomarker_source_index
    ON ${ReferenceRangesTable.tableName} (
      ${ReferenceRangesTable.biomarkerKey},
      ${ReferenceRangesTable.source}
    )
  ''');

  await database.execute('''
    CREATE INDEX biomarker_results_report_index
    ON ${BiomarkerResultsTable.tableName} (${BiomarkerResultsTable.reportId})
  ''');
}
