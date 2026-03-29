import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';

class DashboardMetric {
  const DashboardMetric({
    required this.label,
    required this.value,
    required this.supportingText,
  });

  final String label;
  final String value;
  final String supportingText;
}

class BiomarkerTrendPoint {
  const BiomarkerTrendPoint({
    required this.reportDate,
    required this.reportId,
    required this.value,
    required this.valueLabel,
  });

  final DateTime reportDate;
  final int reportId;
  final double value;
  final String valueLabel;
}

class BiomarkerTrendSeries {
  const BiomarkerTrendSeries({
    required this.biomarkerKey,
    required this.displayName,
    required this.unitLabel,
    required this.points,
    required this.latestValueLabel,
    required this.latestStatus,
    this.deltaFromPrevious,
  });

  final String biomarkerKey;
  final String displayName;
  final String? unitLabel;
  final List<BiomarkerTrendPoint> points;
  final String latestValueLabel;
  final String? latestStatus;
  final double? deltaFromPrevious;
}

class DashboardSnapshot {
  const DashboardSnapshot({
    required this.metrics,
    required this.recentReports,
    required this.trendSeries,
    this.latestReportLabel,
  });

  final List<DashboardMetric> metrics;
  final List<LabReportSummary> recentReports;
  final List<BiomarkerTrendSeries> trendSeries;
  final String? latestReportLabel;

  bool get hasData => recentReports.isNotEmpty;
}
