import 'package:darwin_mobile_app/app/providers/app_providers.dart';
import 'package:darwin_mobile_app/features/dashboard/presentation/viewmodels/dashboard_viewmodel.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';
import 'package:darwin_mobile_app/features/reports/presentation/viewmodels/report_detail_viewmodel.dart';
import 'package:darwin_mobile_app/features/reports/presentation/viewmodels/report_history_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final reportImportViewModelProvider =
    NotifierProvider<ReportImportViewModel, ReportImportState>(
  ReportImportViewModel.new,
);

class ReportImportState {
  const ReportImportState({
    required this.isSaving,
    this.savedReportId,
    this.errorMessage,
  });

  final bool isSaving;
  final int? savedReportId;
  final String? errorMessage;

  ReportImportState copyWith({
    bool? isSaving,
    Object? savedReportId = _sentinel,
    Object? errorMessage = _sentinel,
  }) {
    return ReportImportState(
      isSaving: isSaving ?? this.isSaving,
      savedReportId: identical(savedReportId, _sentinel)
          ? this.savedReportId
          : savedReportId as int?,
      errorMessage: identical(errorMessage, _sentinel)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }

  static const Object _sentinel = Object();
}

class ReportImportViewModel extends Notifier<ReportImportState> {
  @override
  ReportImportState build() {
    return const ReportImportState(isSaving: false);
  }

  Future<int?> saveImportedReport(ImportedLabReportDraft draft) async {
    state = state.copyWith(
      isSaving: true,
      savedReportId: null,
      errorMessage: null,
    );

    try {
      final int reportId =
          await ref.read(reportsRepositoryProvider).saveImportedReport(draft);
      ref.invalidate(dashboardViewModelProvider);
      ref.invalidate(reportHistoryViewModelProvider);
      ref.invalidate(reportDetailViewModelProvider(reportId));
      state = state.copyWith(
        isSaving: false,
        savedReportId: reportId,
        errorMessage: null,
      );
      return reportId;
    } catch (error) {
      state = state.copyWith(
        isSaving: false,
        savedReportId: null,
        errorMessage: error.toString(),
      );
      return null;
    }
  }

  Future<int?> importPdfReport() async {
    state = state.copyWith(
      isSaving: true,
      savedReportId: null,
      errorMessage: null,
    );

    try {
      final selectedFile = await ref.read(reportPdfPickerProvider).pickPdf();
      if (selectedFile == null) {
        state = state.copyWith(
          isSaving: false,
          savedReportId: null,
          errorMessage: null,
        );
        return null;
      }

      final int reportId = await ref
          .read(reportsRepositoryProvider)
          .importPdfReport(selectedFile);
      ref.invalidate(dashboardViewModelProvider);
      ref.invalidate(reportHistoryViewModelProvider);
      ref.invalidate(reportDetailViewModelProvider(reportId));
      state = state.copyWith(
        isSaving: false,
        savedReportId: reportId,
        errorMessage: null,
      );
      return reportId;
    } catch (error) {
      state = state.copyWith(
        isSaving: false,
        savedReportId: null,
        errorMessage: error.toString(),
      );
      return null;
    }
  }

  void reset() {
    state = const ReportImportState(isSaving: false);
  }
}
