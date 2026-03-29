import 'package:darwin_mobile_app/features/dashboard/presentation/widgets/trend_chart_scale.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses fractional labels when the series span is tight', () {
    final TrendChartScale scale = buildTrendChartScale(
      const <double>[12.1, 12.6, 13.2],
    );

    expect(scale.interval, lessThan(1));
    expect(
      formatTrendAxisLabel(12.5, interval: scale.interval),
      '12.5',
    );
  });

  test('keeps whole-number labels for broad ranges', () {
    final TrendChartScale scale = buildTrendChartScale(
      const <double>[92, 104, 110],
    );

    expect(formatTrendAxisLabel(100, interval: scale.interval), '100');
  });
}
