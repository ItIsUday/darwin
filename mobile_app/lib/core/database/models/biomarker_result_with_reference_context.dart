import 'package:darwin_mobile_app/core/database/models/biomarker_result_record.dart';
import 'package:darwin_mobile_app/core/database/models/reference_range_record.dart';
import 'package:darwin_mobile_app/core/database/models/reference_range_source.dart';

class BiomarkerResultWithReferenceContext {
  const BiomarkerResultWithReferenceContext({
    required this.result,
    this.standardReferenceRange,
    this.reportReferenceRange,
    this.effectiveReferenceRange,
    this.effectiveReferenceRangeSource,
  });

  final BiomarkerResultRecord result;
  final ReferenceRangeRecord? standardReferenceRange;
  final ReferenceRangeRecord? reportReferenceRange;
  final ReferenceRangeRecord? effectiveReferenceRange;
  final ReferenceRangeSource? effectiveReferenceRangeSource;
}
