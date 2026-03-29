import 'package:darwin_mobile_app/app/theme/app_colors.dart';
import 'package:darwin_mobile_app/app/theme/app_spacing.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/biomarker_result.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_detail.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/reference_range.dart';
import 'package:darwin_mobile_app/features/reports/presentation/viewmodels/report_detail_viewmodel.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReportDetailPage extends ConsumerWidget {
  const ReportDetailPage({
    required this.reportId,
    super.key,
  });

  final int reportId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<LabReportDetail?> detail =
        ref.watch(reportDetailViewModelProvider(reportId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report detail'),
      ),
      body: detail.when(
        data: (LabReportDetail? report) {
          if (report == null) {
            return const Center(
              child: Text('This report is no longer available.'),
            );
          }

          final List<BiomarkerResult> numericResults = report.biomarkerResults
              .where((BiomarkerResult result) => result.valueNumeric != null)
              .take(5)
              .toList(growable: false);

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: <Widget>[
              Text(
                report.labName ?? report.reportUuid,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${report.reportDate.year}-${report.reportDate.month.toString().padLeft(2, '0')}-${report.reportDate.day.toString().padLeft(2, '0')} · ${report.biomarkerCount} biomarkers',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              if (numericResults.isNotEmpty) ...<Widget>[
                _ReportBarChart(results: numericResults),
                const SizedBox(height: AppSpacing.lg),
              ],
              ...report.biomarkerResults.map(
                (BiomarkerResult biomarker) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _BiomarkerCard(biomarker: biomarker),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) {
          return Center(child: Text(error.toString()));
        },
      ),
    );
  }
}

class _ReportBarChart extends StatelessWidget {
  const _ReportBarChart({
    required this.results,
  });

  final List<BiomarkerResult> results;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Numeric markers', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  maxY: results
                          .map((BiomarkerResult result) => result.valueNumeric!)
                          .reduce((a, b) => a > b ? a : b) +
                      5,
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    drawVerticalLine: false,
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
                        reservedSize: 36,
                        getTitlesWidget: (double value, TitleMeta meta) => Text(
                            value.toStringAsFixed(0),
                            style: theme.textTheme.bodySmall),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          final int index = value.round();
                          if (index < 0 || index >= results.length) {
                            return const SizedBox.shrink();
                          }

                          return Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xs),
                            child: Text(
                              results[index].displayName,
                              style: theme.textTheme.bodySmall,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: results.asMap().entries.map((entry) {
                    final BiomarkerResult result = entry.value;
                    final Color barColor = _isAbnormal(result.rawStatus)
                        ? AppColors.clay
                        : AppColors.accent;

                    return BarChartGroupData(
                      x: entry.key,
                      barRods: <BarChartRodData>[
                        BarChartRodData(
                          toY: result.valueNumeric!,
                          color: barColor,
                          width: 22,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ],
                    );
                  }).toList(growable: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isAbnormal(String? status) {
    final String normalized = (status ?? '').toLowerCase();
    return normalized.isNotEmpty &&
        normalized != 'normal' &&
        normalized != 'in range';
  }
}

class _BiomarkerCard extends StatelessWidget {
  const _BiomarkerCard({
    required this.biomarker,
  });

  final BiomarkerResult biomarker;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ReferenceRange? effectiveRange = biomarker.effectiveReferenceRange;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    biomarker.displayName,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                if ((biomarker.rawStatus ?? '').isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color:
                          _statusColor(biomarker.rawStatus).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      biomarker.rawStatus!,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: _statusColor(biomarker.rawStatus),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${biomarker.valueText ?? 'N/A'}${biomarker.unit == null ? '' : ' ${biomarker.unit}'}',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              effectiveRange == null
                  ? 'No reference range available'
                  : 'Range: ${effectiveRange.rawText ?? _boundsText(effectiveRange)}'
                      ' · ${effectiveRange.origin?.name ?? 'unknown'}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String? status) {
    final String normalized = (status ?? '').toLowerCase();
    if (normalized == 'normal' || normalized == 'in range') {
      return AppColors.success;
    }
    if (normalized.isEmpty) {
      return AppColors.mutedInk;
    }
    return AppColors.alert;
  }

  String _boundsText(ReferenceRange range) {
    if (range.lowerBound == null && range.upperBound == null) {
      return 'Unavailable';
    }
    return '${range.lowerBound ?? '-'} - ${range.upperBound ?? '-'}';
  }
}
