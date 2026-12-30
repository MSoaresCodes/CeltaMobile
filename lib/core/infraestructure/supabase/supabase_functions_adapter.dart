import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

final class SupabaseFunctionsAdapter implements SupabaseFunctionsService {
  const SupabaseFunctionsAdapter(this._functions);
  final FunctionsClient _functions;

  @override
  Future<SupabaseFunctionResult> invoke(
    String function, {
    required Map<String, String> body,
    required List<SupabaseUpload> files,
  }) async {
    try {
      final response = await _functions.invoke(
        function,
        body: body,
        files: [
          for (final file in files)
            http.MultipartFile.fromBytes(
              file.field,
              file.bytes,
              filename: file.filename,
            ),
        ],
      );
      return (status: response.status, data: response.data);
    } on FunctionException catch (error) {
      return (status: error.status, data: error.details);
    }
  }
}
