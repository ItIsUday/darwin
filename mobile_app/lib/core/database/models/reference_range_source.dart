enum ReferenceRangeSource {
  standard,
  reportSpecific;

  String get storageValue => switch (this) {
        ReferenceRangeSource.standard => 'standard',
        ReferenceRangeSource.reportSpecific => 'report_specific',
      };

  static ReferenceRangeSource fromStorageValue(String value) {
    return switch (value) {
      'standard' => ReferenceRangeSource.standard,
      'report_specific' => ReferenceRangeSource.reportSpecific,
      _ => throw ArgumentError.value(
          value,
          'value',
          'Unsupported reference range source.',
        ),
    };
  }
}
