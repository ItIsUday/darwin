import 'package:darwin_mobile_app/app/theme/app_colors.dart';
import 'package:darwin_mobile_app/app/theme/app_spacing.dart';
import 'package:darwin_mobile_app/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:darwin_mobile_app/features/dashboard/presentation/viewmodels/dashboard_viewmodel.dart';
import 'package:darwin_mobile_app/features/dashboard/presentation/widgets/trend_chart_card.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';
import 'package:darwin_mobile_app/shared/widgets/empty_state_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({
    required this.onOpenReport,
    required this.onJumpToImport,
    super.key,
  });

  final ValueChanged<int> onOpenReport;
  final VoidCallback onJumpToImport;

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  int _selectedSeriesIndex = 0;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<DashboardSnapshot> snapshot =
        ref.watch(dashboardViewModelProvider);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => ref.read(dashboardViewModelProvider.notifier).reload(),
        child: snapshot.when(
          data: (DashboardSnapshot data) {
            if (!data.hasData) {
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: <Widget>[
                  _HeroCard(
                    title: 'Vital tracking, without cloud drift.',
                    subtitle:
                        'Import your first report to unlock trend graphs, recent alerts, and local history.',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  EmptyStateCard(
                    icon: Icons.upload_file_rounded,
                    title: 'No reports imported yet',
                    description:
                        'The first import populates local storage immediately, then the dashboard starts surfacing trend movement over time.',
                    actionLabel: 'Load demo report',
                    onActionPressed: widget.onJumpToImport,
                  ),
                ],
              );
            }

            if (_selectedSeriesIndex >= data.trendSeries.length) {
              _selectedSeriesIndex = 0;
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                96,
              ),
              children: <Widget>[
                _HeroCard(
                  title: 'Your latest lab rhythm',
                  subtitle:
                      'Newest source: ${data.latestReportLabel ?? 'recent import'}',
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: data.metrics
                      .map((DashboardMetric metric) =>
                          _MetricCard(metric: metric))
                      .toList(growable: false),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (data.trendSeries.isNotEmpty) ...<Widget>[
                  Text('Trend focus', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.sm),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: data.trendSeries.asMap().entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.xs),
                          child: ChoiceChip(
                            label: Text(entry.value.displayName),
                            selected: entry.key == _selectedSeriesIndex,
                            onSelected: (_) {
                              setState(() {
                                _selectedSeriesIndex = entry.key;
                              });
                            },
                          ),
                        );
                      }).toList(growable: false),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TrendChartCard(
                      series: data.trendSeries[_selectedSeriesIndex]),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Text('Recent reports', style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.sm),
                ...data.recentReports.map(
                  (LabReportSummary report) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _RecentReportCard(
                      report: report,
                      onTap: () => widget.onOpenReport(report.id),
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object error, StackTrace stackTrace) {
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: <Widget>[
                EmptyStateCard(
                  icon: Icons.refresh_rounded,
                  title: 'Dashboard failed to load',
                  description: error.toString(),
                  actionLabel: 'Try again',
                  onActionPressed:
                      ref.read(dashboardViewModelProvider.notifier).reload,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          colors: <Color>[
            Color(0xFF12433F),
            Color(0xFF1D665F),
            Color(0xFFD06C47),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Darwin Local Lab Tracker',
              style: theme.textTheme.labelLarge?.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            style: theme.textTheme.displaySmall?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            subtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: Colors.white.withOpacity(0.88),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.metric,
  });

  final DashboardMetric metric;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return SizedBox(
      width: 170,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(metric.label, style: theme.textTheme.labelMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(metric.value, style: theme.textTheme.headlineMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(metric.supportingText, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentReportCard extends StatelessWidget {
  const _RecentReportCard({
    required this.report,
    required this.onTap,
  });

  final LabReportSummary report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final DateTime date = report.reportDate;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: AppColors.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.biotech_outlined,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      report.labName ?? report.reportUuid,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${_month(date.month)} ${date.day}, ${date.year} · ${report.biomarkerCount} biomarkers',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  String _month(int month) {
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
    return months[month - 1];
  }
}
