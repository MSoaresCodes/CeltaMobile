import 'dart:async';

import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'payment_change_preview_controller.g.dart';

@Riverpod(
  dependencies: [PaymentChangeContextController, PaymentChangeDraftController],
)
class PaymentChangePreviewController extends _$PaymentChangePreviewController {
  @override
  FutureOr<PaymentChangeDraftEntity?> build() {
    ref.watch(paymentChangeContextControllerProvider);
    ref.watch(
      paymentChangeDraftControllerProvider.select((s) => s?.draft),
    );
    return null;
  }

  Future<PaymentChangeDraftEntity?> load() async {
    if (state.isLoading) return null;

    final session = ref
        .read(paymentChangeContextControllerProvider)
        .asData
        ?.value;
    final draft = ref.read(paymentChangeDraftControllerProvider);
    if (session == null || draft == null || !draft.readyForReview(session)) {
      return null;
    }
    if (state.value != null) return state.value;
    final request = ref;
    bool isCurrent() {
      if (!request.mounted) return false;
      final selection = request.read(paymentChangeContextControllerProvider);
      return identical(selection.asData?.value, session) &&
          identical(request.read(paymentChangeDraftControllerProvider), draft);
    }

    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final repository = ref.read(ecPaymentChangeRepositoryProvider);
      final params = await ref.read(ecRequestParamsProvider().future);
      if (!isCurrent()) return null;
      return repository.previewPayments(
        params,
        session.getSaveInput(draft.draft),
      );
    });
    if (!isCurrent()) {
      if (request.mounted) state = const AsyncData(null);
      return null;
    }
    state = result;
    return result.value;
  }
}
