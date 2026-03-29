import 'package:darwin_mobile_app/app/providers/app_providers.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_detail.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';
import 'package:darwin_mobile_app/features/reports/domain/repositories/reports_repository.dart';
import 'package:darwin_mobile_app/features/reports/presentation/viewmodels/report_import_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeReportsRepository implements ReportsRepository {
  int? nextSavedReportId;
  Object? nextSaveError;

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
}

void main() {
  late FakeReportsRepository repository;
  late ProviderContainer container;
  late ImportedLabReportDraft reportDraft;

  setUp(() {
    repository = FakeReportsRepository();
    container = ProviderContainer(
      overrides: <Override>[
        reportsRepositoryProvider.overrideWithValue(repository),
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
}
