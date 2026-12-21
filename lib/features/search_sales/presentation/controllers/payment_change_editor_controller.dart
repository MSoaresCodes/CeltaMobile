import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'payment_change_editor_controller.g.dart';

@Riverpod(
  dependencies: [PaymentChangeContextController, PaymentChangeDraftController],
)
class PaymentChangeEditorController extends _$PaymentChangeEditorController {
  @override
  FutureOr<void> build() {
    ref.watch(paymentChangeContextControllerProvider);
    ref.watch(paymentChangeDraftControllerProvider);
  }

  void updateDiscountOrSurcharge(
    PaymentChangeAdjustmentEntity adjustment, {
    required bool discount,
  }) {
    ref
        .read(paymentChangeDraftControllerProvider.notifier)
        .updateDiscountOrSurcharge(
          discount: discount ? adjustment : null,
          surcharge: discount ? null : adjustment,
          removeDiscount: discount && adjustment.value == 0,
          removeSurcharge: !discount && adjustment.value == 0,
        );
  }

  Future<bool> prepareReview() async {
    await recalculate();
    if (!ref.mounted) return false;
    final draft = ref.read(paymentChangeDraftControllerProvider);
    if (draft == null ||
        draft.activeGroup == null ||
        draft.groupsNeedingRecalculation.isNotEmpty) {
      return false;
    }
    final mismatch = draft.draft.groups.indexWhere((e) => !e.fullyPaid);
    if (mismatch < 0) return true;
    if (mismatch != draft.activeGroupIndex) {
      ref
          .read(paymentChangeDraftControllerProvider.notifier)
          .openGroup(mismatch);
    }
    return false;
  }

  Future<void> recalculate() async {
    final session = ref.read(paymentChangeContextControllerProvider);
    final changeContextState = session.asData?.value;
    if (state.isLoading ||
        session.isLoading ||
        changeContextState == null ||
        !changeContextState.context.eligible) {
      return;
    }
    final draft = paymentChangeDraftControllerProvider;
    final current = ref.read(draft);
    final group = current?.activeGroup;
    if (current == null || group == null) return;
    if (current.groupsNeedingRecalculation.isEmpty) return;
    final groups = current.draft.groups.where(
      (g) => current.groupsNeedingRecalculation.contains(g.representation),
    );
    final request = ref;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final repository = request.read(ecPaymentChangeRepositoryProvider);
      final params = await request.read(ecRequestParamsProvider().future);
      return Future.wait([
        for (final item in groups)
          repository.generatePaymentInstallments(
            params,
            PaymentChangeGenerationInputEntity(
              selection: changeContextState.selection,
              revision: changeContextState.original.revision!,
              representation: item.representation,
              baseDate: item.baseDate,
              conditionId: item.conditionId,
              amountOnly: true,
              discount: current.draft.discount,
              surcharge: current.draft.surcharge,
            ),
          ),
      ]);
    });
    if (!request.mounted ||
        !identical(
          request.read(paymentChangeContextControllerProvider),
          session,
        ) ||
        !identical(request.read(draft), current)) {
      return;
    }
    if (result.error
        case PaymentChangeFailureCode.staleRevision ||
            PaymentChangeFailureCode.paymentChangeBlocked ||
            PaymentChangeBlockReason()) {
      request.invalidate(paymentChangeContextControllerProvider);
      return;
    }
    state = result.whenData<void>((_) {});
    if (result.hasValue) {
      final edits = request.read(draft.notifier);
      edits.applyDueAmounts({
        for (final item in result.requireValue)
          item.representation: item.dueCents,
      });
    }
  }
}
