import 'package:equatable/equatable.dart';

class SaleMovementFiscalNoteEntity extends Equatable {
  final int? id;
  final String? name;

  const SaleMovementFiscalNoteEntity({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}
