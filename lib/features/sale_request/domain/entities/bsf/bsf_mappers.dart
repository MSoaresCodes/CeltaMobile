import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/sale_request/domain/entities/entities.dart'
    hide ProductPackingCode;
import 'package:celta_inventario/utils/utils.dart';

extension ProductEntityToBSFProductItemEntity on ProductEntity {
  BSFProductItemEntity toBSFProductItemEntity() {
    final originalPriceCost = PriceCost == null
        ? null
        : _priceCost(source: PriceCost);
    final updatedPriceCost = originalPriceCost?.copyWith(
      saleRetailPricePractice:
          RetailPracticedPrice ?? originalPriceCost.saleRetailPricePractice,
      salePracticedInSaleRetail:
          RetailPracticedPrice ?? originalPriceCost.salePracticedInSaleRetail,
      wholeSalePricePractice:
          WholePracticedPrice ?? originalPriceCost.wholeSalePricePractice,
      salePracticedInWholeSale:
          WholePracticedPrice ?? originalPriceCost.salePracticedInWholeSale,
      eCommercePricePractice:
          ECommercePracticedPrice ?? originalPriceCost.eCommercePricePractice,
      salePracticedInECommerce:
          ECommercePracticedPrice ?? originalPriceCost.salePracticedInECommerce,
      mininumQuantityForWholeSale:
          MinimumWholeQuantity ?? originalPriceCost.mininumQuantityForWholeSale,
    );

    return _saleItem(
      name: Name,
      productCode: ProductCode,
      packingCode: ProductPackingCode,
      packing: PackingAbbreviation,
      packingQuantity: PackingQuantity?.toDouble(),
      packingText: PackingQuantity,
      plu: PLU,
      isFather: IsFatherOfGrate,
      eans: EANs,
      classCode: classCode,
      priceTypes: priceTypes,
      price: getPrice,
      priceCost: updatedPriceCost ?? originalPriceCost,
    );
  }
}

extension SaleRequestProductSummary on ProductSummaryEntity {
  BSFProductItemEntity toBSFProductItemEntity() {
    final retail = retailPracticedPrice ?? 0;
    return _saleItem(
      name: name,
      productCode: identity.productCode,
      packingCode: identity.productPackingCode,
      packing: packing,
      packingQuantity: packingQuantity,
      packingText: packingQuantity?.toString(),
      plu: plu,
      isFather: null,
      eans: eans,
      classCode: classCode,
      price: retail,
      priceCost: _priceCost(
        retail: retail,
        wholesale: wholePracticedPrice,
        minimum: minimumWholeQuantity,
      ),
      // Commerce returns only price rows that the operator may use.
      priceTypes: actionPrices
          ?.map(
            (row) => BSFProductPriceTypeEntity(
              priceTypeCode: row.priceTypeCode,
              name: row.name,
              allowsOffer: row.allowsOffer,
              salePrice: row.salePrice,
              offerPrice: row.offerPrice,
              minimumQuantity: row.minimumQuantity,
              effectiveMinimumQuantity: row.effectiveMinimumQuantity.toDouble(),
              classMinimumQuantity: row.classMinimumQuantity,
              isAllowedToUser: true,
            ),
          )
          .toList(growable: false),
    );
  }
}

BSFProductItemEntity _saleItem({
  required String? name,
  required int? productCode,
  required int? packingCode,
  required String? packing,
  required double? packingQuantity,
  required String? packingText,
  required String? plu,
  required bool? isFather,
  required List<String>? eans,
  required int? classCode,
  required List<BSFProductPriceTypeEntity>? priceTypes,
  required double price,
  required BSFPriceCostEntity? priceCost,
}) {
  return BSFProductItemEntity(
    product: BSFProductEntity(
      name: name,
      isAlcoholicProduct: false,
      isFatherOfGrate: isFather,
      fatherGrateCode: null,
      personalizedCode: packingCode?.toString() ?? productCode?.toString(),
      productPackingTypeString: packing,
      productPackingQuantity: packingQuantity,
      productPackingPriceLookUpString: plu,
      code: packingCode,
      productPackingPersonalizedCodeString: packingCode?.toString(),
      productPackingQuantityString: packingText,
      productPackingString: packingCode?.toString(),
      manufacturerString: null,
      productPackingSpecificationString: null,
      complement: null,
      consolidateGrateChildsInFiscalNote: null,
      fatherOfGrateIsLiberatedSale: null,
      isBasicBasketItem: null,
      isDesativate: null,
      isFloatingProduct: null,
      isOutOfLine: null,
      isPriceControlled: null,
      isProductForComplementFiscalNote: null,
      isReturnablePacking: null,
      isScheduledToUnify: null,
      legacyCode: null,
      practicePriceRoundRules: null,
      productPackingEanString: null,
      dateOfCadaster: null,
      dateOfDesativation: null,
      dateOutOfLine: null,
      dateLastChange: null,
      isDesativateString: null,
      eans: eans,
      productPackingSaleRetailPriceString: null,
      productPackingWholeSalePriceString: null,
      productPackingECommercePriceString: null,
      productPackingSupplierReferenceString: null,
      productPackingStockBalanceForSaleString: null,
      productPackingStockBalanceForBuyString: null,
      productPackingCurrentStockString: null,
      productEnterpriseCurveString: null,
      productPackingMininumQuantityForWholeSaleString: null,
      commercializationPackingDescription: null,
      commercializationPackingQuantity: null,
      sizeScale: null,
      inmetroNumber: null,
      useShallowSearch: null,
    ),
    saleBlockadeDiscountType: SaleBlockadeDiscountType.none,
    productPackingCode: packingCode,
    classCode: classCode,
    priceTypes: priceTypes,
    priceOrigin: SaleRequestPriceOrigin.estimate,
    ipi: null,
    icms: null,
    code: 0,
    fiscalCode: null,
    compositionChilds: null,
    eanCode: eans?.firstOrNull,
    freight: null,
    discounts: const [],
    expectedDeliveryDate: null,
    deliveryTax: null,
    increment: null,
    creditOnOrigin: null,
    compensation: null,
    quantity: null,
    value: price,
    priceCost: priceCost,
  );
}

BSFPriceCostEntity _priceCost({
  PriceCostEntity? source,
  double? retail,
  double? wholesale,
  double? minimum,
}) {
  return BSFPriceCostEntity(
    saleRetailPricePractice: retail ?? source?.RetailPracticedPrice,
    lastSaleRetailPrice: null,
    wholeSalePricePractice: wholesale ?? source?.WholePracticedPrice,
    lastWholeSalePrice: null,
    eCommercePricePractice: source?.ECommercePracticedPrice,
    lastECommercePrice: null,
    saleRetailOfferPractice: source?.RetailOfferPrice,
    lastSaleRetailOffer: null,
    wholeSaleOfferPractice: source?.WholeOfferPrice,
    lastWholeSaleOffer: null,
    eCommerceOfferPractice: source?.ECommerceOfferPrice,
    lastECommerceOffer: null,
    replacementCost: source?.ReplacementCost,
    lastReplacementCost: null,
    mediumReplacementCost: source?.ReplacementCostMidle,
    subsidizedReplacementCost: null,
    activeSubsidizedReplacementCost: null,
    liquidCost: source?.LiquidCost,
    lastLiquidCost: null,
    lastUnitValue: null,
    baseCalcIcmsSubstUnit: null,
    valueOfIcmsSubstUnit: null,
    valueOfIcmsOwnerUnit: null,
    mininumQuantityForWholeSale: minimum ?? source?.MinimumWholeQuantity,
    mediumLiquidCost: source?.LiquidCostMidle,
    subsidizedLiquidCost: null,
    activeSubsidizedLiquidCost: null,
    fiscalBaseCalcSubstitute: null,
    fiscalBaseCalcSubstitutePrevious: null,
    replacementCostReal: source?.RealCost,
    lastReplacementCostReal: null,
    liquidCostReal: source?.RealLiquidCost,
    lastLiquidCostReal: null,
    replacementCostFiscal: source?.FiscalCost,
    lastReplacementCostFiscal: null,
    liquidCostFiscal: source?.FiscalLiquidCost,
    lastLiquidCostFiscal: null,
    operationCost: source?.OperationalCost,
    bonusSubsidyValue: null,
    bonusSubsidyActiveValue: null,
    bonusSubsidyUnitaryValue: null,
    bonusSubsidyActiveUnitaryValue: null,
    isOfferInRetail: null,
    salePracticedTypeInSaleRetail: null,
    salePracticedInSaleRetail: retail,
    isOfferInWhole: null,
    salePracticedTypeInWholeSale: null,
    salePracticedInWholeSale: wholesale,
    isOfferInECommerce: null,
    salePriceTypePracticedInECommerce: null,
    salePracticedInECommerce: null,
  );
}

extension BSFProductItemEntityToProductEntity on BSFProductItemEntity {
  ProductEntity toProductEntity(int? enterpriseCode) {
    final retailPracticedPrice = (priceCost?.saleRetailOfferPractice ?? 0) > 0
        ? (priceCost?.saleRetailOfferPractice ?? 0)
        : priceCost?.saleRetailPricePractice ?? 0;

    final wholePracticedPrice = (priceCost?.wholeSaleOfferPractice ?? 0) > 0
        ? (priceCost?.wholeSaleOfferPractice ?? 0)
        : priceCost?.wholeSalePricePractice ?? 0;

    final eCommercePracticedPrice = (priceCost?.eCommerceOfferPractice ?? 0) > 0
        ? (priceCost?.eCommerceOfferPractice ?? 0)
        : priceCost?.eCommercePricePractice ?? 0;

    return ProductEntity(
      EnterpriseCode: enterpriseCode,
      ProductCode: product?.code,
      ProductPackingCode: productPackingCode,
      PLU: product?.productPackingPriceLookUpString,
      Name: product?.name,
      PackingQuantity: product?.productPackingQuantity?.toString(),
      PackingAbbreviation: product?.productPackingTypeString,
      Value: retailPracticedPrice,
      RetailPracticedPrice: retailPracticedPrice,
      RetailSalePrice: priceCost?.saleRetailPricePractice,
      RetailOfferPrice: priceCost?.saleRetailOfferPractice,
      WholePracticedPrice: wholePracticedPrice,
      WholeSalePrice: priceCost?.wholeSalePricePractice,
      WholeOfferPrice: priceCost?.wholeSaleOfferPractice,
      MinimumWholeQuantity: priceCost?.mininumQuantityForWholeSale,
      ECommercePracticedPrice: eCommercePracticedPrice,
      ECommerceSalePrice: priceCost?.eCommercePricePractice,
      ECommerceOfferPrice: priceCost?.eCommerceOfferPractice,
      OperationalCost: priceCost?.operationCost,
      ReplacementCost: priceCost?.replacementCost,
      ReplacementCostMidle: priceCost?.mediumReplacementCost,
      LiquidCost: priceCost?.liquidCost,
      LiquidCostMidle: priceCost?.mediumLiquidCost,
      RealCost: priceCost?.replacementCostReal,
      RealLiquidCost: priceCost?.liquidCostReal,
      FiscalCost: priceCost?.replacementCostFiscal,
      FiscalLiquidCost: priceCost?.liquidCostFiscal,
      PriceCost: priceCost?.toPriceCostEntity(),
      BalanceLabelType: null,
      StorageAreaAddress: null,
      BalanceLabelQuantity: null,
      PendantPrintLabel: null,
      AlterationPriceForAllPackings: null,
      IsFatherOfGrate: product?.isFatherOfGrate,
      IsChildOfGrate: null,
      InClass: null,
      classCode: classCode,
      priceTypes: priceTypes,
      MarkUpdateClassInAdjustSalePriceIndividual: null,
      StockByEnterpriseAssociateds: null,
      Stocks: null,
      LastBuyEntrances: null,
      EANs: eanCode != null ? [eanCode!] : null,
      ResearchOfPriceCode: null,
      ConcurrentCode: null,
      codigoInternoProEmb: null,
      codigoProEmb: null,
      quantidadeInvContProEmb: null,
      FormatedProduct: null,
      Quantidade_ProcRecebDocProEmb: null,
      ReferenciaXml_ProcRecebDocProEmb: null,
      DataValidade_ProcRecebDocProEmb: null,
    );
  }
}

extension BSFPriceCostEntityToPriceCostEntity on BSFPriceCostEntity {
  PriceCostEntity toPriceCostEntity() {
    return PriceCostEntity(
      RetailPracticedPrice: saleRetailPricePractice,
      RetailSalePrice: saleRetailPricePractice,
      RetailOfferPrice: saleRetailOfferPractice,
      RetailSuggestionPrice: null,
      RetailMinimumPrice: null,
      WholePracticedPrice: wholeSalePricePractice,
      WholeSalePrice: wholeSalePricePractice,
      WholeOfferPrice: wholeSaleOfferPractice,
      WholeSuggestionPrice: null,
      WholeMinimumPrice: null,
      ECommercePracticedPrice: eCommercePricePractice,
      ECommerceSalePrice: eCommercePricePractice,
      ECommerceOfferPrice: eCommerceOfferPractice,
      ECommerceSuggestionPrice: null,
      ECommerceMinimumPrice: null,
      MinimumWholeQuantity: mininumQuantityForWholeSale,
      OperationalCost: operationCost,
      ReplacementCost: replacementCost,
      ReplacementCostMidle: mediumReplacementCost,
      LiquidCost: liquidCost,
      LiquidCostMidle: mediumLiquidCost,
      RealCost: replacementCostReal,
      RealLiquidCost: liquidCostReal,
      FiscalCost: replacementCostFiscal,
      FiscalLiquidCost: liquidCostFiscal,
      RetailMargin: null,
      RetailOfferMargin: null,
      RetailMinimumMargin: null,
      WholeMargin: null,
      WholeOfferMargin: null,
      WholeMinimumMargin: null,
      ECommerceMargin: null,
      ECommerceOfferMargin: null,
      ECommerceMinimumMargin: null,
    );
  }
}
