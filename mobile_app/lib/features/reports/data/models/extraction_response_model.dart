class ExtractionResponseModel {
  const ExtractionResponseModel({
    required this.report,
    required this.biomarkers,
  });

  factory ExtractionResponseModel.fromJson(Map<String, dynamic> json) {
    return ExtractionResponseModel(
      report: ExtractionReportModel.fromJson(
        json['report'] as Map<String, dynamic>? ?? <String, dynamic>{},
      ),
      biomarkers: (json['biomarkers'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(ExtractedBiomarkerModel.fromJson)
          .toList(growable: false),
    );
  }

  final ExtractionReportModel report;
  final List<ExtractedBiomarkerModel> biomarkers;
}

class ExtractionReportModel {
  const ExtractionReportModel({
    required this.reportId,
    required this.parserVersion,
    required this.processingStatus,
    required this.upload,
  });

  factory ExtractionReportModel.fromJson(Map<String, dynamic> json) {
    return ExtractionReportModel(
      reportId: json['report_id'] as String? ?? 'report::unknown',
      parserVersion: json['parser_version'] as String? ?? 'unknown',
      processingStatus: json['processing_status'] as String? ?? 'unknown',
      upload: UploadMetadataModel.fromJson(
        json['upload'] as Map<String, dynamic>? ?? <String, dynamic>{},
      ),
    );
  }

  final String reportId;
  final String parserVersion;
  final String processingStatus;
  final UploadMetadataModel upload;
}

class UploadMetadataModel {
  const UploadMetadataModel({
    required this.filename,
    required this.contentType,
    required this.sizeBytes,
  });

  factory UploadMetadataModel.fromJson(Map<String, dynamic> json) {
    return UploadMetadataModel(
      filename: json['filename'] as String? ?? 'report.pdf',
      contentType: json['content_type'] as String? ?? 'application/pdf',
      sizeBytes: (json['size_bytes'] as num?)?.toInt() ?? 0,
    );
  }

  final String filename;
  final String contentType;
  final int sizeBytes;
}

class ExtractedBiomarkerModel {
  const ExtractedBiomarkerModel({
    required this.key,
    required this.name,
    required this.value,
    required this.unit,
    required this.status,
    required this.referenceRange,
  });

  factory ExtractedBiomarkerModel.fromJson(Map<String, dynamic> json) {
    return ExtractedBiomarkerModel(
      key: json['key'] as String? ?? 'unknown',
      name: json['name'] as String? ?? 'Unknown biomarker',
      value: json['value'] as String?,
      unit: json['unit'] as String?,
      status: json['status'] as String?,
      referenceRange: ExtractedReferenceRangeModel.fromJson(
        json['reference_range'] as Map<String, dynamic>? ?? <String, dynamic>{},
      ),
    );
  }

  final String key;
  final String name;
  final String? value;
  final String? unit;
  final String? status;
  final ExtractedReferenceRangeModel referenceRange;
}

class ExtractedReferenceRangeModel {
  const ExtractedReferenceRangeModel({
    required this.rawText,
    required this.source,
    required this.lowerBound,
    required this.upperBound,
  });

  factory ExtractedReferenceRangeModel.fromJson(Map<String, dynamic> json) {
    return ExtractedReferenceRangeModel(
      rawText: json['raw_text'] as String?,
      source: json['source'] as String? ?? 'report',
      lowerBound: (json['lower_bound'] as num?)?.toDouble(),
      upperBound: (json['upper_bound'] as num?)?.toDouble(),
    );
  }

  final String? rawText;
  final String source;
  final double? lowerBound;
  final double? upperBound;
}
