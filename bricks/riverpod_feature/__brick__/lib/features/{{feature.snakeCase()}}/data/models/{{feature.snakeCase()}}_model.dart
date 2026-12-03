import 'package:celta_inventario/features/{{feature.snakeCase()}}/domain/entities/entities.dart';

class {{feature.pascalCase()}}Model extends {{feature.pascalCase()}}Entity {
  const {{feature.pascalCase()}}Model({required super.name});

  factory {{feature.pascalCase()}}Model.fromJson(Map json) {
    return {{feature.pascalCase()}}Model(name: json['name'] as String);
  }

  Map toJson() => {'name': name};

  factory {{feature.pascalCase()}}Model.fromEntity({{feature.pascalCase()}}Entity entity) {
    return {{feature.pascalCase()}}Model(name: entity.name);
  }

  {{feature.pascalCase()}}Entity toEntity() => {{feature.pascalCase()}}Entity(name: name);
}
