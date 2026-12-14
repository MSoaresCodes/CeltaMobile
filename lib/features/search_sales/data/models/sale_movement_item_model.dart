import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class SaleMovementItemModel extends SaleMovementItemEntity {
  const SaleMovementItemModel._({
    required super.id,
    required super.enterpriseId,
    required super.fiscalNoteTypeId,
    required super.sellerId,
    required super.documentNumber,
    required super.cashierNumber,
    required super.motiveCancellation,
    required super.userCancellation,
    required super.dateHourOfBilling,
    required super.dateHourOfCancellation,
    required super.totalLiquid,
    required super.isCancelled,
    required super.fiscalNoteType,
    required super.customer,
    required super.seller,
    required super.products,
    required super.paymentFinalizations,
  });

  factory SaleMovementItemModel.fromJson(Map json) => SaleMovementItemModel._(
    id: json['id'] as int?,
    enterpriseId: json['enterpriseId'] as int?,
    fiscalNoteTypeId: json['fiscalNoteTypeId'] as int?,
    sellerId: json['sellerId'] as int?,
    documentNumber: json['documentNumber'] as String?,
    cashierNumber: json['cashierNumber'] as String?,
    motiveCancellation: json['motiveCancellation'] as String?,
    userCancellation: json['userCancellation'] as String?,
    dateHourOfBilling: json['dateHourOfBilling'] == null
        ? null
        : DateTime.parse(json['dateHourOfBilling'] as String),
    dateHourOfCancellation: json['dateHourOfCancellation'] == null
        ? null
        : DateTime.parse(json['dateHourOfCancellation'] as String),
    totalLiquid: (json['totalLiquid'] as num?)?.toDouble(),
    isCancelled: json['isCancelled'] as bool?,
    fiscalNoteType: json['fiscalNoteType'] == null
        ? null
        : SaleMovementFiscalNoteModel.fromJson(json['fiscalNoteType'] as Map),
    customer: json['customer'] == null
        ? null
        : SaleMovementCustomerModel.fromJson(json['customer'] as Map),
    seller: json['seller'] == null
        ? null
        : SaleMovementSellerModel.fromJson(json['seller'] as Map),
    products: (json['products'] as List?)
        ?.map((item) => SaleMovementProductModel.fromJson(item as Map))
        .toList(),
    paymentFinalizations: (json['paymentFinalizations'] as List?)
        ?.map((item) => SaleMovementFinalizationModel.fromJson(item as Map))
        .toList(),
  );

  factory SaleMovementItemModel.fromEntity(SaleMovementItemEntity entity) =>
      SaleMovementItemModel._(
        id: entity.id,
        enterpriseId: entity.enterpriseId,
        fiscalNoteTypeId: entity.fiscalNoteTypeId,
        sellerId: entity.sellerId,
        documentNumber: entity.documentNumber,
        cashierNumber: entity.cashierNumber,
        motiveCancellation: entity.motiveCancellation,
        userCancellation: entity.userCancellation,
        dateHourOfBilling: entity.dateHourOfBilling,
        dateHourOfCancellation: entity.dateHourOfCancellation,
        totalLiquid: entity.totalLiquid,
        isCancelled: entity.isCancelled,
        fiscalNoteType: entity.fiscalNoteType == null
            ? null
            : SaleMovementFiscalNoteModel.fromEntity(entity.fiscalNoteType!),
        customer: entity.customer == null
            ? null
            : SaleMovementCustomerModel.fromEntity(entity.customer!),
        seller: entity.seller == null
            ? null
            : SaleMovementSellerModel.fromEntity(entity.seller!),
        products: entity.products
            ?.map((item) => SaleMovementProductModel.fromEntity(item))
            .toList(),
        paymentFinalizations: entity.paymentFinalizations
            ?.map((item) => SaleMovementFinalizationModel.fromEntity(item))
            .toList(),
      );

  SaleMovementItemEntity toEntity() => SaleMovementItemEntity(
    id: id,
    enterpriseId: enterpriseId,
    fiscalNoteTypeId: fiscalNoteTypeId,
    sellerId: sellerId,
    documentNumber: documentNumber,
    cashierNumber: cashierNumber,
    motiveCancellation: motiveCancellation,
    userCancellation: userCancellation,
    dateHourOfBilling: dateHourOfBilling,
    dateHourOfCancellation: dateHourOfCancellation,
    totalLiquid: totalLiquid,
    isCancelled: isCancelled,
    fiscalNoteType: fiscalNoteType == null
        ? null
        : (fiscalNoteType as SaleMovementFiscalNoteModel).toEntity(),
    customer: customer == null
        ? null
        : (customer as SaleMovementCustomerModel).toEntity(),
    seller: seller == null
        ? null
        : (seller as SaleMovementSellerModel).toEntity(),
    products: products
        ?.map((item) => (item as SaleMovementProductModel).toEntity())
        .toList(),
    paymentFinalizations: paymentFinalizations
        ?.map((item) => (item as SaleMovementFinalizationModel).toEntity())
        .toList(),
  );

  Map toJson() => {
    'id': id,
    'enterpriseId': enterpriseId,
    'fiscalNoteTypeId': fiscalNoteTypeId,
    'sellerId': sellerId,
    'documentNumber': documentNumber,
    'cashierNumber': cashierNumber,
    'motiveCancellation': motiveCancellation,
    'userCancellation': userCancellation,
    'dateHourOfBilling': dateHourOfBilling?.toIso8601String(),
    'dateHourOfCancellation': dateHourOfCancellation?.toIso8601String(),
    'totalLiquid': totalLiquid,
    'isCancelled': isCancelled,
    'fiscalNoteType': (fiscalNoteType as SaleMovementFiscalNoteModel?)
        ?.toJson(),
    'customer': (customer as SaleMovementCustomerModel?)?.toJson(),
    'seller': (seller as SaleMovementSellerModel?)?.toJson(),
    'products': products
        ?.map((item) => (item as SaleMovementProductModel).toJson())
        .toList(),
    'paymentFinalizations': paymentFinalizations
        ?.map((item) => (item as SaleMovementFinalizationModel).toJson())
        .toList(),
  };
}
