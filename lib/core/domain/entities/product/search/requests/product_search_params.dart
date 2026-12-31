import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class ProductSearchParams extends Equatable {
  final List<int> enterpriseIds;
  final String searchValue;
  final SearchType searchType;
  final BsRoutine? _routine;
  BsRoutine get routine => filter?.routine ?? _routine ?? BsRoutine.generic;

  /// Request the exact number of matches across all pages. Scrolling only needs hasMore.
  final bool includeTotalRecords;
  final ProductSearchDisplayOptionsEntity? displayOptions;
  final ProductSearchFilterEntity? filter;

  const ProductSearchParams({
    required this.enterpriseIds,
    required this.searchValue,
    this.searchType = SearchType.dynamic,
    BsRoutine? routine,
    this.includeTotalRecords = false,
    this.displayOptions,
    this.filter,
  }) : _routine = routine;

  @override
  List<Object?> get props => [
    enterpriseIds,
    searchValue,
    searchType,
    routine,
    includeTotalRecords,
    displayOptions,
    filter,
  ];
}
