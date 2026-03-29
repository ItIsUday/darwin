class LabReportSummary {
  const LabReportSummary({
    required this.id,
    required this.reportUuid,
    this.labName,
    required this.reportDate,
    required this.createdAt,
    required this.updatedAt,
    required this.biomarkerCount,
  });

  final int id;
  final String reportUuid;
  final String? labName;
  final DateTime reportDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int biomarkerCount;
}
