import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/features/{{feature.snakeCase()}}/data/datasource/datasource.dart';
import 'package:celta_inventario/features/{{feature.snakeCase()}}/data/models/models.dart';

class {{feature.pascalCase()}}Datasource implements I{{feature.pascalCase()}}Datasource {
  const {{feature.pascalCase()}}Datasource(this._httpClient);

  final HttpClient _httpClient;

  @override
  Future<{{feature.pascalCase()}}Model> get(Uri endpoint) async {
    final response = await _httpClient.request(
      url: endpoint.toString(),
      method: 'get',
    );
    return {{feature.pascalCase()}}Model.fromJson(response as Map);
  }
}
