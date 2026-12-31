import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class PaginatedProductList extends HookConsumerWidget {
  final SearchProductKey searchKey;
  final Widget Function(BuildContext, ProductSummaryEntity) itemBuilder;

  const PaginatedProductList({
    super.key,
    required this.searchKey,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paginatedSearchProvider = paginatedProductSearchControllerProvider(
      searchKey,
    );
    final paginatedState = ref.watch(paginatedSearchProvider);
    final controller = ref.read(paginatedSearchProvider.notifier);
    final scrollController = useScrollController(
      keepScrollOffset: false,
      keys: [searchKey, paginatedState.criteria],
    );

    void checkPosition() {
      if (!context.mounted || !scrollController.hasClients) return;
      final position = scrollController.position;
      if (position.hasContentDimensions && position.extentAfter <= 300) {
        controller.nextPage();
      }
    }

    useEffect(() {
      var lastOffset = scrollController.initialScrollOffset;
      void onScroll() {
        final offset = scrollController.offset;
        if ((offset - lastOffset).abs() < 50) return;
        lastOffset = offset;
        checkPosition();
      }

      scrollController.addListener(onScroll);
      return () => scrollController.removeListener(onScroll);
    }, [scrollController]);

    // A short page or a fast fling can end without another scroll event.
    useEffect(
      () {
        if (!paginatedState.hasMore ||
            paginatedState.isLoading ||
            paginatedState.error != null) {
          return null;
        }
        var active = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (active) checkPosition();
        });
        return () => active = false;
      },
      [
        scrollController,
        paginatedState.lastPage,
        paginatedState.hasMore,
        paginatedState.isLoading,
        paginatedState.error,
      ],
    );

    if (paginatedState.criteria == null) return const SizedBox.shrink();
    final error = paginatedState.error;
    if (paginatedState.page == null && error == null) {
      return const Center(child: LoadingWidget());
    }
    final failure = error == null
        ? null
        : AsyncValueWidget<void>(
            value: AsyncError(error, StackTrace.empty),
            tryAgain: controller.retry,
            data: (_) => const SizedBox.shrink(),
          );
    if (paginatedState.page == null) return Center(child: failure);

    final products = paginatedState.products;
    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: CustomScrollView(
        key: ValueKey(paginatedState.criteria),
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (paginatedState.failedPage == 1 && failure != null)
            SliverToBoxAdapter(child: failure),
          if (products.isEmpty && !paginatedState.hasMore)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: BaseText(context.l10n.noProductsFound)),
            )
          else
            ResponsiveListFlow(
              isSliver: true,
              padding: EdgeInsets.zero,
              itemCount: products.length,
              itemBuilder: (context, index) =>
                  itemBuilder(context, products[index]),
            ),
          if (paginatedState.isLoading && !paginatedState.isRefreshing)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(Sizes.p16),
                child: Center(child: LoadingWidget()),
              ),
            ),
          if (paginatedState.failedPage != 1 && failure != null)
            SliverToBoxAdapter(child: failure),
          gapSliverH16,
        ],
      ),
    );
  }
}
