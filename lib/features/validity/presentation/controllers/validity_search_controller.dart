import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'validity_search_controller.g.dart';

@riverpod
class ValiditySearchController extends _$ValiditySearchController {
  BSFValiditySearchCriteriaEntity? _criteria;

  @override
  FutureOr<List<BSFValidityRecordEntity>> build() async {
    final criteria = _criteria;
    if (criteria == null) return const [];

    final searchRef = ref;
    final params = await searchRef.watch(ecRequestParamsProvider().future);
    final repository = searchRef.watch(ecValidityRepositoryProvider);
    if (!searchRef.mounted) return const <BSFValidityRecordEntity>[];
    return repository.search(params: params, criteria: criteria);
  }

  void search(BSFValiditySearchCriteriaEntity criteria) {
    if (criteria.initialValidityDate == null ||
        criteria.finalValidityDate == null) {
      return;
    }

    final enterpriseChanged =
        _criteria?.enterpriseCode != criteria.enterpriseCode;
    _criteria = criteria;
    if (enterpriseChanged) state = const AsyncData([]);
    ref.invalidateSelf();
  }
}
