import 'package:darwin_mobile_app/app/providers/app_providers.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_detail.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';
import 'package:darwin_mobile_app/features/reports/domain/repositories/reports_repository.dart';
import 'package:darwin_mobile_app/features/reports/presentation/views/report_import_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';

class FakeImportRepository implements ReportsRepository {
  int nextId = 41;
  ImportedLabReportDraft? lastSavedDraft;

  @override
  Future<void> deleteReport(int reportId) async {}

  @override
  Future<LabReportDetail?> fetchReportDetail(int reportId) async => null;

  @override
  Future<List<LabReportSummary>> fetchReportHistory() async =>
      const <LabReportSummary>[];

  @override
  Future<int> saveImportedReport(ImportedLabReportDraft draft) async {
    lastSavedDraft = draft;
    return nextId++;
  }
}

void main() {
  testWidgets('importing a single demo report calls the repository', (
    WidgetTester tester,
  ) async {
    final FakeImportRepository repository = FakeImportRepository();
    int? openedReportId;

    await tester.pumpDarwinApp(
      ReportImportPage(
        onOpenReport: (int reportId) {
          openedReportId = reportId;
        },
      ),
      overrides: <Override>[
        reportsRepositoryProvider.overrideWithValue(repository),
      ],
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('Import single demo'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(repository.lastSavedDraft, isNotNull);
    expect(openedReportId, 41);
    expect(find.text('Demo report imported locally.'), findsOneWidget);
  });
}
