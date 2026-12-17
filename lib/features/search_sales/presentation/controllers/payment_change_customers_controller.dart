import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/providers/customer/customer.dart';
import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'payment_change_customers_controller.g.dart';

@riverpod
class PaymentChangeCustomersController
    extends _$PaymentChangeCustomersController {
  @override
  FutureOr<List<BSFCustomerEntity>> build(
    PaymentChangeSelectionEntity selection,
  ) {
    ref.cache(60);
    return const [];
  }

  /// Omit [searchValue] to request Commerce's internal customers.
  Future<void> loadCustomers({
    String? searchValue,
    bool searchByPersonalizedCode = false,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final params = await ref.read(ecRequestParamsProvider().future);
      return ref
          .read(ecCustomersRepositoryProvider)
          .searchForMobileApp(
            EcGetCustomersParams(
              params: params,
              enterpriseCode: selection.enterpriseId,
              searchValue: searchValue ?? '-1',
              searchByPersonalizedCode:
                  searchValue != null && searchByPersonalizedCode,
            ),
          );
    });
    if (ref.mounted) state = result;
  }
}
