typedef SupabaseUpload = ({String field, String filename, List<int> bytes});
typedef SupabaseFunctionResult = ({int status, Object? data});

abstract interface class SupabaseFunctionsService {
  Future<SupabaseFunctionResult> invoke(
    String function, {
    required Map<String, String> body,
    required List<SupabaseUpload> files,
  });
}
