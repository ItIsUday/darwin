import 'package:darwin_mobile_app/app/providers/app_providers.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_detail.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';
import 'package:darwin_mobile_app/features/reports/domain/repositories/reports_repository.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/selected_pdf_file.dart';
import 'package:darwin_mobile_app/features/reports/presentation/viewmodels/report_history_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeReportsRepository implements ReportsRepository {
  List<LabReportSummary> history = const <LabReportSummary>[];
  int fetchReportHistoryCallCount = 0;

  @override
  Future<void> deleteReport(int reportId) async {}

  @override
  Future<LabReportDetail?> fetchReportDetail(int reportId) async {
    return null;
  }

  @override
  Future<List<LabReportSummary>> fetchReportHistory() async {
    fetchReportHistoryCallCount += 1;
    return history;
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
  late FakeReportsRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeReportsRepository();
    container = ProviderContainer(
      overrides: <Override>[
        reportsRepositoryProvider.overrideWithValue(repository),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('loads report history from the repository', () async {
    repository.history = <LabReportSummary>[
      LabReportSummary(
        id: 1,
        reportUuid: 'report-001',
        labName: 'Darwin Diagnostics',
        reportDate: DateTime.utc(2026, 3, 29),
        createdAt: DateTime.utc(2026, 3, 29),
        updatedAt: DateTime.utc(2026, 3, 29),
        biomarkerCount: 3,
      ),
    ];

    final history = await container.read(reportHistoryViewModelProvider.future);

    expect(history, hasLength(1));
    expect(history.single.reportUuid, 'report-001');
    expect(repository.fetchReportHistoryCallCount, 1);
  });

  test('reload refreshes the provider state', () async {
    repository.history = <LabReportSummary>[
      LabReportSummary(
        id: 1,
        reportUuid: 'report-001',
        labName: 'Initial Lab',
        reportDate: DateTime.utc(2026, 3, 29),
        createdAt: DateTime.utc(2026, 3, 29),
        updatedAt: DateTime.utc(2026, 3, 29),
        biomarkerCount: 1,
      ),
    ];

    await container.read(reportHistoryViewModelProvider.future);

    repository.history = <LabReportSummary>[
      LabReportSummary(
        id: 2,
        reportUuid: 'report-002',
        labName: 'Updated Lab',
        reportDate: DateTime.utc(2026, 3, 30),
        createdAt: DateTime.utc(2026, 3, 30),
        updatedAt: DateTime.utc(2026, 3, 30),
        biomarkerCount: 2,
      ),
    ];

    await container.read(reportHistoryViewModelProvider.notifier).reload();

    final AsyncValue<List<LabReportSummary>> state =
        container.read(reportHistoryViewModelProvider);
    expect(state.requireValue.single.reportUuid, 'report-002');
    expect(repository.fetchReportHistoryCallCount, 2);
  });
}
