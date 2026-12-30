abstract interface class SupabaseDatabaseService {
  Future<T> rpc<T>(String function, {Map<String, Object?>? params});
}
