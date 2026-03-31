import 'package:darwin_mobile_app/core/database/app_database.dart';
import 'package:darwin_mobile_app/core/services/standard_reference_range_lookup.dart';
import 'package:darwin_mobile_app/features/reports/data/datasources/reports_local_datasource.dart';
import 'package:darwin_mobile_app/features/reports/data/datasources/reports_remote_datasource.dart';
import 'package:darwin_mobile_app/features/reports/data/repositories/reports_repository_impl.dart';
import 'package:darwin_mobile_app/features/reports/data/services/report_pdf_picker.dart';
import 'package:darwin_mobile_app/features/reports/domain/repositories/reports_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appDatabaseProvider = Provider<AppDatabase>((Ref ref) {
  return AppDatabase();
});

final reportsLocalDataSourceProvider =
    Provider<ReportsLocalDataSource>((Ref ref) {
  return ReportsLocalDataSource(
    appDatabase: ref.watch(appDatabaseProvider),
  );
});

final reportsRemoteDataSourceProvider =
    Provider<ReportsRemoteDataSource>((Ref ref) {
  return ReportsRemoteDataSource();
});

final reportPdfPickerProvider = Provider<ReportPdfPicker>((Ref ref) {
  return const LocalReportPdfPicker();
});

final standardReferenceRangeLookupProvider =
    Provider<StandardReferenceRangeLookup>((Ref ref) {
  return const StandardReferenceRangeLookup();
});

final reportsRepositoryProvider = Provider<ReportsRepository>((Ref ref) {
  return ReportsRepositoryImpl(
    localDataSource: ref.watch(reportsLocalDataSourceProvider),
    remoteDataSource: ref.watch(reportsRemoteDataSourceProvider),
    standardReferenceRangeLookup:
        ref.watch(standardReferenceRangeLookupProvider),
  );
});
