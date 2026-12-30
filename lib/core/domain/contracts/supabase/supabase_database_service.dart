abstract interface class SupabaseDatabaseService {
  Future<T> rpc<T>(String function, {Map<String, Object?>? params});

  Future<List<Map>> selectList(
    String table, {
    required String orderBy,
    required bool ascending,
  });
}
