import 'package:darwin_mobile_app/features/reports/domain/entities/biomarker_result.dart';

class LabReportDetail {
  const LabReportDetail({
    required this.id,
    required this.reportUuid,
    this.labName,
    required this.reportDate,
    this.sourceFilePath,
    required this.createdAt,
    required this.updatedAt,
    required this.biomarkerResults,
  });

  final int id;
  final String reportUuid;
  final String? labName;
  final DateTime reportDate;
  final String? sourceFilePath;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<BiomarkerResult> biomarkerResults;

  int get biomarkerCount => biomarkerResults.length;
}
