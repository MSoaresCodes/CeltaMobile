import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class ReceiptReadingEntity extends Equatable {
  const ReceiptReadingEntity({
    required this.paymentType,
    required this.documentType,
    required this.transactionStatus,
    this.amountCents,
    this.currency,
    this.cardBrand,
    this.acquirer,
    this.paymentDate,
    this.invalidPaymentDate,
    this.hasPayerDetails = false,
    this.recipientCnpj,
    this.installmentCount,
    this.transactionReference,
  });

  final ReceiptMethod paymentType;
  final ReceiptDocument documentType;
  final ReceiptStatus transactionStatus;
  final int? amountCents;
  final String? currency;
  final ReceiptCardBrand? cardBrand;
  final ReceiptAcquirer? acquirer;
  final String? paymentDate;
  final String? invalidPaymentDate;
  final bool hasPayerDetails;
  final String? recipientCnpj;
  final int? installmentCount;
  final String? transactionReference;

  ReceiptReadingEntity withPaymentDate(DateTime date) => ReceiptReadingEntity(
    paymentType: paymentType,
    documentType: documentType,
    transactionStatus: transactionStatus,
    amountCents: amountCents,
    currency: currency,
    cardBrand: cardBrand,
    acquirer: acquirer,
    paymentDate: date.toIso8601String().split('T').first,
    hasPayerDetails: hasPayerDetails,
    recipientCnpj: recipientCnpj,
    installmentCount: installmentCount,
    transactionReference: transactionReference,
  );

  @override
  List<Object?> get props => [
    paymentType,
    documentType,
    transactionStatus,
    amountCents,
    currency,
    cardBrand,
    acquirer,
    paymentDate,
    invalidPaymentDate,
    hasPayerDetails,
    recipientCnpj,
    installmentCount,
    transactionReference,
  ];
}
