import 'dart:async';

import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'payment_change_save_controller.g.dart';

@Riverpod(
  dependencies: [PaymentChangeContextController, PaymentChangeDraftController],
)
class PaymentChangeSaveController extends _$PaymentChangeSaveController {
  @override
  FutureOr<PaymentChangeSaveSuccess?> build() => null;

  /// Call only after the user confirms the current draft.
  Future<void> save({
    required PaymentChangeGroupEntity editedGroup,
    String? customerPassword,
    SaleMovementQuery? detailsQuery,
  }) async {
    if (state.isLoading || state.value != null) {
      return;
    }
    final context = ref.read(paymentChangeContextControllerProvider);
    if (context.isLoading) return;
    final changeContext = context.asData?.value;
    final draft = ref.read(paymentChangeDraftControllerProvider)?.draft;
    if (changeContext == null ||
        !changeContext.context.eligible ||
        draft == null) {
      return;
    }

    final index = draft.groups.indexWhere(
      (e) => e.representation == editedGroup.representation,
    );
    if (index < 0 || !draft.groups[index].allowsManualEdit(editedGroup)) {
      state = AsyncError(
        PaymentChangeFailureCode.invalidPaymentGroups,
        StackTrace.current,
      );
      return;
    }

    if (draft.groups[index] != editedGroup) {
      ref
          .read(paymentChangeDraftControllerProvider.notifier)
          .replaceGroup(index, editedGroup);
    }
    final edited = ref.read(paymentChangeDraftControllerProvider)!;
    if (!edited.totalsMatch) {
      state = AsyncError(
        PaymentChangeFailureCode.invalidTotals,
        StackTrace.current,
      );
      return;
    }
    if (!PaymentReview(
      changeContext.context,
      edited.draft,
    ).hasChangesFrom(changeContext.original)) {
      return;
    }
    final selection = changeContext.selection;
    final input = PaymentChangeSaveInputEntity(
      enterpriseId: selection.enterpriseId,
      movementId: selection.movementId,
      customerId: selection.customerId!,
      covenantId: selection.covenantId,
      revision: changeContext.original.revision!,
      draft: edited.draft,
    );
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final repository = ref.read(ecPaymentChangeRepositoryProvider);
      final params = await ref.read(ecRequestParamsProvider().future);
      try {
        final sale = await repository.changePayments(
          params,
          input,
          customerPassword: customerPassword,
        );
        return PaymentChangeSaveSuccess(sale);
      } on TimeoutException {
        throw PaymentChangeFailureCode.deliveryUnknown;
      }
    });
    if (!ref.mounted) return;
    switch (result.error) {
      case PaymentChangeFailureCode.staleRevision ||
          PaymentChangeFailureCode.paymentChangeBlocked ||
          PaymentChangeBlockReason() ||
          PaymentChangeFailureCode(requiresSaveRecheck: true):
        ref.invalidate(paymentChangeContextControllerProvider, asReload: true);
      case final PaymentChangeFailureCode code when code.stopsEditing:
        ref
            .read(paymentChangeContextControllerProvider.notifier)
            .stopEditing(code);
      default:
        break;
    }
    final sale = result.value?.sale;
    if (sale != null) {
      if (detailsQuery != null && detailsQuery.includesDetails) {
        final details = saleMovementDetailsProvider(detailsQuery);
        if (ref.exists(details)) ref.read(details.notifier).updateSale(sale);
      }
      final query = ref.read(
        dailySalesQueryControllerProvider(input.enterpriseId),
      );
      if (query != null) {
        final results = dailySalesResultsControllerProvider(query);
        if (ref.exists(results)) ref.read(results.notifier).updateSale(sale);
      }
    } else if (result.hasValue &&
        detailsQuery != null &&
        detailsQuery.includesDetails &&
        detailsQuery.enterpriseId == input.enterpriseId &&
        detailsQuery.movementId == input.movementId) {
      ref.invalidate(saleMovementDetailsProvider(detailsQuery));
    }
    state = result;
  }
}
