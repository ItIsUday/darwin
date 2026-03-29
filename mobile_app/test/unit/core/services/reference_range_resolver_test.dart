import 'package:darwin_mobile_app/core/database/models/reference_range_record.dart';
import 'package:darwin_mobile_app/core/database/models/reference_range_source.dart';
import 'package:darwin_mobile_app/core/services/reference_range_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ReferenceRangeResolver resolver = ReferenceRangeResolver();
  final DateTime now = DateTime.utc(2026, 3, 29);

  ReferenceRangeRecord buildRange({
    required ReferenceRangeSource source,
    String? rawText,
    double? lowerBound,
    double? upperBound,
  }) {
    return ReferenceRangeRecord(
      id: 1,
      reportId: source == ReferenceRangeSource.reportSpecific ? 10 : null,
      biomarkerKey: 'hemoglobin',
      displayName: 'Hemoglobin',
      unit: 'g/dL',
      rawText: rawText,
      lowerBound: lowerBound,
      upperBound: upperBound,
      source: source,
      createdAt: now,
      updatedAt: now,
    );
  }

  test('prefers report-specific ranges when they are usable', () {
    final ReferenceRangeRecord standardRange = buildRange(
      source: ReferenceRangeSource.standard,
      lowerBound: 13.0,
      upperBound: 17.0,
    );
    final ReferenceRangeRecord reportRange = buildRange(
      source: ReferenceRangeSource.reportSpecific,
      rawText: '12.4 - 16.2',
    );

    final ResolvedReferenceRange resolved = resolver.resolve(
      reportSpecificRange: reportRange,
      standardRange: standardRange,
    );

    expect(resolved.source, ReferenceRangeSource.reportSpecific);
    expect(resolved.effectiveRange, reportRange);
  });

  test('falls back to standard ranges when report-specific data is unusable',
      () {
    final ReferenceRangeRecord standardRange = buildRange(
      source: ReferenceRangeSource.standard,
      lowerBound: 13.0,
      upperBound: 17.0,
    );
    final ReferenceRangeRecord reportRange = buildRange(
      source: ReferenceRangeSource.reportSpecific,
    );

    final ResolvedReferenceRange resolved = resolver.resolve(
      reportSpecificRange: reportRange,
      standardRange: standardRange,
    );

    expect(resolved.source, ReferenceRangeSource.standard);
    expect(resolved.effectiveRange, standardRange);
  });

  test('returns null when neither range source is usable', () {
    final ResolvedReferenceRange resolved = resolver.resolve();

    expect(resolved.source, isNull);
    expect(resolved.effectiveRange, isNull);
  });
}
