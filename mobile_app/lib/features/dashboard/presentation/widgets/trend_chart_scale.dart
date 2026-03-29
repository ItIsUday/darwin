class TrendChartScale {
  const TrendChartScale({
    required this.minY,
    required this.maxY,
    required this.interval,
  });

  final double minY;
  final double maxY;
  final double interval;
}

TrendChartScale buildTrendChartScale(
  List<double> values, {
  int targetStepCount = 4,
}) {
  if (values.isEmpty) {
    return const TrendChartScale(
      minY: 0,
      maxY: 4,
      interval: 1,
    );
  }

  final double minimumValue =
      values.reduce((double left, double right) => left < right ? left : right);
  final double maximumValue =
      values.reduce((double left, double right) => left > right ? left : right);
  final double rawSpan = maximumValue - minimumValue;
  final double workingSpan =
      rawSpan == 0 ? _fallbackSpan(anchorValue: maximumValue) : rawSpan;
  final double padding = rawSpan == 0 ? workingSpan * 0.5 : workingSpan * 0.2;
  final double interval =
      _niceStep((workingSpan + (padding * 2)) / targetStepCount);
  final double minY = _roundDown(minimumValue - padding, interval);
  double maxY = _roundUp(maximumValue + padding, interval);

  if (maxY <= minY) {
    maxY = minY + interval;
  }

  return TrendChartScale(
    minY: minY,
    maxY: maxY,
    interval: interval,
  );
}

String formatTrendAxisLabel(
  double value, {
  required double interval,
}) {
  final int decimals = interval >= 1
      ? 0
      : interval >= 0.1
          ? 1
          : 2;
  final String fixed = value.toStringAsFixed(decimals);
  if (!fixed.contains('.')) {
    return fixed;
  }

  return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
}

double _fallbackSpan({required double anchorValue}) {
  final double magnitude = anchorValue.abs();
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

double _niceStep(double rawStep) {
  if (rawStep <= 0) {
    return 1;
  }

  final double exponent = _log10(rawStep).floorToDouble();
  final double magnitude = _pow10(exponent);
  final double normalized = rawStep / magnitude;

  if (normalized <= 1) {
    return magnitude;
  }
  if (normalized <= 2) {
    return 2 * magnitude;
  }
  if (normalized <= 2.5) {
    return 2.5 * magnitude;
  }
  if (normalized <= 5) {
    return 5 * magnitude;
  }
  return 10 * magnitude;
}

double _roundDown(double value, double interval) {
  return (value / interval).floorToDouble() * interval;
}

double _roundUp(double value, double interval) {
  return (value / interval).ceilToDouble() * interval;
}

double _pow10(double exponent) {
  return exponent >= 0
      ? List<double>.filled(exponent.toInt(), 10)
          .fold<double>(1, (double result, double item) => result * item)
      : 1 /
          List<double>.filled(exponent.abs().toInt(), 10)
              .fold<double>(1, (double result, double item) => result * item);
}

double _log10(double value) {
  int exponent = 0;
  double adjusted = value;

  if (adjusted >= 1) {
    while (adjusted >= 10) {
      adjusted /= 10;
      exponent += 1;
    }
  } else {
    while (adjusted < 1) {
      adjusted *= 10;
      exponent -= 1;
    }
  }

  return exponent.toDouble();
}
