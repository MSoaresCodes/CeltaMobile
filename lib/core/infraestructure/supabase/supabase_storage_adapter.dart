import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/infraestructure/supabase/supabase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class SupabaseStorageAdapter implements SupabaseStorageService {
  const SupabaseStorageAdapter(this._storage);
  final SupabaseStorageClient _storage;

  @override
  Future<String> createSignedUrl(
    String bucket,
    String path,
    int expiresInSeconds,
  ) => runSupabaseRequest(
    () => _storage.from(bucket).createSignedUrl(path, expiresInSeconds),
  );
}
