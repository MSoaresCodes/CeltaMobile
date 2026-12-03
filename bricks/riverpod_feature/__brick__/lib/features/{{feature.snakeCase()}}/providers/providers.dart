import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:celta_inventario/core/providers/http/http.dart';
import 'package:celta_inventario/features/{{feature.snakeCase()}}/data/datasource/datasource.dart';
import 'package:celta_inventario/features/{{feature.snakeCase()}}/data/repository/repository.dart';
import 'package:celta_inventario/features/{{feature.snakeCase()}}/domain/repository/repository.dart';

part 'providers.g.dart';

@riverpod
I{{feature.pascalCase()}}Datasource {{feature.camelCase()}}Datasource(Ref ref) {
  return {{feature.pascalCase()}}Datasource(ref.watch(httpClientProvider));
}

@riverpod
I{{feature.pascalCase()}}Repository {{feature.camelCase()}}Repository(Ref ref) {
  return {{feature.pascalCase()}}RepositoryImpl(ref.watch({{feature.camelCase()}}DatasourceProvider));
}
