class BiomarkerResultRecord {
  const BiomarkerResultRecord({
    this.id,
    required this.reportId,
    required this.biomarkerKey,
    required this.displayName,
    this.valueNumeric,
    this.valueText,
    this.unit,
    this.rawStatus,
    this.standardReferenceRangeId,
    this.reportReferenceRangeId,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final int reportId;
  final String biomarkerKey;
  final String displayName;
  final double? valueNumeric;
  final String? valueText;
  final String? unit;
  final String? rawStatus;
  final int? standardReferenceRangeId;
  final int? reportReferenceRangeId;
  final DateTime createdAt;
  final DateTime updatedAt;

  BiomarkerResultRecord copyWith({
    int? id,
    int? reportId,
    String? biomarkerKey,
    String? displayName,
    Object? valueNumeric = _sentinel,
    Object? valueText = _sentinel,
    Object? unit = _sentinel,
    Object? rawStatus = _sentinel,
    Object? standardReferenceRangeId = _sentinel,
    Object? reportReferenceRangeId = _sentinel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BiomarkerResultRecord(
      id: id ?? this.id,
      reportId: reportId ?? this.reportId,
      biomarkerKey: biomarkerKey ?? this.biomarkerKey,
      displayName: displayName ?? this.displayName,
      valueNumeric: identical(valueNumeric, _sentinel)
          ? this.valueNumeric
          : valueNumeric as double?,
      valueText: identical(valueText, _sentinel)
          ? this.valueText
          : valueText as String?,
      unit: identical(unit, _sentinel) ? this.unit : unit as String?,
      rawStatus: identical(rawStatus, _sentinel)
          ? this.rawStatus
          : rawStatus as String?,
      standardReferenceRangeId: identical(standardReferenceRangeId, _sentinel)
          ? this.standardReferenceRangeId
          : standardReferenceRangeId as int?,
      reportReferenceRangeId: identical(reportReferenceRangeId, _sentinel)
          ? this.reportReferenceRangeId
          : reportReferenceRangeId as int?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static const Object _sentinel = Object();
}
