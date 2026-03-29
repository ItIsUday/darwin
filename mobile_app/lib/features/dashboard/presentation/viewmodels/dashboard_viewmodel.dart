import 'package:collection/collection.dart';
import 'package:darwin_mobile_app/app/providers/app_providers.dart';
import 'package:darwin_mobile_app/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/biomarker_result.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_detail.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dashboardViewModelProvider =
    AsyncNotifierProvider<DashboardViewModel, DashboardSnapshot>(
  DashboardViewModel.new,
);

class DashboardViewModel extends AsyncNotifier<DashboardSnapshot> {
  @override
  Future<DashboardSnapshot> build() {
    return _loadSnapshot();
  }

  Future<void> reload() async {
    state = const AsyncLoading<DashboardSnapshot>();
    state = await AsyncValue.guard(_loadSnapshot);
  }

  Future<DashboardSnapshot> _loadSnapshot() async {
    final reportsRepository = ref.read(reportsRepositoryProvider);
    final List<LabReportSummary> history =
        await reportsRepository.fetchReportHistory();

    if (history.isEmpty) {
      return const DashboardSnapshot(
        metrics: <DashboardMetric>[],
        recentReports: <LabReportSummary>[],
        trendSeries: <BiomarkerTrendSeries>[],
      );
    }

    final List<LabReportDetail> details = (await Future.wait(
      history.map(
        (LabReportSummary report) =>
            reportsRepository.fetchReportDetail(report.id),
      ),
    ))
        .whereType<LabReportDetail>()
        .toList(growable: false);

    final int abnormalCount = details.isEmpty
        ? 0
        : details.first.biomarkerResults
            .where(
                (BiomarkerResult biomarker) => _isAbnormal(biomarker.rawStatus))
            .length;
    final int uniqueBiomarkerCount = details
        .expand((LabReportDetail detail) => detail.biomarkerResults)
        .map((BiomarkerResult biomarker) => biomarker.biomarkerKey)
        .toSet()
        .length;

    return DashboardSnapshot(
      latestReportLabel: history.first.labName ?? history.first.reportUuid,
      metrics: <DashboardMetric>[
        DashboardMetric(
          label: 'Reports',
          value: '${history.length}',
          supportingText: 'Local records stored on-device',
        ),
        DashboardMetric(
          label: 'Tracked biomarkers',
          value: '$uniqueBiomarkerCount',
          supportingText: 'Unique markers across saved reports',
        ),
        DashboardMetric(
          label: 'Latest alerts',
          value: '$abnormalCount',
          supportingText: 'Flagged markers in the newest report',
        ),
      ],
      recentReports: history.take(4).toList(growable: false),
      trendSeries: _buildTrendSeries(details),
    );
  }

  List<BiomarkerTrendSeries> _buildTrendSeries(List<LabReportDetail> details) {
    final Map<String, _TrendAccumulator> groupedSeries =
        <String, _TrendAccumulator>{};

    for (final LabReportDetail detail in details.reversed) {
      for (final BiomarkerResult biomarker in detail.biomarkerResults) {
        final double? numericValue = biomarker.valueNumeric;
        if (numericValue == null) {
          continue;
        }

        final _TrendAccumulator accumulator = groupedSeries.putIfAbsent(
          biomarker.biomarkerKey,
          () => _TrendAccumulator(
            biomarkerKey: biomarker.biomarkerKey,
            displayName: biomarker.displayName,
            unitLabel: biomarker.unit,
          ),
        );
        accumulator.points.add(
          BiomarkerTrendPoint(
            reportDate: detail.reportDate,
            reportId: detail.id,
            value: numericValue,
            valueLabel: biomarker.valueText ?? numericValue.toStringAsFixed(1),
          ),
        );
        accumulator.latestStatus = biomarker.rawStatus;
      }
    }

    final List<BiomarkerTrendSeries> series = groupedSeries.values
        .map((accumulator) => accumulator.build())
        .sortedBy<num>((BiomarkerTrendSeries item) => -item.points.length)
        .toList(growable: false);

    return series.take(4).toList(growable: false);
  }

  bool _isAbnormal(String? status) {
    final String normalized = (status ?? '').trim().toLowerCase();
    if (normalized.isEmpty) {
      return false;
    }

    return normalized != 'normal' && normalized != 'in range';
  }
}

class _TrendAccumulator {
  _TrendAccumulator({
    required this.biomarkerKey,
    required this.displayName,
    required this.unitLabel,
  });

  final String biomarkerKey;
  final String displayName;
  final String? unitLabel;
  final List<BiomarkerTrendPoint> points = <BiomarkerTrendPoint>[];
  String? latestStatus;

  BiomarkerTrendSeries build() {
    final List<BiomarkerTrendPoint> sortedPoints = points
        .sortedBy<DateTime>((BiomarkerTrendPoint item) => item.reportDate)
        .toList(growable: false);
    final BiomarkerTrendPoint latestPoint = sortedPoints.last;
    final double? deltaFromPrevious = sortedPoints.length < 2
        ? null
        : latestPoint.value - sortedPoints[sortedPoints.length - 2].value;

    return BiomarkerTrendSeries(
      biomarkerKey: biomarkerKey,
      displayName: displayName,
      unitLabel: unitLabel,
      points: sortedPoints,
      latestValueLabel: latestPoint.valueLabel,
      latestStatus: latestStatus,
      deltaFromPrevious: deltaFromPrevious,
    );
  }
}
