class SupabaseServiceException implements Exception {
  const SupabaseServiceException({
    required this.code,
    required this.message,
    this.statusCode,
    this.details,
  });
  final String code;
  final String message;
  final int? statusCode;
  final String? details;

  @override
  String toString() => message;
}
