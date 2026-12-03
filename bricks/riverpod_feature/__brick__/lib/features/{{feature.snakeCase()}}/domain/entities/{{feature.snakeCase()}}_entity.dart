import 'package:equatable/equatable.dart';

class {{feature.pascalCase()}}Entity extends Equatable {
  const {{feature.pascalCase()}}Entity({required this.name});

  final String name;

  @override
  List<Object?> get props => [name];
}
