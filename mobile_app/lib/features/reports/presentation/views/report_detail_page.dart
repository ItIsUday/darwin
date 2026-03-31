import 'package:darwin_mobile_app/app/theme/app_colors.dart';
import 'package:darwin_mobile_app/app/theme/app_spacing.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/biomarker_result.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_detail.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/reference_range.dart';
import 'package:darwin_mobile_app/features/reports/presentation/widgets/reference_range_rail.dart';
import 'package:darwin_mobile_app/features/reports/presentation/viewmodels/report_detail_viewmodel.dart';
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

    return SelectionArea(
      child: Scaffold(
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
                Text(
                  'Biomarker readings',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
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
      ),
    );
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
    final bool showRangeRail = biomarker.valueNumeric != null &&
        effectiveRange?.lowerBound != null &&
        effectiveRange?.upperBound != null;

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
            if (showRangeRail) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              ReferenceRangeRail(
                value: biomarker.valueNumeric!,
                lowerBound: effectiveRange!.lowerBound!,
                upperBound: effectiveRange.upperBound!,
              ),
            ],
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
    return normalized == 'high' ? AppColors.alert : AppColors.clay;
  }
}

String _boundsText(ReferenceRange range) {
  if (range.lowerBound == null && range.upperBound == null) {
    return 'Unavailable';
  }
  return '${range.lowerBound ?? '-'} - ${range.upperBound ?? '-'}';
}
