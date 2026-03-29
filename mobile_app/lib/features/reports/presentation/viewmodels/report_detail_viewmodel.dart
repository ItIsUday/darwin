import 'package:darwin_mobile_app/app/providers/app_providers.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_detail.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final reportDetailViewModelProvider =
    AsyncNotifierProviderFamily<ReportDetailViewModel, LabReportDetail?, int>(
  ReportDetailViewModel.new,
);

class ReportDetailViewModel extends FamilyAsyncNotifier<LabReportDetail?, int> {
  late int _reportId;

  @override
  Future<LabReportDetail?> build(int arg) {
    _reportId = arg;
    return ref.read(reportsRepositoryProvider).fetchReportDetail(arg);
  }

  Future<void> reload() async {
    state = const AsyncLoading<LabReportDetail?>();
    state = await AsyncValue.guard(
      () => ref.read(reportsRepositoryProvider).fetchReportDetail(_reportId),
    );
  }
}
