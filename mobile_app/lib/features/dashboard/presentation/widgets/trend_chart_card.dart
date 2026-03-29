import 'package:darwin_mobile_app/app/theme/app_colors.dart';
import 'package:darwin_mobile_app/app/theme/app_spacing.dart';
import 'package:darwin_mobile_app/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:darwin_mobile_app/features/dashboard/presentation/widgets/trend_chart_scale.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class TrendChartCard extends StatelessWidget {
  const TrendChartCard({
    required this.series,
    super.key,
  });

  final BiomarkerTrendSeries series;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<FlSpot> spots = series.points
        .asMap()
        .entries
        .map(
          (entry) => FlSpot(
            entry.key.toDouble(),
            entry.value.value,
          ),
        )
        .toList(growable: false);
    final TrendChartScale scale = buildTrendChartScale(
      spots.map((FlSpot spot) => spot.y).toList(growable: false),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(series.displayName,
                          style: theme.textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Latest: ${series.latestValueLabel}'
                        '${series.unitLabel == null ? '' : ' ${series.unitLabel}'}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                _DeltaPill(deltaFromPrevious: series.deltaFromPrevious),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: spots.isEmpty ? 0 : (spots.length - 1).toDouble(),
                  minY: scale.minY,
                  maxY: scale.maxY,
                  backgroundColor: Colors.transparent,
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: scale.interval,
                    getDrawingHorizontalLine: (_) => const FlLine(
                      color: AppColors.line,
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 42,
                        interval: scale.interval,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          return Text(
                            formatTrendAxisLabel(
                              value,
                              interval: scale.interval,
                            ),
                            style: theme.textTheme.bodySmall,
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          final int index = value.round();
                          if (index < 0 || index >= series.points.length) {
                            return const SizedBox.shrink();
                          }

                          final DateTime reportDate =
                              series.points[index].reportDate;
                          return Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xs),
                            child: Text(
                              _shortDate(reportDate),
                              style: theme.textTheme.bodySmall,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineTouchData: LineTouchData(
                    handleBuiltInTouches: true,
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => AppColors.ink,
                      getTooltipItems: (List<LineBarSpot> touchedSpots) {
                        return touchedSpots
                            .map(
                              (LineBarSpot spot) => LineTooltipItem(
                                '${series.points[spot.x.toInt()].valueLabel}'
                                '${series.unitLabel == null ? '' : ' ${series.unitLabel}'}',
                                const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                            .toList(growable: false);
                      },
                    ),
                  ),
                  lineBarsData: <LineChartBarData>[
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: AppColors.accent,
                      barWidth: 4,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 4.6,
                            color: AppColors.surface,
                            strokeColor: AppColors.accent,
                            strokeWidth: 3,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppColors.accent.withOpacity(0.12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _shortDate(DateTime date) {
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}

class _DeltaPill extends StatelessWidget {
  const _DeltaPill({
    required this.deltaFromPrevious,
  });

  final double? deltaFromPrevious;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double? delta = deltaFromPrevious;
    final bool hasDelta = delta != null;
    final bool isPositive = hasDelta && delta >= 0;
    final Color backgroundColor = !hasDelta
        ? AppColors.surfaceAlt
        : isPositive
            ? AppColors.accentSoft
            : const Color(0xFFF5CDC6);
    final Color foregroundColor = !hasDelta
        ? AppColors.mutedInk
        : isPositive
            ? AppColors.accent
            : AppColors.alert;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        !hasDelta
            ? 'First sample'
            : '${delta > 0 ? '+' : ''}${delta.toStringAsFixed(1)}',
        style: theme.textTheme.labelLarge?.copyWith(color: foregroundColor),
      ),
    );
  }
}
