import 'package:darwin_mobile_app/app/providers/app_providers.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final reportHistoryViewModelProvider =
    AsyncNotifierProvider<ReportHistoryViewModel, List<LabReportSummary>>(
  ReportHistoryViewModel.new,
);

class ReportHistoryViewModel extends AsyncNotifier<List<LabReportSummary>> {
  @override
  Future<List<LabReportSummary>> build() {
    return ref.read(reportsRepositoryProvider).fetchReportHistory();
  }

  Future<void> reload() async {
    state = const AsyncLoading<List<LabReportSummary>>();
    state = await AsyncValue.guard(
      () => ref.read(reportsRepositoryProvider).fetchReportHistory(),
    );
  }
}
