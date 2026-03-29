import 'package:darwin_mobile_app/core/database/models/biomarker_result_record.dart';
import 'package:darwin_mobile_app/core/database/models/lab_report_record.dart';
import 'package:darwin_mobile_app/core/database/models/reference_range_record.dart';
import 'package:darwin_mobile_app/core/database/models/reference_range_source.dart';
import 'package:darwin_mobile_app/core/database/tables/biomarker_results_table.dart';
import 'package:darwin_mobile_app/core/database/tables/reference_ranges_table.dart';
import 'package:darwin_mobile_app/core/database/tables/reports_table.dart';

extension LabReportRecordMapper on LabReportRecord {
  Map<String, Object?> toDatabaseMap() {
    return <String, Object?>{
      ReportsTable.id: id,
      ReportsTable.reportUuid: reportUuid,
      ReportsTable.labName: labName,
      ReportsTable.reportDate: reportDate.toIso8601String(),
      ReportsTable.sourceFilePath: sourceFilePath,
      ReportsTable.createdAt: createdAt.toIso8601String(),
      ReportsTable.updatedAt: updatedAt.toIso8601String(),
    };
  }
}

LabReportRecord labReportRecordFromMap(Map<String, Object?> map) {
  return LabReportRecord(
    id: map[ReportsTable.id] as int?,
    reportUuid: map[ReportsTable.reportUuid]! as String,
    labName: map[ReportsTable.labName] as String?,
    reportDate: DateTime.parse(map[ReportsTable.reportDate]! as String),
    sourceFilePath: map[ReportsTable.sourceFilePath] as String?,
    createdAt: DateTime.parse(map[ReportsTable.createdAt]! as String),
    updatedAt: DateTime.parse(map[ReportsTable.updatedAt]! as String),
  );
}

extension ReferenceRangeRecordMapper on ReferenceRangeRecord {
  Map<String, Object?> toDatabaseMap() {
    return <String, Object?>{
      ReferenceRangesTable.id: id,
      ReferenceRangesTable.reportId: reportId,
      ReferenceRangesTable.biomarkerKey: biomarkerKey,
      ReferenceRangesTable.displayName: displayName,
      ReferenceRangesTable.unit: unit,
      ReferenceRangesTable.rawText: rawText,
      ReferenceRangesTable.lowerBound: lowerBound,
      ReferenceRangesTable.upperBound: upperBound,
      ReferenceRangesTable.source: source.storageValue,
      ReferenceRangesTable.createdAt: createdAt.toIso8601String(),
      ReferenceRangesTable.updatedAt: updatedAt.toIso8601String(),
    };
  }
}

ReferenceRangeRecord referenceRangeRecordFromMap(Map<String, Object?> map) {
  return ReferenceRangeRecord(
    id: map[ReferenceRangesTable.id] as int?,
    reportId: map[ReferenceRangesTable.reportId] as int?,
    biomarkerKey: map[ReferenceRangesTable.biomarkerKey]! as String,
    displayName: map[ReferenceRangesTable.displayName]! as String,
    unit: map[ReferenceRangesTable.unit] as String?,
    rawText: map[ReferenceRangesTable.rawText] as String?,
    lowerBound: _readNullableDouble(map[ReferenceRangesTable.lowerBound]),
    upperBound: _readNullableDouble(map[ReferenceRangesTable.upperBound]),
    source: ReferenceRangeSource.fromStorageValue(
      map[ReferenceRangesTable.source]! as String,
    ),
    createdAt: DateTime.parse(map[ReferenceRangesTable.createdAt]! as String),
    updatedAt: DateTime.parse(map[ReferenceRangesTable.updatedAt]! as String),
  );
}

extension BiomarkerResultRecordMapper on BiomarkerResultRecord {
  Map<String, Object?> toDatabaseMap() {
    return <String, Object?>{
      BiomarkerResultsTable.id: id,
      BiomarkerResultsTable.reportId: reportId,
      BiomarkerResultsTable.biomarkerKey: biomarkerKey,
      BiomarkerResultsTable.displayName: displayName,
      BiomarkerResultsTable.valueNumeric: valueNumeric,
      BiomarkerResultsTable.valueText: valueText,
      BiomarkerResultsTable.unit: unit,
      BiomarkerResultsTable.rawStatus: rawStatus,
      BiomarkerResultsTable.standardReferenceRangeId: standardReferenceRangeId,
      BiomarkerResultsTable.reportReferenceRangeId: reportReferenceRangeId,
      BiomarkerResultsTable.createdAt: createdAt.toIso8601String(),
      BiomarkerResultsTable.updatedAt: updatedAt.toIso8601String(),
    };
  }
}

BiomarkerResultRecord biomarkerResultRecordFromMap(Map<String, Object?> map) {
  return BiomarkerResultRecord(
    id: map[BiomarkerResultsTable.id] as int?,
    reportId: map[BiomarkerResultsTable.reportId]! as int,
    biomarkerKey: map[BiomarkerResultsTable.biomarkerKey]! as String,
    displayName: map[BiomarkerResultsTable.displayName]! as String,
    valueNumeric: _readNullableDouble(map[BiomarkerResultsTable.valueNumeric]),
    valueText: map[BiomarkerResultsTable.valueText] as String?,
    unit: map[BiomarkerResultsTable.unit] as String?,
    rawStatus: map[BiomarkerResultsTable.rawStatus] as String?,
    standardReferenceRangeId:
        map[BiomarkerResultsTable.standardReferenceRangeId] as int?,
    reportReferenceRangeId:
        map[BiomarkerResultsTable.reportReferenceRangeId] as int?,
    createdAt: DateTime.parse(map[BiomarkerResultsTable.createdAt]! as String),
    updatedAt: DateTime.parse(map[BiomarkerResultsTable.updatedAt]! as String),
  );
}

double? _readNullableDouble(Object? value) {
  if (value == null) {
    return null;
  }

  if (value is double) {
    return value;
  }

  if (value is int) {
    return value.toDouble();
  }

  return double.parse(value.toString());
}
