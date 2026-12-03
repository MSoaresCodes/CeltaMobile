import 'package:celta_inventario/features/{{feature.snakeCase()}}/data/models/models.dart';

abstract interface class I{{feature.pascalCase()}}Datasource {
  Future<{{feature.pascalCase()}}Model> get(Uri endpoint);
}
