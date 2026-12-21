import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/providers/customer/customer.dart';
import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'payment_change_customers_controller.g.dart';

@Riverpod(dependencies: [PaymentChangeContextController])
class PaymentChangeCustomersController
    extends _$PaymentChangeCustomersController {
  @override
  FutureOr<List<BSFCustomerEntity>> build() {
    ref.cache(60);
    return const [];
  }

  Future<BSFCustomerEntity?> findInternalCustomer(int enterpriseId) async {
    //TODO use this another controller instead and move it to core folder to share in both features C:\Celta\CBS\Mobile\CeltaMobile\lib\features\sale_request\presentation\controllers\insert_update\customer\consumer_customer_state_controller.dart
    final params = await ref.read(ecRequestParamsProvider().future);
    if (!ref.mounted) return null;
    final customers = await ref
        .read(ecCustomersRepositoryProvider)
        .searchForMobileApp(
          EcGetCustomersParams(
            params: params,
            enterpriseCode: enterpriseId,
            searchValue: '-1',
            searchByPersonalizedCode: false,
          ),
        );
    return customers.firstOrNull;
  }

  /// Omit [searchValue] to request Commerce's internal customers.
  /// Returns whether a search result or error was published.
  Future<bool> loadCustomers({
    String? searchValue,
    bool searchByPersonalizedCode = false,
  }) async {
    final session = ref.read(paymentChangeContextControllerProvider);
    final context = session.value?.context;
    if (session.hasError ||
        session.isLoading ||
        context == null ||
        context.canChangeCustomer != true) {
      return false;
    }
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final params = await ref.read(ecRequestParamsProvider().future);
      return ref
          .read(ecCustomersRepositoryProvider)
          .searchForMobileApp(
            EcGetCustomersParams(
              params: params,
              enterpriseCode: context.enterpriseId,
              searchValue: searchValue ?? '-1',
              searchByPersonalizedCode:
                  searchValue != null && searchByPersonalizedCode,
            ),
          );
    });
    if (!ref.mounted) return false;
    state = result;
    return true;
  }
}
