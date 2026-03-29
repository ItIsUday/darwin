class StandardReferenceRangeDefinition {
  const StandardReferenceRangeDefinition({
    required this.biomarkerKey,
    required this.displayName,
    this.unit,
    this.rawText,
    this.lowerBound,
    this.upperBound,
  });

  final String biomarkerKey;
  final String displayName;
  final String? unit;
  final String? rawText;
  final double? lowerBound;
  final double? upperBound;
}

class StandardReferenceRangeLookup {
  const StandardReferenceRangeLookup();

  static const Map<String, StandardReferenceRangeDefinition> _definitions =
      <String, StandardReferenceRangeDefinition>{
    'hemoglobin': StandardReferenceRangeDefinition(
      biomarkerKey: 'hemoglobin',
      displayName: 'Hemoglobin',
      unit: 'g/dL',
      rawText: '13.0 - 17.0',
      lowerBound: 13.0,
      upperBound: 17.0,
    ),
    'wbc': StandardReferenceRangeDefinition(
      biomarkerKey: 'wbc',
      displayName: 'White Blood Cells',
      unit: '10^3/uL',
      rawText: '4.0 - 11.0',
      lowerBound: 4.0,
      upperBound: 11.0,
    ),
    'platelets': StandardReferenceRangeDefinition(
      biomarkerKey: 'platelets',
      displayName: 'Platelets',
      unit: '10^3/uL',
      rawText: '150 - 450',
      lowerBound: 150.0,
      upperBound: 450.0,
    ),
    'glucose': StandardReferenceRangeDefinition(
      biomarkerKey: 'glucose',
      displayName: 'Glucose',
      unit: 'mg/dL',
      rawText: '70 - 99',
      lowerBound: 70.0,
      upperBound: 99.0,
    ),
    'hdl': StandardReferenceRangeDefinition(
      biomarkerKey: 'hdl',
      displayName: 'HDL Cholesterol',
      unit: 'mg/dL',
      rawText: '40 - 999',
      lowerBound: 40.0,
      upperBound: 999.0,
    ),
    'ldl': StandardReferenceRangeDefinition(
      biomarkerKey: 'ldl',
      displayName: 'LDL Cholesterol',
      unit: 'mg/dL',
      rawText: '0 - 100',
      lowerBound: 0.0,
      upperBound: 100.0,
    ),
  };

  StandardReferenceRangeDefinition? findByBiomarkerKey(String biomarkerKey) {
    return _definitions[_normalizeKey(biomarkerKey)];
  }

  String _normalizeKey(String biomarkerKey) {
    return biomarkerKey.trim().toLowerCase();
  }
}
