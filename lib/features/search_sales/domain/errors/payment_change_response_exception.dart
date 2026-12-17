import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeResponseException implements Exception {
  final int statusCode;
  final PaymentChangeFailureEntity failure;

  const PaymentChangeResponseException({
    required this.statusCode,
    required this.failure,
  });
}
