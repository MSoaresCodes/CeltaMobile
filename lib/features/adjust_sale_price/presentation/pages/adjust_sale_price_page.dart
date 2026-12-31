import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/pages/components/components.dart';
import 'package:celta_inventario/features/adjust_sale_price/providers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AdjustSalePricePage extends ConsumerStatefulWidget {
  final int? productPackingCode;
  final int enterpriseCode;
  final String plu;
  const AdjustSalePricePage({
    super.key,
    this.productPackingCode,
    required this.enterpriseCode,
    required this.plu,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _AdjustSalePricePageState();
}

class _AdjustSalePricePageState extends ConsumerState<AdjustSalePricePage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadProduct();
    });
  }

  void _loadProduct() {
    ref
        .read(
          selectedProductStateControllerProvider(
            widget.enterpriseCode,
            widget.plu,
          ).notifier,
        )
        .updateSelectedProduct(
          null,
          productPackingCode: widget.productPackingCode,
        );
  }

  @override
  Widget build(BuildContext context) {
    final provider = selectedProductStateControllerProvider(
      widget.enterpriseCode,
      widget.plu,
    );
    final selectedProduct = ref.watch(
      provider.select((s) {
        final product = s.asData?.value;
        return widget.productPackingCode == null ||
                product?.ProductPackingCode == widget.productPackingCode
            ? product
            : null;
      }),
    );

    ref.listen(confirmAdjustControllerProvider, (previous, next) {
      next.showAlertDialogOnError(context);
      next.doOnSuccess(previous, () {
        showToastMessage(context.l10n.priceChangedSuccessfully);
        context.pop();
      });
    });

    ref.observeLoading([confirmAdjustControllerProvider]);

    final catalogProvider = adjustSalePriceCatalogProvider(
      widget.enterpriseCode,
    );

    return BaseScaffold(
      isScrollable: false,
      resizeToAvoidBottomInset: true,
      appBar: BaseAppBar(
        selectedEnterpriseCode: widget.enterpriseCode,
        title: selectedProduct == null
            ? ""
            : "(${selectedProduct.PLU}) ${selectedProduct.Name}",
      ),
      body: AsyncValueWidget(
        value: ref.watch(catalogProvider),
        tryAgain: () => ref.invalidate(catalogProvider),
        data: (_) {
          return CustomScrollView(
            physics: const ClampingScrollPhysics(),
            slivers: [
              if (selectedProduct != null)
                PriceSchedules(
                  enterpriseCode: widget.enterpriseCode,
                  product: selectedProduct,
                ),
              OptimazedAsyncValueWidget(
                isSliver: true,
                provider: provider,
                tryAgain: _loadProduct,
                child: selectedProduct == null
                    ? const SliverToBoxAdapter(child: LoadingWidget())
                    : SliverToBoxAdapter(
                        child: ResponsiveScrollableWidget(
                          child: Column(
                            children: [
                              _DefaultDivider(),
                              PriceTableSelector(
                                enterpriseCode: widget.enterpriseCode,
                                plu: widget.plu,
                              ),
                              _DefaultDivider(),
                              PricesTypesWidget(
                                enterpriseCode: widget.enterpriseCode,
                                plu: widget.plu,
                              ),
                              _DefaultDivider(),
                              ReplicationTypesWidget(
                                enterpriseCode: widget.enterpriseCode,
                                plu: widget.plu,
                              ),
                              _DefaultDivider(),
                              StartAndEndDates(
                                enterpriseCode: widget.enterpriseCode,
                                plu: widget.plu,
                              ),
                              _DefaultDivider(),
                              RepaintBoundary(
                                child: InfoButton(
                                  ProductItemWidget(
                                    product: selectedProduct,
                                    routine: BsRoutine.adjustSalePrice,
                                  ),
                                ),
                              ),
                              PracticedSuggestionAndMinimumPrices(
                                enterpriseCode: widget.enterpriseCode,
                                product: selectedProduct,
                              ),
                              _DefaultDivider(),
                              PriceFieldAndConfirmButton(
                                enterpriseCode: widget.enterpriseCode,
                                plu: widget.plu,
                              ),
                              gapH48,
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DefaultDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Divider(height: Sizes.p8);
  }
}
