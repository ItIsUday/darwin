import 'package:darwin_mobile_app/features/reports/presentation/widgets/reference_range_rail_scale.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps the normal bounds to the middle third of the rail', () {
    final ReferenceRangeRailScale lowerScale = buildReferenceRangeRailScale(
      value: 12,
      lowerBound: 12,
      upperBound: 18,
    );
    final ReferenceRangeRailScale midScale = buildReferenceRangeRailScale(
      value: 15,
      lowerBound: 12,
      upperBound: 18,
    );
    final ReferenceRangeRailScale upperScale = buildReferenceRangeRailScale(
      value: 18,
      lowerBound: 12,
      upperBound: 18,
    );

    expect(lowerScale.markerPosition, closeTo(1 / 3, 0.001));
    expect(midScale.markerPosition, closeTo(0.5, 0.001));
    expect(upperScale.markerPosition, closeTo(2 / 3, 0.001));
  });

  test('clamps values outside the display domain', () {
    final ReferenceRangeRailScale lowScale = buildReferenceRangeRailScale(
      value: 1,
      lowerBound: 12,
      upperBound: 18,
    );
    final ReferenceRangeRailScale highScale = buildReferenceRangeRailScale(
      value: 99,
      lowerBound: 12,
      upperBound: 18,
    );

    expect(lowScale.markerPosition, 0);
    expect(highScale.markerPosition, 1);
  });
}
