import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class ReceiptReadingEntity extends Equatable {
  const ReceiptReadingEntity({
    required this.paymentType,
    required this.documentType,
    required this.transactionStatus,
    this.amountCents,
    this.currency,
    this.paymentDate,
    this.recipientCnpj,
    this.installmentCount,
    this.transactionReference,
  });

  final ReceiptMethod paymentType;
  final ReceiptDocument documentType;
  final ReceiptStatus transactionStatus;
  final int? amountCents;
  final String? currency;
  final String? paymentDate;
  final String? recipientCnpj;
  final int? installmentCount;
  final String? transactionReference;

  @override
  List<Object?> get props => [
    paymentType,
    documentType,
    transactionStatus,
    amountCents,
    currency,
    paymentDate,
    recipientCnpj,
    installmentCount,
    transactionReference,
  ];
}
