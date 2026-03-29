class ReferenceRangeRailScale {
  const ReferenceRangeRailScale({
    required this.domainMinimum,
    required this.domainMaximum,
    required this.markerPosition,
  });

  final double domainMinimum;
  final double domainMaximum;
  final double markerPosition;
}

ReferenceRangeRailScale buildReferenceRangeRailScale({
  required double value,
  required double lowerBound,
  required double upperBound,
}) {
  final double normalizedLower =
      lowerBound < upperBound ? lowerBound : upperBound;
  final double normalizedUpper =
      upperBound > lowerBound ? upperBound : lowerBound;
  final double normalSpan = normalizedUpper - normalizedLower;
  final double outerSpan =
      normalSpan > 0 ? normalSpan : _fallbackOuterSpan(value);
  final double domainMinimum = normalizedLower - outerSpan;
  final double domainMaximum = normalizedUpper + outerSpan;
  final double ratio =
      ((value - domainMinimum) / (domainMaximum - domainMinimum)).clamp(0, 1);

  return ReferenceRangeRailScale(
    domainMinimum: domainMinimum,
    domainMaximum: domainMaximum,
    markerPosition: ratio,
  );
}

double _fallbackOuterSpan(double value) {
  final double magnitude = value.abs();
  if (magnitude >= 100) {
    return 10;
  }
  if (magnitude >= 10) {
    return 2;
  }
  if (magnitude >= 1) {
    return 1;
  }
  return 0.5;
}
