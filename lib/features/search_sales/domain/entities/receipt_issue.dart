import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

enum ReceiptIssue {
  unknownDocument(ReceiptResolution.uncertainExtraction),
  unsupportedDocument(ReceiptResolution.unsupportedDocument),
  unknownMethod(ReceiptResolution.uncertainExtraction),
  missingAmount(ReceiptResolution.uncertainExtraction),
  missingDate(ReceiptResolution.uncertainExtraction),
  unknownStatus(ReceiptResolution.uncertainExtraction),
  scheduled(ReceiptResolution.invalidStatus),
  pending(ReceiptResolution.invalidStatus),
  cancelled(ReceiptResolution.invalidStatus),
  reversed(ReceiptResolution.invalidStatus),
  futureDate(ReceiptResolution.invalidStatus),
  wrongCurrency(ReceiptResolution.wrongCurrency),
  recipientMismatch(ReceiptResolution.recipientMismatch),
  excessiveAmount(ReceiptResolution.excessiveAmount),
  differentDate(null),
  partialPayment(null),
  recipientUnverified(null);

  const ReceiptIssue(this.rejection);
  final ReceiptResolution? rejection;
}
