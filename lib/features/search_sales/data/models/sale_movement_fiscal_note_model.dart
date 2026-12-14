import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class SaleMovementFiscalNoteModel extends SaleMovementFiscalNoteEntity {
  const SaleMovementFiscalNoteModel._({required super.id, required super.name});

  factory SaleMovementFiscalNoteModel.fromJson(Map json) =>
      SaleMovementFiscalNoteModel._(
        id: json['id'] as int?,
        name: json['name'] as String?,
      );

  factory SaleMovementFiscalNoteModel.fromEntity(
    SaleMovementFiscalNoteEntity entity,
  ) => SaleMovementFiscalNoteModel._(id: entity.id, name: entity.name);

  SaleMovementFiscalNoteEntity toEntity() =>
      SaleMovementFiscalNoteEntity(id: id, name: name);

  Map toJson() => {'id': id, 'name': name};
}
