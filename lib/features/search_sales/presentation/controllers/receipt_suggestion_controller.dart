import 'package:celta_inventario/core/presentation/controllers/enterprises/enterprises.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'receipt_suggestion_controller.g.dart';

@Riverpod(
  dependencies: [
    PaymentChangeContextController,
    PaymentChangeDraftController,
    PaymentChangeEditorController,
    PaymentChangePreviewController,
  ],
)
class ReceiptSuggestionController extends _$ReceiptSuggestionController {
  @override
  Future<ReceiptSuggestion?> build(PaymentReceiptInput input) async {
    final request = ref;
    final context = paymentChangeContextControllerProvider;
    final draft = paymentChangeDraftControllerProvider;
    final editor = paymentChangeEditorControllerProvider;
    final preview = paymentChangePreviewControllerProvider;
    final session = await request.read(context.future);
    bool current() =>
        request.mounted &&
        identical(request.read(context).asData?.value, session);
    if (!current()) return null;
    final original = session.original;
    final before = request.read(draft);
    if (!identical(original, session.context) ||
        input.query.enterpriseId != original.enterpriseId ||
        input.query.movementId != original.movementId ||
        session.startConditionId == null ||
        session.validationFailure != null ||
        original.revision == null ||
        original.customer == null ||
        before == null ||
        before.step != PaymentDraftStep.customer ||
        before.hasDraftChanges ||
        before.generatedGroups.isNotEmpty ||
        before.password.isNotEmpty) {
      return null;
    }
    final reading = input.reading;
    final cnpj = request
        .read(enterprisesStateControllerProvider())
        .asData
        ?.value
        .where((enterprise) => enterprise.Code == original.enterpriseId)
        .singleOrNull
        ?.CnpjNumber;
    final rejection = reading.rejectionFor(
      original,
      DateTime.now(),
      enterpriseCnpj: cnpj,
    );
    if (rejection != null) return ReceiptSuggestion(rejection);

    final edits = request.read(draft.notifier);
    edits.startPayments();
    final groups = before.draft.groups;
    if ((reading.paymentType == ReceiptMethod.creditCard &&
            reading.installmentCount == null) ||
        (reading.installmentCount ?? 1) > 1 ||
        groups.length > PaymentGroupPosition.values.length ||
        groups.any((group) => group.dueCents <= 0)) {
      return const ReceiptSuggestion(.manualSchedule);
    }

    // Only undo our own changes. An operator edit owns the newer draft.
    ReceiptSuggestion? failed(PaymentChangeDraftState expected, Object? error) {
      if (!current() || !identical(request.read(draft), expected)) return null;
      request.invalidate(draft);
      request.invalidate(preview);
      if (error == PaymentChangeFailureCode.staleRevision ||
          error == PaymentChangeFailureCode.paymentChangeBlocked ||
          error is PaymentChangeBlockReason) {
        request.invalidate(context);
        return const ReceiptSuggestion(.staleContext);
      }
      throw error ?? PaymentChangeFailureCode.invalidResponse;
    }

    for (final position in PaymentGroupPosition.values.take(groups.length)) {
      if (position != PaymentGroupPosition.first) edits.openGroup(position);
      final pending = request.read(draft)!;
      final generated = await request
          .read(editor.notifier)
          .generateInstallments(
            PaymentChangeReplacementScheduleEntity(
              count: 1,
              firstDueDate: groups[position.code].baseDate,
            ),
            isActive: current,
          );
      if (!current()) return null;
      if (!generated) return failed(pending, request.read(editor).error);
    }
    if (groups.length > 1) edits.openGroup(.first);
    final suggestion = edits.applyReceipt(reading, original: original);
    if (suggestion.resolution != ReceiptResolution.readyForPreview) {
      return suggestion;
    }
    final allocated = request.read(draft)!;
    final result = await request
        .read(editor.notifier)
        .prepareReview(isActive: current);
    if (!current()) return null;
    if (result == null) return failed(allocated, request.read(preview).error);
    return suggestion;
  }
}
