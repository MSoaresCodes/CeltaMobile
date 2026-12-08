import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/providers.dart';
import 'package:celta_inventario/utils/extensions/extensions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'validity_search_controller.g.dart';

@riverpod
class ValiditySearchController extends _$ValiditySearchController {
  BSFValiditySearchCriteriaEntity? _criteria;

  bool get hasSearched => _criteria != null;

  @override
  FutureOr<List<BSFValidityRecordEntity>> build(int enterpriseCode) async {
    ref.cache();
    final criteria = _criteria;
    if (criteria == null) return const [];

    final searchRef = ref;
    final params = await searchRef.watch(ecRequestParamsProvider().future);
    final repository = searchRef.watch(ecValidityRepositoryProvider);
    if (!searchRef.mounted) return const <BSFValidityRecordEntity>[];
    return repository.search(params: params, criteria: criteria);
  }

  void search(BSFValiditySearchCriteriaEntity criteria) {
    if (criteria.enterpriseCode != enterpriseCode ||
        criteria.initialValidityDate == null ||
        criteria.finalValidityDate == null) {
      return;
    }

    _criteria = criteria;
    ref.invalidateSelf();
  }
}
