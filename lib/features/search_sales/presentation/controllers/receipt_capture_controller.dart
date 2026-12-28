import 'dart:io';

import 'package:celta_inventario/core/presentation/controllers/enterprises/enterprises.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:flutter/painting.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'receipt_capture_controller.g.dart';

@riverpod
class ReceiptCaptureController extends _$ReceiptCaptureController {
  @override
  ReceiptCaptureOperation build() => ReceiptCaptureOperation.idle;

  Future<T?> _run<T>(
    ReceiptCaptureOperation operation,
    Future<T?> Function() action,
  ) async {
    if (state != ReceiptCaptureOperation.idle) return null;
    state = operation;
    try {
      return await action();
    } finally {
      if (ref.mounted) state = ReceiptCaptureOperation.idle;
    }
  }

  Future<String?> pick({Future<String?> Function()? camera}) => _run(
    ReceiptCaptureOperation.picking,
    camera ?? ref.read(receiptRepositoryProvider).pick,
  );

  Future<PaymentReceiptInput?> read(SaleMovementQuery query, String path) =>
      _run(ReceiptCaptureOperation.reading, () async {
        final reading = await ref.read(receiptRepositoryProvider).read(path);
        return PaymentReceiptInput(query, path, reading);
      });

  List<ReceiptIssue> check(PaymentReceiptInput input) {
    final query = input.query;
    final details = saleMovementDetailsProvider(query);
    final sale = ref.exists(details) ? ref.read(details).asData?.value : null;
    final cnpj = ref
        .read(enterprisesStateControllerProvider())
        .asData
        ?.value
        .where((enterprise) => enterprise.Code == query.enterpriseId)
        .singleOrNull
        ?.CnpjNumber;
    return input.reading.issuesFor(
      today: DateTime.now(),
      saleDate: sale?.dateHourOfBilling ?? query.billingDay,
      netCents: sale?.totalLiquid == null
          ? null
          : (sale!.totalLiquid! * 100).round(),
      enterpriseCnpj: cnpj,
    );
  }

  // Capture the dependency while mounted. The file may arrive after disposal.
  Future<void> Function(String) get releaseImage {
    final repository = ref.read(receiptRepositoryProvider);
    return (path) async {
      try {
        await FileImage(File(path)).evict();
      } finally {
        await repository.release(path);
      }
    };
  }
}
