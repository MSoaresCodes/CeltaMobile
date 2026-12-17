import 'dart:async';

import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'payment_change_save_controller.g.dart';

@Riverpod(
  dependencies: [PaymentChangeContextController, PaymentChangeDraftController],
)
class PaymentChangeSaveController extends _$PaymentChangeSaveController {
  @override
  FutureOr<PaymentChangeSaveOutcomeEntity?> build() => null;

  /// Call only after the user confirms the current draft.
  Future<void> save({
    required PaymentChangeGroupEntity editedGroup,
    String? customerPassword,
  }) async {
    if (state.isLoading || state.value is PaymentChangeCommittedEntity) {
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
    if (index < 0) {
      state = const AsyncData(
        PaymentChangeRejectedEntity(
          PaymentChangeFailureEntity(
            code: PaymentChangeFailureCode.invalidPaymentGroups,
          ),
        ),
      );
      return;
    }

    if (draft.groups[index] != editedGroup) {
      ref
          .read(paymentChangeDraftControllerProvider.notifier)
          .replaceGroup(index, editedGroup);
    }
    final selection = changeContext.selection;
    final input = PaymentChangeSaveInputEntity(
      enterpriseId: selection.enterpriseId,
      movementId: selection.movementId,
      customerId: selection.customerId!,
      covenantId: selection.covenantId,
      revision: changeContext.original.revision!,
      draft: ref.read(paymentChangeDraftControllerProvider)!.draft,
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
        return PaymentChangeCommittedEntity(sale: sale);
      } on PaymentChangeSaveException catch (failure) {
        return failure;
      } on TimeoutException {
        return const PaymentChangeDeliveryUnknownEntity();
      }
    });
    if (!ref.mounted) return;
    switch (result.value) {
      case PaymentChangeConflictEntity() ||
          PaymentChangeDeliveryUnknownEntity():
        ref.invalidate(paymentChangeContextControllerProvider);
      case PaymentChangeRejectedEntity(:final failure)
          when failure.code == PaymentChangeFailureCode.accessDenied ||
              failure.code == PaymentChangeFailureCode.movementNotFound:
        ref
            .read(paymentChangeContextControllerProvider.notifier)
            .stopEditing(failure);
      default:
        break;
    }
    state = result;
  }
}
