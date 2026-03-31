import 'package:darwin_mobile_app/app/providers/app_providers.dart';
import 'package:darwin_mobile_app/features/reports/data/services/report_pdf_picker.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_detail.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';
import 'package:darwin_mobile_app/features/reports/domain/repositories/reports_repository.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/selected_pdf_file.dart';
import 'package:darwin_mobile_app/features/reports/presentation/views/report_import_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:typed_data';

import '../../../helpers/pump_app.dart';

class FakeImportRepository implements ReportsRepository {
  int nextId = 41;
  ImportedLabReportDraft? lastSavedDraft;
  SelectedPdfFile? lastImportedFile;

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

  @override
  Future<int> importPdfReport(SelectedPdfFile file) async {
    lastImportedFile = file;
    return nextId++;
  }
}

class FakeReportPdfPicker implements ReportPdfPicker {
  FakeReportPdfPicker(this.selectedFile);

  final SelectedPdfFile? selectedFile;

  @override
  Future<SelectedPdfFile?> pickPdf() async => selectedFile;
}

void main() {
  testWidgets('importing a selected PDF calls the repository', (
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
        reportPdfPickerProvider.overrideWithValue(
          FakeReportPdfPicker(
            SelectedPdfFile(
              filename: 'cbc.pdf',
              bytes: Uint8List.fromList(const <int>[1, 2, 3]),
              path: '/tmp/cbc.pdf',
            ),
          ),
        ),
      ],
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose PDF report'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(repository.lastImportedFile?.filename, 'cbc.pdf');
    expect(openedReportId, 41);
    expect(find.text('PDF report imported locally.'), findsOneWidget);
  });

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
        reportPdfPickerProvider.overrideWithValue(FakeReportPdfPicker(null)),
      ],
    );

    await tester.pumpAndSettle();
    final Finder demoButton =
        find.widgetWithText(FilledButton, 'Import single demo');
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(demoButton);
    await tester.pump();
    await tester.pumpAndSettle();

    expect(repository.lastSavedDraft, isNotNull);
    expect(openedReportId, 41);
    expect(find.text('Demo report imported locally.'), findsOneWidget);
  });
}
