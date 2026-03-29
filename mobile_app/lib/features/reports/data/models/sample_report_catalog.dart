import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';

class SampleReportCatalog {
  const SampleReportCatalog._();

  static ImportedLabReportDraft buildSingleDemoReport(DateTime seedTime) {
    return ImportedLabReportDraft(
      reportUuid: 'demo-single-${seedTime.microsecondsSinceEpoch}',
      labName: 'Northline Diagnostics',
      reportDate: seedTime,
      sourceFilePath: '/demo/northline-cbc.pdf',
      biomarkers: const <ImportedBiomarkerResultDraft>[
        ImportedBiomarkerResultDraft(
          biomarkerKey: 'hemoglobin',
          displayName: 'Hemoglobin',
          valueNumeric: 12.8,
          valueText: '12.8',
          unit: 'g/dL',
          rawStatus: 'low',
          reportReferenceRange: ImportedReferenceRangeDraft(
            rawText: '12.4 - 16.2',
            lowerBound: 12.4,
            upperBound: 16.2,
            unit: 'g/dL',
          ),
        ),
        ImportedBiomarkerResultDraft(
          biomarkerKey: 'wbc',
          displayName: 'White Blood Cells',
          valueNumeric: 6.1,
          valueText: '6.1',
          unit: '10^3/uL',
          rawStatus: 'normal',
        ),
      ],
    );
  }

  static List<ImportedLabReportDraft> buildTrendDemoPack(DateTime seedTime) {
    return <ImportedLabReportDraft>[
      ImportedLabReportDraft(
        reportUuid: 'demo-pack-a-${seedTime.microsecondsSinceEpoch}',
        labName: 'Northline Diagnostics',
        reportDate: seedTime.subtract(const Duration(days: 80)),
        sourceFilePath: '/demo/trend-a.pdf',
        biomarkers: const <ImportedBiomarkerResultDraft>[
          ImportedBiomarkerResultDraft(
            biomarkerKey: 'hemoglobin',
            displayName: 'Hemoglobin',
            valueNumeric: 11.9,
            valueText: '11.9',
            unit: 'g/dL',
            rawStatus: 'low',
            reportReferenceRange: ImportedReferenceRangeDraft(
              rawText: '12.4 - 16.2',
              lowerBound: 12.4,
              upperBound: 16.2,
              unit: 'g/dL',
            ),
          ),
          ImportedBiomarkerResultDraft(
            biomarkerKey: 'glucose',
            displayName: 'Glucose',
            valueNumeric: 104,
            valueText: '104',
            unit: 'mg/dL',
            rawStatus: 'high',
          ),
          ImportedBiomarkerResultDraft(
            biomarkerKey: 'hdl',
            displayName: 'HDL Cholesterol',
            valueNumeric: 39,
            valueText: '39',
            unit: 'mg/dL',
            rawStatus: 'low',
          ),
        ],
      ),
      ImportedLabReportDraft(
        reportUuid: 'demo-pack-b-${seedTime.microsecondsSinceEpoch}',
        labName: 'Northline Diagnostics',
        reportDate: seedTime.subtract(const Duration(days: 42)),
        sourceFilePath: '/demo/trend-b.pdf',
        biomarkers: const <ImportedBiomarkerResultDraft>[
          ImportedBiomarkerResultDraft(
            biomarkerKey: 'hemoglobin',
            displayName: 'Hemoglobin',
            valueNumeric: 12.5,
            valueText: '12.5',
            unit: 'g/dL',
            rawStatus: 'normal',
            reportReferenceRange: ImportedReferenceRangeDraft(
              rawText: '12.4 - 16.2',
              lowerBound: 12.4,
              upperBound: 16.2,
              unit: 'g/dL',
            ),
          ),
          ImportedBiomarkerResultDraft(
            biomarkerKey: 'glucose',
            displayName: 'Glucose',
            valueNumeric: 97,
            valueText: '97',
            unit: 'mg/dL',
            rawStatus: 'normal',
          ),
          ImportedBiomarkerResultDraft(
            biomarkerKey: 'hdl',
            displayName: 'HDL Cholesterol',
            valueNumeric: 46,
            valueText: '46',
            unit: 'mg/dL',
            rawStatus: 'normal',
          ),
        ],
      ),
      ImportedLabReportDraft(
        reportUuid: 'demo-pack-c-${seedTime.microsecondsSinceEpoch}',
        labName: 'Northline Diagnostics',
        reportDate: seedTime,
        sourceFilePath: '/demo/trend-c.pdf',
        biomarkers: const <ImportedBiomarkerResultDraft>[
          ImportedBiomarkerResultDraft(
            biomarkerKey: 'hemoglobin',
            displayName: 'Hemoglobin',
            valueNumeric: 13.2,
            valueText: '13.2',
            unit: 'g/dL',
            rawStatus: 'normal',
            reportReferenceRange: ImportedReferenceRangeDraft(
              rawText: '12.4 - 16.2',
              lowerBound: 12.4,
              upperBound: 16.2,
              unit: 'g/dL',
            ),
          ),
          ImportedBiomarkerResultDraft(
            biomarkerKey: 'glucose',
            displayName: 'Glucose',
            valueNumeric: 92,
            valueText: '92',
            unit: 'mg/dL',
            rawStatus: 'normal',
          ),
          ImportedBiomarkerResultDraft(
            biomarkerKey: 'hdl',
            displayName: 'HDL Cholesterol',
            valueNumeric: 53,
            valueText: '53',
            unit: 'mg/dL',
            rawStatus: 'normal',
          ),
        ],
      ),
    ];
  }
}
