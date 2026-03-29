import 'package:darwin_mobile_app/core/database/models/reference_range_source.dart';

class ReferenceRangeRecord {
  const ReferenceRangeRecord({
    this.id,
    this.reportId,
    required this.biomarkerKey,
    required this.displayName,
    this.unit,
    this.rawText,
    this.lowerBound,
    this.upperBound,
    required this.source,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final int? reportId;
  final String biomarkerKey;
  final String displayName;
  final String? unit;
  final String? rawText;
  final double? lowerBound;
  final double? upperBound;
  final ReferenceRangeSource source;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isUsable {
    return rawText?.trim().isNotEmpty == true ||
        lowerBound != null ||
        upperBound != null;
  }

  ReferenceRangeRecord copyWith({
    int? id,
    Object? reportId = _sentinel,
    String? biomarkerKey,
    String? displayName,
    Object? unit = _sentinel,
    Object? rawText = _sentinel,
    Object? lowerBound = _sentinel,
    Object? upperBound = _sentinel,
    ReferenceRangeSource? source,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReferenceRangeRecord(
      id: id ?? this.id,
      reportId:
          identical(reportId, _sentinel) ? this.reportId : reportId as int?,
      biomarkerKey: biomarkerKey ?? this.biomarkerKey,
      displayName: displayName ?? this.displayName,
      unit: identical(unit, _sentinel) ? this.unit : unit as String?,
      rawText:
          identical(rawText, _sentinel) ? this.rawText : rawText as String?,
      lowerBound: identical(lowerBound, _sentinel)
          ? this.lowerBound
          : lowerBound as double?,
      upperBound: identical(upperBound, _sentinel)
          ? this.upperBound
          : upperBound as double?,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static const Object _sentinel = Object();
}
