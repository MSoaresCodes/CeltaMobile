import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:celta_inventario/features/{{feature.snakeCase()}}/domain/entities/entities.dart';
import 'package:celta_inventario/features/{{feature.snakeCase()}}/providers/providers.dart';

part '{{controller.snakeCase()}}_controller.g.dart';

@riverpod
class {{controller.pascalCase()}}Controller extends _${{controller.pascalCase()}}Controller {
  @override
  Future<{{feature.pascalCase()}}Entity> build(Uri endpoint) {
    return ref.watch({{feature.camelCase()}}RepositoryProvider).get(endpoint);
  }
}
