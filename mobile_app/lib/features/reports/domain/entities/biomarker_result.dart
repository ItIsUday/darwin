import 'package:darwin_mobile_app/features/reports/domain/entities/reference_range.dart';

class BiomarkerResult {
  const BiomarkerResult({
    required this.id,
    required this.biomarkerKey,
    required this.displayName,
    this.valueNumeric,
    this.valueText,
    this.unit,
    this.rawStatus,
    this.standardReferenceRange,
    this.reportReferenceRange,
    this.effectiveReferenceRange,
  });

  final int id;
  final String biomarkerKey;
  final String displayName;
  final double? valueNumeric;
  final String? valueText;
  final String? unit;
  final String? rawStatus;
  final ReferenceRange? standardReferenceRange;
  final ReferenceRange? reportReferenceRange;
  final ReferenceRange? effectiveReferenceRange;
}
