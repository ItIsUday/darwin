import 'dart:convert';
import 'dart:typed_data';

import 'package:darwin_mobile_app/features/reports/data/datasources/reports_remote_datasource.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/selected_pdf_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:http_parser/http_parser.dart';

void main() {
  test('buildParsePdfMultipartRequest uses application/pdf for the file part',
      () {
    final request = buildParsePdfMultipartRequest(
      endpoint: Uri.parse('http://127.0.0.1:8000/api/v1/extraction/parse-report'),
      file: SelectedPdfFile(
        filename: 'cbc.pdf',
        bytes: Uint8List.fromList(const <int>[1, 2, 3]),
      ),
    );

    expect(request.files.single.contentType?.type, 'application');
    expect(request.files.single.contentType?.subtype, 'pdf');
    expect(request.files.single.filename, 'cbc.pdf');
  });

  test('parsePdfReport returns typed extraction payload on success', () async {
    final ReportsRemoteDataSource dataSource = ReportsRemoteDataSource(
      baseUrl: 'http://127.0.0.1:8000/api/v1',
      httpClient: MockClient((http.BaseRequest request) async {
        expect(request.url.path, '/api/v1/extraction/parse-report');
        return http.Response(
          jsonEncode(
            <String, dynamic>{
              'report': <String, dynamic>{
                'report_id': 'report::abc123',
                'parser_version': 'phase-5',
                'processing_status': 'parsed_with_heuristic',
                'upload': <String, dynamic>{
                  'filename': 'cbc.pdf',
                  'content_type': 'application/pdf',
                  'size_bytes': 3,
                },
              },
              'biomarkers': <Map<String, dynamic>>[
                <String, dynamic>{
                  'key': 'hemoglobin',
                  'name': 'Hemoglobin',
                  'value': '12.8',
                  'unit': 'g/dL',
                  'status': 'low',
                  'reference_range': <String, dynamic>{
                    'raw_text': '12.4 - 16.2',
                    'source': 'report',
                    'lower_bound': 12.4,
                    'upper_bound': 16.2,
                  },
                },
              ],
            },
          ),
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      }),
    );

    final result = await dataSource.parsePdfReport(
      SelectedPdfFile(
        filename: 'cbc.pdf',
        bytes: Uint8List.fromList(const <int>[1, 2, 3]),
      ),
    );

    expect(result.report.reportId, 'report::abc123');
    expect(result.biomarkers.single.key, 'hemoglobin');
  });

  test('parsePdfReport surfaces backend errors as state errors', () async {
    final ReportsRemoteDataSource dataSource = ReportsRemoteDataSource(
      baseUrl: 'http://127.0.0.1:8000/api/v1',
      httpClient: MockClient((http.BaseRequest request) async {
        return http.Response(
          jsonEncode(<String, dynamic>{'detail': 'Bad PDF payload'}),
          422,
          headers: <String, String>{'content-type': 'application/json'},
        );
      }),
    );

    expect(
      () => dataSource.parsePdfReport(
        SelectedPdfFile(
          filename: 'cbc.pdf',
          bytes: Uint8List.fromList(const <int>[1, 2, 3]),
        ),
      ),
      throwsA(
        isA<StateError>().having(
          (StateError error) => error.message,
          'message',
          contains('Bad PDF payload'),
        ),
      ),
    );
  });
}
