class LabReportRecord {
  const LabReportRecord({
    this.id,
    required this.reportUuid,
    this.labName,
    required this.reportDate,
    this.sourceFilePath,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String reportUuid;
  final String? labName;
  final DateTime reportDate;
  final String? sourceFilePath;
  final DateTime createdAt;
  final DateTime updatedAt;

  LabReportRecord copyWith({
    int? id,
    String? reportUuid,
    Object? labName = _sentinel,
    DateTime? reportDate,
    Object? sourceFilePath = _sentinel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LabReportRecord(
      id: id ?? this.id,
      reportUuid: reportUuid ?? this.reportUuid,
      labName:
          identical(labName, _sentinel) ? this.labName : labName as String?,
      reportDate: reportDate ?? this.reportDate,
      sourceFilePath: identical(sourceFilePath, _sentinel)
          ? this.sourceFilePath
          : sourceFilePath as String?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static const Object _sentinel = Object();
}
