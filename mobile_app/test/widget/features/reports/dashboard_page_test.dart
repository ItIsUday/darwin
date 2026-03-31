import 'package:darwin_mobile_app/app/providers/app_providers.dart';
import 'package:darwin_mobile_app/features/dashboard/presentation/views/dashboard_page.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/biomarker_result.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_detail.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';
import 'package:darwin_mobile_app/features/reports/domain/repositories/reports_repository.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/selected_pdf_file.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';

class FakeReportsRepository implements ReportsRepository {
  FakeReportsRepository({
    required this.history,
    required this.detailsById,
  });

  final List<LabReportSummary> history;
  final Map<int, LabReportDetail> detailsById;

  @override
  Future<void> deleteReport(int reportId) async {}

  @override
  Future<LabReportDetail?> fetchReportDetail(int reportId) async =>
      detailsById[reportId];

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
  testWidgets('shows empty state when no reports exist',
      (WidgetTester tester) async {
    await tester.pumpDarwinApp(
      DashboardPage(
        onOpenReport: (_) {},
        onJumpToImport: () {},
      ),
      overrides: <Override>[
        reportsRepositoryProvider.overrideWithValue(
          FakeReportsRepository(
              history: const <LabReportSummary>[], detailsById: const {}),
        ),
      ],
    );

    await tester.pumpAndSettle();

    expect(find.text('No reports imported yet'), findsOneWidget);
    expect(find.text('Load demo report'), findsOneWidget);
  });

  testWidgets('renders trend content when reports exist',
      (WidgetTester tester) async {
    await tester.pumpDarwinApp(
      DashboardPage(
        onOpenReport: (_) {},
        onJumpToImport: () {},
      ),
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
                biomarkerCount: 1,
              ),
              LabReportSummary(
                id: 1,
                reportUuid: 'older',
                labName: 'Northline Diagnostics',
                reportDate: DateTime.utc(2026, 2, 20),
                createdAt: DateTime.utc(2026, 2, 20),
                updatedAt: DateTime.utc(2026, 2, 20),
                biomarkerCount: 1,
              ),
            ],
            detailsById: <int, LabReportDetail>{
              2: LabReportDetail(
                id: 2,
                reportUuid: 'newest',
                labName: 'Northline Diagnostics',
                reportDate: DateTime.utc(2026, 3, 29),
                sourceFilePath: null,
                createdAt: DateTime.utc(2026, 3, 29),
                updatedAt: DateTime.utc(2026, 3, 29),
                biomarkerResults: const <BiomarkerResult>[
                  BiomarkerResult(
                    id: 2,
                    biomarkerKey: 'hemoglobin',
                    displayName: 'Hemoglobin',
                    valueNumeric: 13.2,
                    valueText: '13.2',
                    unit: 'g/dL',
                    rawStatus: 'normal',
                  ),
                ],
              ),
              1: LabReportDetail(
                id: 1,
                reportUuid: 'older',
                labName: 'Northline Diagnostics',
                reportDate: DateTime.utc(2026, 2, 20),
                sourceFilePath: null,
                createdAt: DateTime.utc(2026, 2, 20),
                updatedAt: DateTime.utc(2026, 2, 20),
                biomarkerResults: const <BiomarkerResult>[
                  BiomarkerResult(
                    id: 1,
                    biomarkerKey: 'hemoglobin',
                    displayName: 'Hemoglobin',
                    valueNumeric: 12.1,
                    valueText: '12.1',
                    unit: 'g/dL',
                    rawStatus: 'low',
                  ),
                ],
              ),
            },
          ),
        ),
      ],
    );

    await tester.pumpAndSettle();

    expect(find.text('Trend focus'), findsOneWidget);
    expect(find.text('Hemoglobin'), findsWidgets);
  });
}
