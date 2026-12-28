import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

/// Only the pushed payment page owns this input. Never serialize it for restoration.
class PaymentReceiptInput {
  const PaymentReceiptInput(this.query, this.imagePath, this.reading);

  final SaleMovementQuery query;
  final String imagePath;
  final ReceiptReadingEntity reading;

  Object? toJson() => null;
}
