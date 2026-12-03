import 'package:celta_inventario/features/{{feature.snakeCase()}}/data/datasource/datasource.dart';
import 'package:celta_inventario/features/{{feature.snakeCase()}}/domain/entities/entities.dart';
import 'package:celta_inventario/features/{{feature.snakeCase()}}/domain/repository/repository.dart';

class {{feature.pascalCase()}}RepositoryImpl implements I{{feature.pascalCase()}}Repository {
  const {{feature.pascalCase()}}RepositoryImpl(this._datasource);

  final I{{feature.pascalCase()}}Datasource _datasource;

  @override
  Future<{{feature.pascalCase()}}Entity> get(Uri endpoint) async {
    final model = await _datasource.get(endpoint);
    return model.toEntity();
  }
}
