import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'payment_change_controller.g.dart';

@riverpod
class PaymentChangeController extends _$PaymentChangeController {
  @override
  Future<PaymentChangeState> build({
    required int enterpriseId,
    required int movementId,
  }) async {
    final repository = ref.watch(ecPaymentChangeRepositoryProvider);
    final params = await ref.watch(ecRequestParamsProvider().future);
    final context = await repository.getPaymentChangeContext(
      params,
      PaymentChangeSelectionEntity.original(
        enterpriseId: enterpriseId,
        movementId: movementId,
      ),
    );
    return PaymentChangeState.initial(context);
  }

  Future<void> searchCustomers({
    String? searchValue,
    bool searchByPersonalizedCode = false,
  }) async {
    final current = state.asData?.value;
    if (current == null || current.context.canChangeCustomer != true) return;
    await ref
        .read(
          paymentChangeCustomersControllerProvider(current.selection).notifier,
        )
        .loadCustomers(
          searchValue: searchValue,
          searchByPersonalizedCode: searchByPersonalizedCode,
        );
  }

  Future<void> selectCustomer(int customerId) async {
    final current = state.asData?.value;
    if (current == null || current.context.canChangeCustomer != true) return;
    await _refresh(current, customerId);
  }

  Future<void> selectCovenant(int? covenantId) async {
    final current = state.asData?.value;
    final customerId = current?.selection.customerId;
    if (current == null || customerId == null || !current.context.eligible) {
      return;
    }
    await _refresh(current, customerId, covenantId: covenantId);
  }

  Future<void> _refresh(
    PaymentChangeState current,
    int customerId, {
    int? covenantId,
  }) async {
    if (current.isSubmitting) return;
    final selection = PaymentChangeSelectionEntity.customer(
      enterpriseId: enterpriseId,
      movementId: movementId,
      customerId: customerId,
      covenantId: covenantId,
    );
    final pending = current.copyWith(
      isRefreshingContext: true,
      annulValidationFailure: true,
    );
    state = AsyncData(pending);
    bool isCurrent() => ref.mounted && identical(state.asData?.value, pending);

    final result = await AsyncValue.guard(() async {
      final repository = ref.read(ecPaymentChangeRepositoryProvider);
      final params = await ref.read(ecRequestParamsProvider().future);
      if (!isCurrent()) return current;
      final context = await repository.getPaymentChangeContext(
        params,
        selection,
      );
      if (!isCurrent()) return current;
      if (!context.eligible) return PaymentChangeState.initial(context);
      if (context.revision != current.original.revision) {
        // A customer refresh describes the proposed customer, not the new original.
        final original = await repository.getPaymentChangeContext(
          params,
          PaymentChangeSelectionEntity.original(
            enterpriseId: enterpriseId,
            movementId: movementId,
          ),
        );
        return PaymentChangeState.initial(original).copyWith(
          validationFailure: const PaymentChangeFailureEntity(
            code: PaymentChangeFailureCode.staleRevision,
          ),
        );
      }
      return pending.copyWith(
        context: context,
        selection: selection,
        isRefreshingContext: false,
      );
    });
    if (isCurrent()) state = result;
  }
}
