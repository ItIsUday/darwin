import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_detail.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/lab_report_summary.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/selected_pdf_file.dart';

abstract class ReportsRepository {
  Future<int> saveImportedReport(ImportedLabReportDraft draft);

  Future<int> importPdfReport(SelectedPdfFile file);

  Future<List<LabReportSummary>> fetchReportHistory();

  Future<LabReportDetail?> fetchReportDetail(int reportId);

  Future<void> deleteReport(int reportId);
}
