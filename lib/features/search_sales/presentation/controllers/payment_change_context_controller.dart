import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'payment_change_context_controller.g.dart';

@Riverpod(dependencies: [paymentChangeArgs])
class PaymentChangeContextController extends _$PaymentChangeContextController {
  AsyncValue<PaymentChangeContextState>? _pendingSelection;

  PaymentChangeContextState? get _current {
    // Only selection requests can be superseded during a load. A sale recheck must finish.
    if (state.hasError ||
        (state.isLoading && !identical(state, _pendingSelection))) {
      return null;
    }
    return state.value;
  }

  @override
  Future<PaymentChangeContextState> build() async {
    final args = ref.watch(paymentChangeArgsProvider);
    final repository = ref.watch(ecPaymentChangeRepositoryProvider);
    // Rebuilding this context resets the draft. Compare the resolved credentials.
    final params = await ref.watch(
      ecRequestParamsProvider().selectAsync((params) => params),
    );
    final context = await repository.getPaymentChangeContext(
      params,
      PaymentChangeSelectionEntity.original(
        enterpriseId: args.enterpriseId,
        movementId: args.movementId,
      ),
    );
    return PaymentChangeContextState.initial(context);
  }

  Future<void> selectCustomer(int customerId, {int? covenantId}) async {
    final current = _current;
    if (current == null || current.context.canChangeCustomer != true) return;
    await _refresh(current, customerId, covenantId: covenantId);
  }

  Future<void> selectCovenant(int? covenantId) async {
    final current = _current;
    final customerId = current?.selection.customerId;
    if (current == null || customerId == null || !current.context.eligible) {
      return;
    }
    await _refresh(current, customerId, covenantId: covenantId);
  }

  Future<void> reload() async {
    if (state.isLoading) return;
    final current = _current;
    final customerId = current?.selection.customerId;
    if (current != null && current.context.eligible && customerId != null) {
      await _refresh(
        current,
        customerId,
        covenantId: current.context.covenantId,
      );
      return;
    }
    if (state.error case PaymentChangeFailureCode(stopsEditing: true)) return;
    ref.invalidateSelf();
  }

  Future<void> _refresh(
    PaymentChangeContextState current,
    int customerId, {
    int? covenantId,
  }) async {
    final args = ref.read(paymentChangeArgsProvider);
    final selection = PaymentChangeSelectionEntity.customer(
      enterpriseId: args.enterpriseId,
      movementId: args.movementId,
      customerId: customerId,
      covenantId: covenantId,
    );
    state = const AsyncLoading();
    final pending = _pendingSelection = state;
    bool isCurrent() => ref.mounted && identical(state, pending);
    final result = await AsyncValue.guard(() async {
      final repository = ref.read(ecPaymentChangeRepositoryProvider);
      final params = await ref.read(ecRequestParamsProvider().future);
      if (!isCurrent()) return current;
      final context = await repository.getPaymentChangeContext(
        params,
        selection,
      );
      if (!isCurrent()) return current;
      if (!context.eligible &&
          (context.reason == PaymentChangeBlockReason.invalidCovenant ||
              (context.reason == PaymentChangeBlockReason.customerSaleBlocked &&
                  customerId != current.context.customer?.id))) {
        return PaymentChangeContextState.refreshed(
          current.original,
          current.context,
          rejectedSelection: context,
        );
      }
      if (!context.eligible) return PaymentChangeContextState.initial(context);
      if (context.revision != current.original.revision) {
        // A customer refresh describes the proposed customer, not the new original.
        final original = await repository.getPaymentChangeContext(
          params,
          PaymentChangeSelectionEntity.original(
            enterpriseId: args.enterpriseId,
            movementId: args.movementId,
          ),
        );
        return PaymentChangeContextState.initial(
          original,
          validationFailure: PaymentChangeFailureCode.staleRevision,
        );
      }
      return PaymentChangeContextState.refreshed(current.original, context);
    });
    if (isCurrent()) state = result;
    if (identical(_pendingSelection, pending)) _pendingSelection = null;
  }

  void stopEditing(PaymentChangeFailureCode failure) {
    state = AsyncError(failure, StackTrace.current);
  }

  void resetSelection() {
    final current = _current;
    if (current == null) return;
    state = AsyncData(PaymentChangeContextState.initial(current.original));
  }
}
