import 'package:darwin_mobile_app/app/providers/app_providers.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/biomarker_result.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_detail.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/reference_range.dart';
import 'package:darwin_mobile_app/features/reports/domain/repositories/reports_repository.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/selected_pdf_file.dart';
import 'package:darwin_mobile_app/features/reports/presentation/views/report_detail_page.dart';
import 'package:darwin_mobile_app/features/reports/presentation/widgets/reference_range_rail.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';

class FakeReportsRepository implements ReportsRepository {
  FakeReportsRepository({
    required this.detail,
  });

  final LabReportDetail detail;

  @override
  Future<void> deleteReport(int reportId) async {}

  @override
  Future<LabReportDetail?> fetchReportDetail(int reportId) async {
    return reportId == detail.id ? detail : null;
  }

  @override
  Future<List<LabReportSummary>> fetchReportHistory() async {
    return <LabReportSummary>[];
  }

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
  testWidgets('shows per-biomarker range rail and no mixed biomarker chart',
      (WidgetTester tester) async {
    await tester.pumpDarwinApp(
      const ReportDetailPage(reportId: 1),
      overrides: <Override>[
        reportsRepositoryProvider.overrideWithValue(
          FakeReportsRepository(
            detail: LabReportDetail(
              id: 1,
              reportUuid: 'report-1',
              labName: 'Northline Diagnostics',
              reportDate: DateTime.utc(2026, 3, 29),
              sourceFilePath: null,
              createdAt: DateTime.utc(2026, 3, 29),
              updatedAt: DateTime.utc(2026, 3, 29),
              biomarkerResults: const <BiomarkerResult>[
                BiomarkerResult(
                  id: 1,
                  biomarkerKey: 'hemoglobin',
                  displayName: 'Hemoglobin',
                  valueNumeric: 13.8,
                  valueText: '13.8',
                  unit: 'g/dL',
                  rawStatus: 'normal',
                  effectiveReferenceRange: ReferenceRange(
                    biomarkerKey: 'hemoglobin',
                    displayName: 'Hemoglobin',
                    rawText: '12.0 - 16.0',
                    lowerBound: 12,
                    upperBound: 16,
                    origin: ReferenceRangeOrigin.reportSpecific,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    await tester.pumpAndSettle();

    expect(find.text('Biomarker readings'), findsOneWidget);
    expect(find.byType(ReferenceRangeRail), findsOneWidget);
    expect(find.text('Numeric markers'), findsNothing);
  });
}
