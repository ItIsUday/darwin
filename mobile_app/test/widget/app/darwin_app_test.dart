import 'package:darwin_mobile_app/app/app.dart';
import 'package:darwin_mobile_app/app/providers/app_providers.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_detail.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/selected_pdf_file.dart';
import 'package:darwin_mobile_app/features/reports/domain/repositories/reports_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeReportsRepository implements ReportsRepository {
  @override
  Future<void> deleteReport(int reportId) async {}

  @override
  Future<LabReportDetail?> fetchReportDetail(int reportId) async => null;

  @override
  Future<List<LabReportSummary>> fetchReportHistory() async =>
      const <LabReportSummary>[];

  @override
  Future<int> importPdfReport(SelectedPdfFile file) {
    throw UnimplementedError();
  }

  @override
  Future<int> saveImportedReport(ImportedLabReportDraft draft) {
    throw UnimplementedError();
  }
}

void main() {
  testWidgets('wraps the app in a SelectionArea', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          reportsRepositoryProvider.overrideWithValue(FakeReportsRepository()),
        ],
        child: const DarwinApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(SelectionArea), findsOneWidget);
  });
}
