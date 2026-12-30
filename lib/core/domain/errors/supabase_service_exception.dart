class SupabaseServiceException implements Exception {
  const SupabaseServiceException({
    required this.code,
    required this.message,
    this.statusCode,
  });
  final String code;
  final String message;
  final int? statusCode;
}
