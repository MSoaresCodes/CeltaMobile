import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class SupabaseStorageAdapter implements SupabaseStorageService {
  const SupabaseStorageAdapter(this._storage);
  final SupabaseStorageClient _storage;

  @override
  Future<String> createSignedUrl(
    String bucket,
    String path,
    int expiresInSeconds,
  ) async {
    try {
      return await _storage
          .from(bucket)
          .createSignedUrl(path, expiresInSeconds);
    } on StorageException catch (error) {
      throw SupabaseServiceException(
        statusCode: int.tryParse(error.statusCode ?? ''),
        code: error.error ?? 'storage_error',
        message: error.message,
      );
    }
  }
}
