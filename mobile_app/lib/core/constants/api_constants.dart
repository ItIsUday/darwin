class ApiConstants {
  const ApiConstants._();

  static const String localApiBaseUrl = String.fromEnvironment(
    'DARWIN_LOCAL_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api/v1',
  );

  static const String parseReportPath = '/extraction/parse-report';
}
