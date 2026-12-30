import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class SupabaseDatabaseAdapter implements SupabaseDatabaseService {
  const SupabaseDatabaseAdapter(this._client);

  final SupabaseClient _client;

  @override
  Future<T> rpc<T>(String function, {Map<String, Object?>? params}) async {
    try {
      return await _client.rpc<T>(function, params: params);
    } catch (error, stack) {
      if (kDebugMode) {
        final code = error is PostgrestException ? error.code : null;
        debugPrint(
          'RPC $function failed (${code ?? error.runtimeType})\n$stack',
        );
      }
      rethrow;
    }
  }

  @override
  Future<List<Map>> selectList(
    String table, {
    required String orderBy,
    required bool ascending,
  }) async {
    try {
      return await _client
          .from(table)
          .select()
          .order(orderBy, ascending: ascending);
    } on PostgrestException catch (error) {
      throw SupabaseServiceException(
        code: error.code ?? 'database_error',
        message: error.message,
      );
    }
  }
}
