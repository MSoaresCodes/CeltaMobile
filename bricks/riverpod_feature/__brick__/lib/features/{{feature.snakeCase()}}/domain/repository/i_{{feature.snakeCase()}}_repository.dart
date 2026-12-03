import 'package:celta_inventario/features/{{feature.snakeCase()}}/domain/entities/entities.dart';

abstract interface class I{{feature.pascalCase()}}Repository {
  Future<{{feature.pascalCase()}}Entity> get(Uri endpoint);
}
