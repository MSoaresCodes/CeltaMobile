import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:celta_inventario/features/{{feature.snakeCase()}}/presentation/models/{{controller.snakeCase()}}/{{controller.snakeCase()}}.dart';

part '{{controller.snakeCase()}}_controller.g.dart';

@riverpod
class {{controller.pascalCase()}}Controller extends _${{controller.pascalCase()}}Controller {
  @override
  {{controller.pascalCase()}}State build() => const {{controller.pascalCase()}}State();

  void updateMessage(String message) {
    state = {{controller.pascalCase()}}State(message: message);
  }
}
