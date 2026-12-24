import 'dart:async';

import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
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
      paymentChangeDraftControllerProvider.select(
        (s) => (s?.draft, s?.activeGroupIndex),
      ),
    );
    return null;
  }

  Future<PaymentChangeDraftEntity?> load(
    PaymentChangeContextState session,
    PaymentChangeDraftState draft,
  ) async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final repository = ref.read(ecPaymentChangeRepositoryProvider);
      final params = await ref.read(ecRequestParamsProvider().future);
      return repository.previewPayments(
        params,
        session.getSaveInput(draft.draft),
      );
    });
    if (!ref.mounted) return null;
    state = result;
    return result.value;
  }

  void clear() => ref.invalidateSelf();
}
