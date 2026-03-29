import 'package:darwin_mobile_app/core/database/models/reference_range_record.dart';
import 'package:darwin_mobile_app/core/database/models/reference_range_source.dart';

class ResolvedReferenceRange {
  const ResolvedReferenceRange({
    required this.effectiveRange,
    required this.source,
  });

  final ReferenceRangeRecord? effectiveRange;
  final ReferenceRangeSource? source;
}

class ReferenceRangeResolver {
  const ReferenceRangeResolver();

  ResolvedReferenceRange resolve({
    ReferenceRangeRecord? reportSpecificRange,
    ReferenceRangeRecord? standardRange,
  }) {
    if (reportSpecificRange != null && reportSpecificRange.isUsable) {
      return ResolvedReferenceRange(
        effectiveRange: reportSpecificRange,
        source: ReferenceRangeSource.reportSpecific,
      );
    }

    if (standardRange != null && standardRange.isUsable) {
      return ResolvedReferenceRange(
        effectiveRange: standardRange,
        source: ReferenceRangeSource.standard,
      );
    }

    return const ResolvedReferenceRange(
      effectiveRange: null,
      source: null,
    );
  }
}
