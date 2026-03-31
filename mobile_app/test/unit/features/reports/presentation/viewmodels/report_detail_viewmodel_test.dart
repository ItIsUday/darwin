import 'package:darwin_mobile_app/app/providers/app_providers.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_detail.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';
import 'package:darwin_mobile_app/features/reports/domain/repositories/reports_repository.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/selected_pdf_file.dart';
import 'package:darwin_mobile_app/features/reports/presentation/viewmodels/report_detail_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeReportsRepository implements ReportsRepository {
  final Map<int, LabReportDetail?> detailsById = <int, LabReportDetail?>{};
  int fetchReportDetailCallCount = 0;

  @override
  Future<void> deleteReport(int reportId) async {}

  @override
  Future<LabReportDetail?> fetchReportDetail(int reportId) async {
    fetchReportDetailCallCount += 1;
    return detailsById[reportId];
  }

  @override
  Future<List<LabReportSummary>> fetchReportHistory() async {
    return const <LabReportSummary>[];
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

  test('loads report detail for the requested id', () async {
    repository.detailsById[7] = LabReportDetail(
      id: 7,
      reportUuid: 'report-007',
      labName: 'Detail Lab',
      reportDate: DateTime.utc(2026, 3, 29),
      sourceFilePath: '/tmp/report-007.pdf',
      createdAt: DateTime.utc(2026, 3, 29),
      updatedAt: DateTime.utc(2026, 3, 29),
      biomarkerResults: const [],
    );

    final detail =
        await container.read(reportDetailViewModelProvider(7).future);

    expect(detail, isNotNull);
    expect(detail!.reportUuid, 'report-007');
    expect(repository.fetchReportDetailCallCount, 1);
  });

  test('reload refreshes report detail state', () async {
    repository.detailsById[9] = LabReportDetail(
      id: 9,
      reportUuid: 'report-009',
      labName: 'Initial Lab',
      reportDate: DateTime.utc(2026, 3, 29),
      sourceFilePath: null,
      createdAt: DateTime.utc(2026, 3, 29),
      updatedAt: DateTime.utc(2026, 3, 29),
      biomarkerResults: const [],
    );

    await container.read(reportDetailViewModelProvider(9).future);

    repository.detailsById[9] = LabReportDetail(
      id: 9,
      reportUuid: 'report-009',
      labName: 'Updated Lab',
      reportDate: DateTime.utc(2026, 3, 29),
      sourceFilePath: null,
      createdAt: DateTime.utc(2026, 3, 29),
      updatedAt: DateTime.utc(2026, 3, 30),
      biomarkerResults: const [],
    );

    await container.read(reportDetailViewModelProvider(9).notifier).reload();

    final AsyncValue<LabReportDetail?> state =
        container.read(reportDetailViewModelProvider(9));
    expect(state.requireValue!.labName, 'Updated Lab');
    expect(repository.fetchReportDetailCallCount, 2);
  });
}
