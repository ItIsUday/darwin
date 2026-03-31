import 'package:darwin_mobile_app/app/providers/app_providers.dart';
import 'package:darwin_mobile_app/features/dashboard/presentation/viewmodels/dashboard_viewmodel.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/biomarker_result.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_detail.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/reference_range.dart';
import 'package:darwin_mobile_app/features/reports/domain/repositories/reports_repository.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/selected_pdf_file.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeReportsRepository implements ReportsRepository {
  FakeReportsRepository({
    required this.history,
    required this.details,
  });

  final List<LabReportSummary> history;
  final Map<int, LabReportDetail> details;

  @override
  Future<void> deleteReport(int reportId) async {}

  @override
  Future<LabReportDetail?> fetchReportDetail(int reportId) async =>
      details[reportId];

  @override
  Future<List<LabReportSummary>> fetchReportHistory() async => history;

  @override
  Future<int> saveImportedReport(ImportedLabReportDraft draft) {
    throw UnimplementedError();
  }

  @override
  Future<int> importPdfReport(SelectedPdfFile file) {
    throw UnimplementedError();
  }
}

void main() {
  test('builds dashboard metrics and trend series from repository data',
      () async {
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        reportsRepositoryProvider.overrideWithValue(
          FakeReportsRepository(
            history: <LabReportSummary>[
              LabReportSummary(
                id: 2,
                reportUuid: 'newest',
                labName: 'Northline Diagnostics',
                reportDate: DateTime.utc(2026, 3, 29),
                createdAt: DateTime.utc(2026, 3, 29),
                updatedAt: DateTime.utc(2026, 3, 29),
                biomarkerCount: 2,
              ),
              LabReportSummary(
                id: 1,
                reportUuid: 'older',
                labName: 'Northline Diagnostics',
                reportDate: DateTime.utc(2026, 2, 10),
                createdAt: DateTime.utc(2026, 2, 10),
                updatedAt: DateTime.utc(2026, 2, 10),
                biomarkerCount: 2,
              ),
            ],
            details: <int, LabReportDetail>{
              2: LabReportDetail(
                id: 2,
                reportUuid: 'newest',
                labName: 'Northline Diagnostics',
                reportDate: DateTime.utc(2026, 3, 29),
                sourceFilePath: '/tmp/newest.pdf',
                createdAt: DateTime.utc(2026, 3, 29),
                updatedAt: DateTime.utc(2026, 3, 29),
                biomarkerResults: const <BiomarkerResult>[
                  BiomarkerResult(
                    id: 22,
                    biomarkerKey: 'hemoglobin',
                    displayName: 'Hemoglobin',
                    valueNumeric: 13.2,
                    valueText: '13.2',
                    unit: 'g/dL',
                    rawStatus: 'normal',
                    effectiveReferenceRange: ReferenceRange(
                      biomarkerKey: 'hemoglobin',
                      displayName: 'Hemoglobin',
                      rawText: '12.4 - 16.2',
                      lowerBound: 12.4,
                      upperBound: 16.2,
                    ),
                  ),
                  BiomarkerResult(
                    id: 23,
                    biomarkerKey: 'glucose',
                    displayName: 'Glucose',
                    valueNumeric: 92,
                    valueText: '92',
                    unit: 'mg/dL',
                    rawStatus: 'normal',
                  ),
                ],
              ),
              1: LabReportDetail(
                id: 1,
                reportUuid: 'older',
                labName: 'Northline Diagnostics',
                reportDate: DateTime.utc(2026, 2, 10),
                sourceFilePath: '/tmp/older.pdf',
                createdAt: DateTime.utc(2026, 2, 10),
                updatedAt: DateTime.utc(2026, 2, 10),
                biomarkerResults: const <BiomarkerResult>[
                  BiomarkerResult(
                    id: 11,
                    biomarkerKey: 'hemoglobin',
                    displayName: 'Hemoglobin',
                    valueNumeric: 12.1,
                    valueText: '12.1',
                    unit: 'g/dL',
                    rawStatus: 'low',
                  ),
                  BiomarkerResult(
                    id: 12,
                    biomarkerKey: 'glucose',
                    displayName: 'Glucose',
                    valueNumeric: 104,
                    valueText: '104',
                    unit: 'mg/dL',
                    rawStatus: 'high',
                  ),
                ],
              ),
            },
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final snapshot = await container.read(dashboardViewModelProvider.future);

    expect(snapshot.metrics, hasLength(3));
    expect(snapshot.trendSeries, hasLength(2));
    expect(snapshot.trendSeries.first.displayName, 'Hemoglobin');
    expect(snapshot.trendSeries.first.points, hasLength(2));
  });
}
