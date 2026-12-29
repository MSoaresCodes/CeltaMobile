import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class ReceiptSuggestion {
  const ReceiptSuggestion(
    this.resolution, {
    this.candidates = const [],
    this.restrictionDescription,
    this.recipientUnverified = false,
    this.remainingCents,
    this.target,
    this.preselection,
  });

  final ReceiptResolution resolution;
  final List<PaymentChangeReplacementMethodEntity> candidates;
  final String? restrictionDescription;
  final bool recipientUnverified;
  final int? remainingCents;
  final PaymentChangePortionEntity? target;
  final PaymentChangeAllocationEntity? preselection;

  // No transaction-reference lookup is available in the current ERP context.
  bool get duplicateCheckUnavailable => true;
}
