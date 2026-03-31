import 'dart:convert';

import 'package:darwin_mobile_app/core/constants/api_constants.dart';
import 'package:darwin_mobile_app/features/reports/data/models/extraction_response_model.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/selected_pdf_file.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class ReportsRemoteDataSource {
  ReportsRemoteDataSource({
    http.Client? httpClient,
    String? baseUrl,
  })  : _httpClient = httpClient ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConstants.localApiBaseUrl;

  final http.Client _httpClient;
  final String _baseUrl;

  Future<ExtractionResponseModel> parsePdfReport(SelectedPdfFile file) async {
    final Uri endpoint = Uri.parse('$_baseUrl${ApiConstants.parseReportPath}');
    final http.MultipartRequest request =
        buildParsePdfMultipartRequest(endpoint: endpoint, file: file);

    http.StreamedResponse streamedResponse;
    try {
      streamedResponse = await _httpClient.send(request);
    } catch (error) {
      throw StateError(
        'Could not reach the local Darwin Python service at $_baseUrl. '
        'Start the FastAPI server and try again. Original error: $error',
      );
    }

    final http.Response response =
        await http.Response.fromStream(streamedResponse);
    final Map<String, dynamic> payload = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      final String message =
          payload['detail'] as String? ?? 'Report extraction failed.';
      throw StateError(message);
    }

    return ExtractionResponseModel.fromJson(payload);
  }
}

http.MultipartRequest buildParsePdfMultipartRequest({
  required Uri endpoint,
  required SelectedPdfFile file,
}) {
  return http.MultipartRequest('POST', endpoint)
    ..files.add(
      http.MultipartFile.fromBytes(
        'file',
        file.bytes,
        filename: file.filename,
        contentType: MediaType('application', 'pdf'),
      ),
    );
}
