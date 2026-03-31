import 'package:darwin_mobile_app/app/providers/app_providers.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_detail.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';
import 'package:darwin_mobile_app/features/reports/domain/repositories/reports_repository.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/selected_pdf_file.dart';
import 'package:darwin_mobile_app/features/reports/data/services/report_pdf_picker.dart';
import 'package:darwin_mobile_app/features/reports/presentation/viewmodels/report_import_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:typed_data';

class FakeReportsRepository implements ReportsRepository {
  int? nextSavedReportId;
  Object? nextSaveError;
  SelectedPdfFile? lastImportedFile;

  @override
  Future<void> deleteReport(int reportId) async {}

  @override
  Future<LabReportDetail?> fetchReportDetail(int reportId) async {
    return null;
  }

  @override
  Future<List<LabReportSummary>> fetchReportHistory() async {
    return const <LabReportSummary>[];
  }

  @override
  Future<int> saveImportedReport(ImportedLabReportDraft draft) async {
    final Object? error = nextSaveError;
    if (error != null) {
      throw error;
    }

    return nextSavedReportId ?? 0;
  }

  @override
  Future<int> importPdfReport(SelectedPdfFile file) async {
    lastImportedFile = file;
    final Object? error = nextSaveError;
    if (error != null) {
      throw error;
    }

    return nextSavedReportId ?? 0;
  }
}

class FakeReportPdfPicker implements ReportPdfPicker {
  SelectedPdfFile? nextFile;

  @override
  Future<SelectedPdfFile?> pickPdf() async => nextFile;
}

void main() {
  late FakeReportsRepository repository;
  late FakeReportPdfPicker picker;
  late ProviderContainer container;
  late ImportedLabReportDraft reportDraft;

  setUp(() {
    repository = FakeReportsRepository();
    picker = FakeReportPdfPicker();
    container = ProviderContainer(
      overrides: <Override>[
        reportsRepositoryProvider.overrideWithValue(repository),
        reportPdfPickerProvider.overrideWithValue(picker),
      ],
    );
    reportDraft = ImportedLabReportDraft(
      reportUuid: 'report-001',
      labName: 'Darwin Diagnostics',
      reportDate: DateTime.utc(2026, 3, 29),
      biomarkers: const <ImportedBiomarkerResultDraft>[
        ImportedBiomarkerResultDraft(
          biomarkerKey: 'hemoglobin',
          displayName: 'Hemoglobin',
          valueNumeric: 12.8,
          valueText: '12.8',
          unit: 'g/dL',
        ),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('saveImportedReport stores success state and saved report id', () async {
    repository.nextSavedReportId = 42;

    final ReportImportViewModel notifier =
        container.read(reportImportViewModelProvider.notifier);
    final Future<int?> saveFuture = notifier.saveImportedReport(reportDraft);

    expect(container.read(reportImportViewModelProvider).isSaving, isTrue);

    final int? savedReportId = await saveFuture;

    expect(savedReportId, 42);
    expect(container.read(reportImportViewModelProvider).isSaving, isFalse);
    expect(container.read(reportImportViewModelProvider).savedReportId, 42);
    expect(container.read(reportImportViewModelProvider).errorMessage, isNull);
  });

  test('saveImportedReport stores an error message when persistence fails',
      () async {
    repository.nextSaveError = StateError('failed to save report');

    final int? savedReportId = await container
        .read(reportImportViewModelProvider.notifier)
        .saveImportedReport(reportDraft);

    expect(savedReportId, isNull);
    expect(container.read(reportImportViewModelProvider).isSaving, isFalse);
    expect(
      container.read(reportImportViewModelProvider).errorMessage,
      contains('failed to save report'),
    );
  });

  test('importPdfReport stores success state and saved report id', () async {
    repository.nextSavedReportId = 7;
    picker.nextFile = SelectedPdfFile(
      filename: 'cbc.pdf',
      bytes: Uint8List.fromList(const <int>[1, 2, 3]),
      path: '/tmp/cbc.pdf',
    );

    final int? savedReportId = await container
        .read(reportImportViewModelProvider.notifier)
        .importPdfReport();

    expect(savedReportId, 7);
    expect(repository.lastImportedFile?.filename, 'cbc.pdf');
    expect(container.read(reportImportViewModelProvider).isSaving, isFalse);
    expect(container.read(reportImportViewModelProvider).savedReportId, 7);
  });

  test('importPdfReport leaves state idle when file selection is canceled',
      () async {
    picker.nextFile = null;

    final int? savedReportId = await container
        .read(reportImportViewModelProvider.notifier)
        .importPdfReport();

    expect(savedReportId, isNull);
    expect(repository.lastImportedFile, isNull);
    expect(container.read(reportImportViewModelProvider).isSaving, isFalse);
    expect(container.read(reportImportViewModelProvider).errorMessage, isNull);
  });
}
