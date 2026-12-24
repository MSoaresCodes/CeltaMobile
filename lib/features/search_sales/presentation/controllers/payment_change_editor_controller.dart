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

  Future<PaymentChangeDraftEntity?> prepareReview() async {
    if (state.isLoading) return null;
    await recalculate();
    if (!ref.mounted || state.isLoading) return null;
    final draft = ref.read(paymentChangeDraftControllerProvider);
    final session = ref
        .read(paymentChangeContextControllerProvider)
        .asData
        ?.value;
    if (session == null ||
        draft == null ||
        draft.activeGroup == null ||
        draft.groupsNeedingRecalculation.isNotEmpty) {
      return null;
    }
    final mismatch = draft.draft.groups.indexWhere((e) => !e.fullyPaid);
    if (mismatch >= 0) {
      ref
          .read(paymentChangeDraftControllerProvider.notifier)
          .openGroup(mismatch);
      return null;
    }

    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final repository = ref.read(ecPaymentChangeRepositoryProvider);
      final params = await ref.read(ecRequestParamsProvider().future);
      return repository.previewPayments(
        params,
        session.getSaveInput(draft.draft),
      );
    });
    if (!ref.mounted ||
        !identical(draft, ref.read(paymentChangeDraftControllerProvider)) ||
        !identical(
          session,
          ref.read(paymentChangeContextControllerProvider).asData?.value,
        )) {
      return null;
    }
    state = result.whenData<void>((_) {});
    return result.value;
  }

  Future<bool> generateInstallments(
    PaymentChangeReplacementScheduleEntity schedule,
  ) async {
    final session = ref.read(paymentChangeContextControllerProvider);
    final selection = session.asData?.value;
    final current = ref.read(paymentChangeDraftControllerProvider);
    final group = current?.activeGroup;
    if (state.isLoading ||
        session.isLoading ||
        selection == null ||
        !selection.context.eligible ||
        current == null ||
        group == null) {
      return false;
    }
    final revision = selection.original.revision;
    final options = selection.context.replacementOptions;
    final atSightId = options?.atSightConditionId;
    final manualId = options?.manualConditionId;
    final unavailable = selection.replacementUnavailableReason;
    if (unavailable != null) {
      state = AsyncError(unavailable, StackTrace.current);
      return false;
    }
    if (atSightId == null ||
        atSightId <= 0 ||
        manualId == null ||
        manualId <= 0 ||
        atSightId == manualId ||
        revision == null) {
      state = AsyncError(
        PaymentChangeFailureCode.invalidResponse,
        StackTrace.current,
      );
      return false;
    }

    bool isCurrent() =>
        ref.mounted &&
        identical(ref.read(paymentChangeContextControllerProvider), session) &&
        identical(ref.read(paymentChangeDraftControllerProvider), current);

    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final params = await ref.read(ecRequestParamsProvider().future);
      if (!isCurrent()) return null;
      final atSight =
          schedule.count == 1 && schedule.firstDueDate == group.baseDate;
      return ref
          .read(ecPaymentChangeRepositoryProvider)
          .generatePaymentInstallments(
            params,
            PaymentChangeGenerationInputEntity(
              selection: selection.selection,
              revision: revision,
              representation: group.representation,
              baseDate: group.baseDate,
              conditionId: atSight ? atSightId : manualId,
              replacementSchedule: schedule,
              discount: current.draft.discount,
              surcharge: current.draft.surcharge,
            ),
          );
    });
    if (!isCurrent()) return false;
    final generated = result.value;
    if (generated != null && generated.representation != group.representation) {
      state = AsyncError(
        PaymentChangeFailureCode.invalidResponse,
        StackTrace.current,
      );
      return false;
    }
    state = result.whenData<void>((_) {});
    if (generated == null) return false;
    ref
        .read(paymentChangeDraftControllerProvider.notifier)
        .applyGeneratedSchedule(generated);
    return true;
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
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final repository = ref.read(ecPaymentChangeRepositoryProvider);
      final params = await ref.read(ecRequestParamsProvider().future);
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
    if (!ref.mounted ||
        !identical(ref.read(paymentChangeContextControllerProvider), session) ||
        !identical(ref.read(draft), current)) {
      return;
    }
    if (result.error
        case PaymentChangeFailureCode.staleRevision ||
            PaymentChangeFailureCode.paymentChangeBlocked ||
            PaymentChangeBlockReason()) {
      ref.invalidate(paymentChangeContextControllerProvider);
      return;
    }
    state = result.whenData<void>((_) {});
    if (result.hasValue) {
      final edits = ref.read(draft.notifier);
      edits.applyDueAmounts({
        for (final item in result.requireValue)
          item.representation: item.dueCents,
      });
    }
  }
}
