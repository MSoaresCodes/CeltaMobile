import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<T> runSupabaseRequest<T>(Future<T> Function() request) async {
  try {
    return await request();
  } catch (error, stack) {
    throwSupabaseError(error, stack);
  }
}

Never throwSupabaseError(Object error, StackTrace stack) {
  final mapped = switch (error) {
    PostgrestException e => SupabaseServiceException(
      code: e.code ?? 'database_error',
      message: e.message,
      details: e.details?.toString(),
    ),
    AuthException e => SupabaseServiceException(
      statusCode: int.tryParse(e.statusCode ?? ''),
      code: e.code ?? 'authentication_error',
      message: e.message,
    ),
    StorageException e => SupabaseServiceException(
      statusCode: int.tryParse(e.statusCode ?? ''),
      code: e.error ?? 'storage_error',
      message: e.message,
    ),
    FunctionException e => _functionFailure(e),
    _ => error,
  };
  Error.throwWithStackTrace(mapped, stack);
}

SupabaseServiceException _functionFailure(FunctionException exception) {
  final data = exception.details;
  final error = data is Map ? data['error'] : null;
  final code = error is Map ? error['code'] : null;
  final message = error is Map ? error['message'] : null;
  return SupabaseServiceException(
    statusCode: exception.status,
    code: code is String ? code : 'server_error',
    message: message is String ? message : '',
  );
}
