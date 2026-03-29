import 'package:darwin_mobile_app/app/theme/app_spacing.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';
import 'package:darwin_mobile_app/features/reports/presentation/viewmodels/report_history_viewmodel.dart';
import 'package:darwin_mobile_app/shared/widgets/empty_state_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReportHistoryPage extends ConsumerWidget {
  const ReportHistoryPage({
    required this.onOpenReport,
    super.key,
  });

  final ValueChanged<int> onOpenReport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<List<LabReportSummary>> reports =
        ref.watch(reportHistoryViewModelProvider);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () =>
            ref.read(reportHistoryViewModelProvider.notifier).reload(),
        child: reports.when(
          data: (List<LabReportSummary> history) {
            if (history.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: const <Widget>[
                  EmptyStateCard(
                    icon: Icons.folder_open_rounded,
                    title: 'Report history is empty',
                    description:
                        'Imports appear here as a chronological archive with quick access to biomarker details.',
                  ),
                ],
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                96,
              ),
              itemCount: history.length + 1,
              itemBuilder: (BuildContext context, int index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Reports', style: theme.textTheme.headlineMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Browse every saved report, newest first.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  );
                }

                final LabReportSummary report = history[index - 1];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(28),
                      onTap: () => onOpenReport(report.id),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    report.labName ?? report.reportUuid,
                                    style: theme.textTheme.titleLarge,
                                  ),
                                ),
                                Text(
                                  _formatDate(report.reportDate),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.xs,
                              children: <Widget>[
                                Chip(
                                  label: Text(
                                      '${report.biomarkerCount} biomarkers'),
                                ),
                                Chip(label: Text(report.reportUuid)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object error, StackTrace stackTrace) => ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: <Widget>[
              EmptyStateCard(
                icon: Icons.refresh_rounded,
                title: 'Report history failed to load',
                description: error.toString(),
                actionLabel: 'Try again',
                onActionPressed:
                    ref.read(reportHistoryViewModelProvider.notifier).reload,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
