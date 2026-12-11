import 'dart:async';

import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/presentation/controllers/request_type/request_type.dart';
import 'package:celta_inventario/core/presentation/controllers/resource/resource.dart';
import 'package:celta_inventario/exceptions/exceptions.dart';
import 'package:celta_inventario/features/sale_request/domain/entities/entities.dart';
import 'package:celta_inventario/features/sale_request/presentation/controllers/insert_update/insert_update.dart';
import 'package:celta_inventario/features/sale_request/providers.dart';
import 'package:celta_inventario/localization/localization.dart';
import 'package:celta_inventario/localization/providers.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'insert_update_state_controller.g.dart';

@Riverpod(
  keepAlive: true,
  dependencies: [
    saleRequestArgs,
    SaleRequestDetailsStateController,
    localBsfSaleRequestDraftRepository,
  ],
) //It is invalidating when close the page
class InsertUpdateStateController extends _$InsertUpdateStateController {
  AppLocalizations get _l10n => ref.read(appLocalizationsProvider);

  BSFSaleRequestEntity? _lastProcessedSaleRequest;
  Timer? _debounceTimer;
  static const _priceResolver = SaleRequestPriceTypeResolver();
  final _searchPricingByPackingCode = <int, BSFProductItemEntity>{};

  @override
  FutureOr<BSFSaleRequestEntity> build() async {
    _searchPricingByPackingCode.clear();
    _lastProcessedSaleRequest = null;
    ref.read(
      canAccessResourceStateControllerProvider(
        BsRoutine.saleRequest,
        BsResource.saleRequestChangeTPrice,
      ),
    );

    final args = ref.watch(saleRequestArgsProvider);

    ref.onDispose(() {
      _debounceTimer?.cancel();
    });

    final BSFSaleRequestEntity initialValue;
    if (args.saleRequestId == 0) {
      final savedDraft = await ref
          .read(localBsfSaleRequestDraftRepositoryProvider)
          .load(
            enterpriseCode: args.enterpriseCode,
            requestTypeCode: args.requestTypeCode ?? 0,
          );
      if (savedDraft != null) {
        return savedDraft;
      }

      final selectedRequest = ref.read(
        requestTypeStateControllerProvider(
          Modules.saleRequest,
          args.enterpriseCode,
        ).select(
          (s) =>
              s.value?.firstWhereOrNull((e) => e.code == args.requestTypeCode),
        ),
      );
      if (selectedRequest == null) {
        throw AppException.localized(CoreFailure.orderTemplateNotFound);
      }
      //!inserting
      initialValue = BSFSaleRequestEntity.empty().copyWith(
        requestType: selectedRequest,
      );
    } else {
      initialValue = await ref.read(
        saleRequestDetailsStateControllerProvider(args).future,
      );
    }

    _lastProcessedSaleRequest = initialValue;
    return initialValue;
  }

  @override
  set state(AsyncValue<BSFSaleRequestEntity> newState) {
    super.state = newState;

    final args = ref.read(saleRequestArgsProvider);
    if (newState is AsyncData<BSFSaleRequestEntity> &&
        args.saleRequestId == 0) {
      _debounceTimer?.cancel();
      _debounceTimer = Timer(const Duration(milliseconds: 500), () {
        ref
            .read(localBsfSaleRequestDraftRepositoryProvider)
            .save(
              newState.value,
              enterpriseCode: args.enterpriseCode,
              requestTypeCode: args.requestTypeCode ?? 0,
            );
      });
    }
  }

  BSFSaleRequestEntity? get lastProcessedSaleRequest =>
      _lastProcessedSaleRequest;

  bool get needsProcessing {
    if (state is! AsyncData<BSFSaleRequestEntity>) return false;
    return state.value!.needsProcessingComparedTo(_lastProcessedSaleRequest);
  }

  bool get requiresPriceConfirmation =>
      state.value?.products?.any(
        (item) =>
            item.priceOrigin == SaleRequestPriceOrigin.estimate &&
            (item.priceTypeCode != null || item.value == null),
      ) ??
      false;

  bool usesTablePreview(BSFProductItemEntity item) =>
      _priceResolver.shouldPreviewTablePrices(
        state.value?.requestType,
        [item].followedBy(state.value?.products ?? const []),
      );

  // ProcessCart can omit the class and table rows supplied by product search.
  BSFProductItemEntity _restoreSearchPricingForPacking(
    BSFProductItemEntity item,
  ) {
    final inputs = _searchPricingByPackingCode[item.productPackingCode];
    return inputs == null || item.priceTypes != null
        ? item
        : item.copyWith(
            classCode: inputs.classCode,
            priceTypes: inputs.priceTypes,
          );
  }

  String? priceTableName(BSFProductItemEntity item) =>
      (item.priceTypes ??
              _searchPricingByPackingCode[item.productPackingCode]?.priceTypes)
          ?.firstWhereOrNull((row) => row.priceTypeCode == item.priceTypeCode)
          ?.name;

  List<BSFProductItemEntity> _recalculateCartItemPricesLocally(
    List<BSFProductItemEntity> items,
    BSFRequestTypeEntity? template,
  ) {
    if (!_priceResolver.shouldPreviewTablePrices(template, items)) return items;
    return _priceResolver
        .resolveCart(
          items: items.map(_restoreSearchPricingForPacking),
          requestType: template,
          level: _priceResolver.releaseLevelForTemplate(template),
        )
        .map((line) => _priceResolver.itemWithResolvedPrice(line, template))
        .toList();
  }

  void _commitProducts(List<BSFProductItemEntity> items) {
    for (final item in items) {
      final packing = item.productPackingCode;
      if (packing != null && packing > 0 && item.priceTypes != null) {
        _searchPricingByPackingCode[packing] = item;
      }
    }
    state = AsyncData(state.value!.copyWith(products: items));
  }

  BSFProductItemEntity previewQuantity(
    BSFProductItemEntity item,
    double quantity,
  ) {
    final current = state.value!;
    final preview = _priceResolver.resolveCart(
      items: (current.products ?? const <BSFProductItemEntity>[]).map(
        _restoreSearchPricingForPacking,
      ),
      requestType: current.requestType,
      level: _priceResolver.releaseLevelForTemplate(current.requestType),
      change: SaleRequestQuantityChange(
        item: _restoreSearchPricingForPacking(
          item,
        ).copyWith(priceOrigin: SaleRequestPriceOrigin.estimate),
        quantity: quantity,
        addToExistingQuantity: false,
      ),
    );
    final line = preview.firstWhereOrNull((e) => _samePacking(e.item, item));
    return line == null
        ? item
        : _priceResolver.itemWithResolvedPrice(line, current.requestType);
  }

  List<BSFProductItemEntity> previewSearchProducts({
    required List<BSFProductItemEntity>? cartItems,
    required BSFRequestTypeEntity? template,
    required List<ProductEntity> products,
  }) {
    final cart = cartItems ?? const <BSFProductItemEntity>[];
    final byPacking = {
      for (final item in cart)
        if ((item.productPackingCode ?? 0) > 0) item.productPackingCode: item,
    };
    final byPlu = {
      for (final item in cart)
        item.product?.productPackingPriceLookUpString: item,
    };
    final searchItems = products
        .map((product) => product.toBSFProductItemEntity())
        .toList();
    final existing = [
      for (final item in searchItems)
        byPacking[item.productPackingCode] ??
            ((item.productPackingCode ?? 0) <= 0
                ? byPlu[item.product?.productPackingPriceLookUpString]
                : null),
    ];
    if (!_priceResolver.shouldPreviewTablePrices(template, [
      ...cart,
      ...searchItems,
    ])) {
      return List.generate(
        products.length,
        (index) => existing[index] ?? searchItems[index],
      );
    }
    final previews = _priceResolver
        .resolveCart(
          items: cart.map(_restoreSearchPricingForPacking),
          requestType: template,
          level: _priceResolver.releaseLevelForTemplate(template),
          unitPricesForSearchedItemsAtQuantityOne: [
            for (var index = 0; index < searchItems.length; index++)
              if (existing[index] == null)
                searchItems[index].copyWith(quantity: 1),
          ],
        )
        .iterator;
    return List.generate(products.length, (index) {
      final selected = existing[index];
      if (selected != null) return selected;
      previews.moveNext();
      return _priceResolver
          .itemWithResolvedPrice(previews.current, template)
          .copyWith(quantity: 0);
    });
  }

  bool _samePacking(BSFProductItemEntity a, BSFProductItemEntity b) {
    final aCode = a.productPackingCode ?? 0;
    final bCode = b.productPackingCode ?? 0;
    if (aCode > 0 && bCode > 0) return aCode == bCode;
    final plu = a.product?.productPackingPriceLookUpString;
    return plu != null && plu == b.product?.productPackingPriceLookUpString;
  }

  (List<BSFProductItemEntity>, int) _getItemsAndIndex(
    BSFProductItemEntity item,
  ) {
    final current = state.value!;
    final items = List<BSFProductItemEntity>.from(current.products ?? []);

    final index = items.indexWhere((other) => _samePacking(other, item));

    return (items, index);
  }

  (String? errorMessage, List<BSFSaleRequestSanitizationAction> actions)
  addItem(ProductEntity product) {
    if (state is! AsyncData<BSFSaleRequestEntity>) {
      return (null, const []);
    }
    final searchItem = product.toBSFProductItemEntity();
    final usePreview = usesTablePreview(searchItem);
    if (!usePreview && product.getPrice <= 0) {
      return (_l10n.thisProductHasNoPrice, const []);
    }

    final (items, index) = _getItemsAndIndex(searchItem);
    final BSFProductItemEntity targetItem;

    if (index != -1) {
      targetItem = items[index].copyWith(
        clearManualPrice: true,
        quantity: (items[index].quantity ?? 0) + 1,
        classCode: product.classCode,
        priceTypes: product.priceTypes,
      );
    } else {
      targetItem = searchItem.copyWith(quantity: 1);
    }

    if (index != -1) {
      items[index] = targetItem;
    } else {
      items.add(targetItem);
    }

    final priced = _recalculateCartItemPricesLocally(
      items,
      state.value!.requestType,
    );
    final effective = priced[index == -1 ? priced.length - 1 : index];
    if (effective.value != null && effective.value! <= 0) {
      return (_l10n.thisProductHasNoPrice, const []);
    }
    if (effective.value != null && effective.totalLiquid < 0) {
      return (_l10n.theProductSNetAmountCannotBeNegative, const []);
    }
    _commitProducts(priced);
    return (null, const []);
  }

  void removeItem(BSFProductItemEntity item) {
    if (state is! AsyncData<BSFSaleRequestEntity>) return;

    final (items, index) = _getItemsAndIndex(item);

    if (index != -1) {
      items.removeAt(index);
      _commitProducts(
        _recalculateCartItemPricesLocally(items, state.value!.requestType),
      );
    }
  }

  (String? errorMessage, List<BSFSaleRequestSanitizationAction> actions)
  increaseOrDecreaseUnit(
    BSFProductItemEntity item,
    bool isAdding, {
    bool onlyValidating = false,
  }) {
    if (state is! AsyncData<BSFSaleRequestEntity>) {
      return (null, const []);
    }

    final pc = item.priceCost;
    double price = item.value ?? 0;
    final minWhole = pc?.mininumQuantityForWholeSale ?? 0;
    final wholePrice = item.wholePrice;
    final retailPrice = item.retailPrice;

    final usePreview = usesTablePreview(item);
    if (!usePreview && item.hasNoPrice) {
      return (_l10n.thisProductHasNoPrice, const []);
    }

    final newQuantity = isAdding
        ? (item.quantity ?? 0) + 1
        : (item.quantity ?? 0) - 1;

    if (newQuantity <= 0) {
      if (!onlyValidating) {
        removeItem(item);
      }
      return (null, const []);
    }

    final (items, index) = _getItemsAndIndex(item);

    if (index == -1) {
      final args = ref.read(saleRequestArgsProvider);
      final productEntity = item.toProductEntity(args.enterpriseCode);
      final tempItem = productEntity.toBSFProductItemEntity().copyWith(
        quantity: 1,
      );
      final prospective = usePreview ? previewQuantity(item, 1) : tempItem;
      if (prospective.value != null && prospective.totalLiquid <= 0) {
        return (_l10n.theProductSNetAmountMustBeGreaterThanZero, const []);
      }
      if (!onlyValidating) {
        return addItem(productEntity);
      }
      return (null, const []);
    } else {
      if (!usePreview && pc != null) {
        if (minWhole > 0 && newQuantity >= minWhole && wholePrice > 0) {
          price = wholePrice;
        } else if (retailPrice > 0) {
          price = retailPrice;
        }
      }

      final template = state.value!.requestType;
      items[index] = items[index].copyWith(
        quantity: newQuantity,
        value: price,
        clearManualPrice: true,
      );
      final priced = _recalculateCartItemPricesLocally(items, template);
      final effective = priced[index];
      final (
        sanitizedItem,
        actions,
      ) = BSFSaleRequestSanitizer.sanitizeProductQuantityChange(
        effective,
        newQuantity,
        effective.value ?? 0,
      );

      if (effective.value != null && sanitizedItem.totalLiquid <= 0) {
        return (_l10n.theProductSNetAmountMustBeGreaterThanZero2, const []);
      }

      if (!onlyValidating) {
        priced[index] = effective.value == null
            ? sanitizedItem.copyWith(annulValue: true)
            : sanitizedItem;
        _commitProducts(priced);
      }
      return (null, actions);
    }
  }

  (String? errorMessage, List<BSFSaleRequestSanitizationAction> actions)
  updateItem(
    BSFProductItemEntity oldItem,
    BSFProductItemEntity newItem, {
    bool onlyValidating = false,
  }) {
    if (state is! AsyncData<BSFSaleRequestEntity>) {
      return (null, const []);
    }

    final hasAutomaticDiscount =
        newItem.discounts?.any(
          (e) => e.discountOrigin != DiscountOrigin.manual,
        ) ??
        false;
    final manualDiscounts =
        newItem.discounts
            ?.where((e) => e.discountOrigin == DiscountOrigin.manual)
            .toList() ??
        [];

    final actions = <BSFSaleRequestSanitizationAction>[];
    var sanitizedItem = newItem;

    final isQuantityChanged = oldItem.quantity != newItem.quantity;
    final isValueChanged = oldItem.value != newItem.value;
    if (hasAutomaticDiscount &&
        ((isQuantityChanged || isValueChanged) || manualDiscounts.isNotEmpty)) {
      actions.add(
        BSFSaleRequestSanitizationAction.productAutomaticDiscountsRemoved,
      );
      sanitizedItem = newItem.copyWith(discounts: manualDiscounts);
    }

    final template = state.value!.requestType;
    final (items, index) = _getItemsAndIndex(oldItem);
    final targetIndex = index == -1 ? items.length : index;
    if (index == -1) {
      items.add(sanitizedItem);
    } else {
      items[index] = sanitizedItem;
    }
    final priced = index == -1 || isQuantityChanged
        ? _recalculateCartItemPricesLocally(items, template)
        : items;
    final effective = priced[targetIndex];
    if (effective.quantity == null ||
        effective.quantity! <= 0 ||
        (effective.value != null && effective.totalLiquid <= 0)) {
      return (_l10n.theProductSNetAmountMustBeGreaterThanZero, const []);
    }

    if (!onlyValidating) {
      _commitProducts(priced);
    }

    return (null, actions);
  }

  List<BSFSaleRequestSanitizationAction> updateCustomerOrCovenant(
    BSFCustomerEntity customer, {
    BsfCovenantEntity? covenant,
    bool isChangingCovenant = false,
    bool onlyValidating = false,
  }) {
    if (state is! AsyncData<BSFSaleRequestEntity>) return const [];
    ref.read(selectedPaymentTypeStateControllerProvider.notifier).select(null);
    ref
        .read(selectedPaymentConditionStateControllerProvider.notifier)
        .select(null);

    final currentCustomer = state.value?.customer;
    BSFCustomerEntity? targetCustomer;
    BsfCovenantEntity? targetCovenant;

    if (isChangingCovenant) {
      if (customer.code != currentCustomer?.code) {
        targetCovenant = covenant;
      } else if (currentCustomer?.selectedCovenant?.code == covenant?.code) {
        targetCovenant = null;
      } else {
        targetCovenant = covenant;
      }
    }

    if (customer.code == currentCustomer?.code && !isChangingCovenant) {
      // Same customer re-clicked during validation: nothing to warn about.
      // Toggle: deselect the customer.
      targetCustomer = null;
    } else {
      targetCustomer = customer.copyWith(
        selectedCovenant: targetCovenant,
        annulSelectedCovenant: targetCovenant == null,
      );
    }

    final (
      sanitizedState,
      actions,
    ) = BSFSaleRequestSanitizer.sanitizeCustomerChange(
      state.value!,
      targetCustomer,
    );

    final isBlocked = actions.any(
      (a) => a.type == BSFSaleRequestSanitizationType.customerBlocked,
    );

    if (onlyValidating || isBlocked) {
      return actions;
    }

    final products = sanitizedState.products;
    state = AsyncData(
      products == null
          ? sanitizedState
          : sanitizedState.copyWith(
              products: _recalculateCartItemPricesLocally(
                products,
                sanitizedState.requestType,
              ),
            ),
    );
    return const [];
  }

  void changeSeller(EcSellerEntity seller) {
    if (state is! AsyncData<BSFSaleRequestEntity>) return;

    final current = state.value!;

    state = AsyncData(current.copyWith(seller: seller.toBsfEmployee()));
  }

  void removeSeller() {
    if (state is! AsyncData<BSFSaleRequestEntity>) return;

    final current = state.value!;

    state = AsyncData(current.copyWith(annulSeller: true));
  }

  void updateCustomerData(BSFCustomerEntity customer) {
    if (state is! AsyncData<BSFSaleRequestEntity>) return;
    final current = state.value!;
    if (current.customer?.code != customer.code) return;

    final currentCovenantCode = current.customer?.selectedCovenant?.code;
    final updatedCovenant = customer.covenants?.firstWhereOrNull(
      (e) => e.code == currentCovenantCode,
    );

    final updatedCustomer = customer.copyWith(
      covenantCode: updatedCovenant?.code,
      selectedCovenant: updatedCovenant,
      annulCovenantCode: updatedCovenant == null,
      annulSelectedCovenant: updatedCovenant == null,
    );

    state = AsyncData(current.copyWith(customer: updatedCustomer));
  }

  (bool, String?) addPayment({
    required BSFPaymentFinalizationEntity payment,
    required double value,
    CreditCardPropertiesEntity? creditCardProperties,
  }) {
    if (state is! AsyncData<BSFSaleRequestEntity>) {
      return (false, _l10n.unexpectedError);
    }

    // Convert to cents (integers) to prevent double-precision floating-point inaccuracies in money comparison
    final newPaymentCents = (value * 100).round();
    final missingPaymentCents =
        ((state.value?.totalLiquidAndPaidDifference ?? 0) * 100).round();

    if (newPaymentCents > missingPaymentCents) {
      return (false, _l10n.amountExceedsTheAvailableBalance);
    }

    final current = state.value!;
    final isCovenant =
        payment.action?.type == PaymentFinalizationActionType.covenant;
    final selectedCovenant = state.value?.customer?.covenants?.firstWhereOrNull(
      (e) => e.code == state.value?.customer?.selectedCovenant?.code,
    );

    if (isCovenant && selectedCovenant == null) {
      return (false, _l10n.selectAnAgreement);
    }

    final financials = List<BSFFinancialEntity>.from(current.financials ?? []);

    if (financials.isEmpty) {
      financials.add(
        const BSFFinancialEntity(paymentFinalizations: [], paybackValue: 0),
      );
    }

    final lastFinancial = financials.last;
    final paymentFinalizations = List<BSFPaymentFinalizationWrapperEntity>.from(
      lastFinancial.paymentFinalizations ?? [],
    );

    paymentFinalizations.add(
      BSFPaymentFinalizationWrapperEntity(
        paymentFinalization: payment,
        value: value,
        quantityOfPortions: creditCardProperties?.quantityOfPortions,
        creditCardNumber: creditCardProperties?.creditCardNumber,
        creditCardValidate: creditCardProperties?.creditCardValidate,
        financialIncrement: 0,
        financialDiscount: 0,
        tefSequencialUniqueNumber: null,
        tefAutorizationCreditCode: null,
        devolutionCreditCode: null,
        identificationCode: isCovenant
            ? (selectedCovenant?.personalizedCode ??
                  selectedCovenant?.code?.toString())
            : null,
        paymentCondition: ref.read(
          selectedPaymentConditionStateControllerProvider,
        ),
        portions: null,
        userAuthorization: null,
      ),
    );

    financials[financials.length - 1] = lastFinancial.copyWith(
      paymentFinalizations: paymentFinalizations,
    );

    state = AsyncData(current.copyWith(financials: financials));

    ref.read(selectedPaymentTypeStateControllerProvider.notifier).select(null);
    ref
        .read(selectedPaymentConditionStateControllerProvider.notifier)
        .select(null);

    return (true, null);
  }

  void removePayment(int financialIndex, int paymentFinalizationIndex) {
    if (state is! AsyncData<BSFSaleRequestEntity>) return;
    final current = state.value!;
    final financials = List<BSFFinancialEntity>.from(current.financials ?? []);

    if (financials.isEmpty) return;

    if (financialIndex < 0 || financialIndex >= financials.length) return;
    final financial = financials[financialIndex];

    final paymentFinalizations = List<BSFPaymentFinalizationWrapperEntity>.from(
      financial.paymentFinalizations ?? [],
    );

    if (paymentFinalizations.length == 1) {
      financials.removeAt(financialIndex);
    } else {
      if (paymentFinalizationIndex < 0 ||
          paymentFinalizationIndex >= paymentFinalizations.length) {
        return;
      }
      paymentFinalizations.removeAt(paymentFinalizationIndex);
      financials[financialIndex] = financial.copyWith(
        paymentFinalizations: paymentFinalizations,
      );
    }

    state = AsyncData(current.copyWith(financials: financials));
  }

  String? updateFinancialIncrement(BSFValueTypeEntity value) {
    if (state.value?.requestType?.allowFinancialIncrement != true) {
      return _l10n.theOrderTemplateDoesNotAllowPaymentSurcharges;
    } else if ((value.value ?? 0) <= 0) {
      return _l10n.theAmountMustBeGreaterThanZero;
    } else if (value.type == null) {
      return _l10n.selectTheSurchargeType;
    }

    state = AsyncData(state.value!.copyWith(financialIncrement: value));
    return null;
  }

  String? updateFinancialDiscount(BSFValueTypeEntity value) {
    if (state.value?.requestType?.allowFinancialDiscount != true) {
      return _l10n.theOrderTemplateDoesNotAllowPaymentDiscounts;
    } else if ((value.value ?? 0) <= 0) {
      return _l10n.theAmountMustBeGreaterThanZero;
    } else if (value.type == null) {
      return _l10n.selectTheDiscountType;
    }

    state = AsyncData(state.value!.copyWith(financialDiscount: value));
    return null;
  }

  void removeFinancialIncrement() {
    if (state is! AsyncData<BSFSaleRequestEntity>) return;
    state = AsyncData(state.value!.copyWith(annulFinancialIncrement: true));
  }

  void removeFinancialDiscount() {
    if (state is! AsyncData<BSFSaleRequestEntity>) return;
    state = AsyncData(state.value!.copyWith(annulFinancialDiscount: true));
  }

  void disposeFlow() {
    ref.invalidate(selectedPaymentConditionStateControllerProvider);
    ref.invalidate(selectedPaymentTypeStateControllerProvider);

    ref.invalidateSelf();
  }

  void updateProcessedCart(BSFSaleRequestEntity processedValue) {
    final customer = state.value?.customer;
    _lastProcessedSaleRequest = processedValue.copyWith(
      customer: customer?.copyWith(selectedCovenant: customer.selectedCovenant),
    );
    state = AsyncData(_lastProcessedSaleRequest!);
  }

  void applySavedRequest(
    BSFSaleRequestEntity submittedValue,
    BSFSaleRequestEntity savedValue,
  ) {
    if (state is! AsyncData<BSFSaleRequestEntity> ||
        state.value != submittedValue) {
      return;
    }
    _lastProcessedSaleRequest = savedValue;
    state = AsyncData(savedValue);
  }

  void updateInstructions(String? value) {
    if (state is! AsyncData<BSFSaleRequestEntity>) return;

    state = AsyncData(state.value!.copyWith(instructions: value));
  }

  void updateObservations(String? value) {
    if (state is! AsyncData<BSFSaleRequestEntity>) return;

    state = AsyncData(state.value!.copyWith(observations: value));
  }

  void updateIncrement(BSFValueTypeEntity value) {
    if (state is! AsyncData<BSFSaleRequestEntity>) return;

    state = AsyncData(state.value!.copyWith(increment: value));
  }

  void removeIncrement() {
    if (state is! AsyncData<BSFSaleRequestEntity>) return;
    state = AsyncData(state.value!.copyWith(annulIncrement: true));
  }

  void updateDeliveryTax(BSFValueTypeEntity value) {
    if (state is! AsyncData<BSFSaleRequestEntity>) return;

    state = AsyncData(
      state.value!.copyWith(
        deliveryTax: BSFDeliveryTaxWrapperEntity(
          deliveryTax: value,
          mailFreightType: state.value?.deliveryTax?.mailFreightType,
          isFob: state.value?.deliveryTax?.isFob,
          isDiscounted: state.value?.deliveryTax?.isDiscounted,
        ),
      ),
    );
  }

  void removeDeliveryTax() {
    if (state is! AsyncData<BSFSaleRequestEntity>) return;
    state = AsyncData(state.value!.copyWith(annulDeliveryTax: true));
  }

  void updateDiscount(BSFValueTypeEntity value) {
    if (state is! AsyncData<BSFSaleRequestEntity>) return;
    state = AsyncData(
      state.value!.copyWith(
        discounts: [
          BSFDiscountEntity(
            order: 0,
            discountOrigin: DiscountOrigin.manual,
            user: null,
            justification: 'Desconto manual',
            discount: value,
          ),
        ],
      ),
    );
  }

  void removeDiscount() {
    if (state is! AsyncData<BSFSaleRequestEntity>) return;
    state = AsyncData(state.value!.copyWith(annulDiscounts: true));
  }
}

@Riverpod(
  dependencies: [
    saleRequestArgs,
    SaleRequestDetailsStateController,
    InsertUpdateStateController,
  ],
)
bool saleRequestHasChanges(Ref ref) {
  final args = ref.watch(saleRequestArgsProvider);
  final current = ref.watch(insertUpdateStateControllerProvider).value;

  if (current == null) return false;

  if (args.saleRequestId == 0) {
    // For new requests: disable when there's no meaningful data yet
    final hasCustomer = current.customer?.code != null;
    final hasProducts = current.products?.isNotEmpty == true;
    return hasCustomer || hasProducts;
  }

  // For existing requests: compare with the original
  final original = ref
      .watch(saleRequestDetailsStateControllerProvider(args))
      .value;

  if (original == null) return false;

  return current != original;
}

@Riverpod(dependencies: [InsertUpdateStateController])
bool saleRequestNeedsProcessing(Ref ref) {
  ref.watch(insertUpdateStateControllerProvider);
  return ref
      .watch(insertUpdateStateControllerProvider.notifier)
      .needsProcessing;
}
