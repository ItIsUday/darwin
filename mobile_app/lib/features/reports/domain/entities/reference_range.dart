enum ReferenceRangeOrigin {
  standard,
  reportSpecific,
}

class ReferenceRange {
  const ReferenceRange({
    required this.biomarkerKey,
    required this.displayName,
    this.unit,
    this.rawText,
    this.lowerBound,
    this.upperBound,
    this.origin,
  });

  final String biomarkerKey;
  final String displayName;
  final String? unit;
  final String? rawText;
  final double? lowerBound;
  final double? upperBound;
  final ReferenceRangeOrigin? origin;

  bool get isUsable {
    return rawText?.trim().isNotEmpty == true ||
        lowerBound != null ||
        upperBound != null;
  }
}
