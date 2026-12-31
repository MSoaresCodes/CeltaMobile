import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:equatable/equatable.dart';

class ProductDetailsParams extends Equatable {
  final ProductIdentityEntity identity;
  final BsRoutine? _routine;
  BsRoutine get routine => filter?.routine ?? _routine ?? BsRoutine.generic;
  final ProductDetailsFilterEntity? filter;
  final int? lastBuyEntranceQuantity;

  const ProductDetailsParams({
    required this.identity,
    BsRoutine? routine,
    this.filter,
    this.lastBuyEntranceQuantity,
  }) : _routine = routine;

  factory ProductDetailsParams.fromSelection(
    ProductSearchParams search,
    ProductSummaryEntity selected, {
    int? lastBuyEntranceQuantity,
  }) {
    final filter = search.filter;
    if (!search.enterpriseIds.contains(selected.identity.enterpriseCode) ||
        selected.identity.productCode == null ||
        filter is! ProductDetailsFilterEntity?) {
      throw BsError.localized(CoreFailure.invalidState);
    }
    if (selected.eligibleDetails?.hasAny != true ||
        search.displayOptions?.hideInfo == true) {
      throw BsError.localized(CoreFailure.httpForbidden);
    }
    return ProductDetailsParams(
      identity: selected.identity,
      routine: search.routine,
      filter: filter,
      lastBuyEntranceQuantity: lastBuyEntranceQuantity,
    );
  }

  @override
  List<Object?> get props => [
    identity,
    routine,
    filter,
    lastBuyEntranceQuantity,
  ];
}
