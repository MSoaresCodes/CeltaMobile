import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class SupabaseDatabaseAdapter implements SupabaseDatabaseService {
  const SupabaseDatabaseAdapter(this._client);

  final SupabaseClient _client;

  @override
  Future<T> rpc<T>(String function, {Map<String, Object?>? params}) =>
      _client.rpc<T>(function, params: params);
}
