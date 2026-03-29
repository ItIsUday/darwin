class ImportedReferenceRangeDraft {
  const ImportedReferenceRangeDraft({
    this.rawText,
    this.lowerBound,
    this.upperBound,
    this.unit,
  });

  final String? rawText;
  final double? lowerBound;
  final double? upperBound;
  final String? unit;

  bool get isUsable {
    return rawText?.trim().isNotEmpty == true ||
        lowerBound != null ||
        upperBound != null;
  }
}

class ImportedBiomarkerResultDraft {
  const ImportedBiomarkerResultDraft({
    required this.biomarkerKey,
    required this.displayName,
    this.valueNumeric,
    this.valueText,
    this.unit,
    this.rawStatus,
    this.reportReferenceRange,
  });

  final String biomarkerKey;
  final String displayName;
  final double? valueNumeric;
  final String? valueText;
  final String? unit;
  final String? rawStatus;
  final ImportedReferenceRangeDraft? reportReferenceRange;
}

class ImportedLabReportDraft {
  const ImportedLabReportDraft({
    required this.reportUuid,
    this.labName,
    required this.reportDate,
    this.sourceFilePath,
    required this.biomarkers,
  });

  final String reportUuid;
  final String? labName;
  final DateTime reportDate;
  final String? sourceFilePath;
  final List<ImportedBiomarkerResultDraft> biomarkers;
}
