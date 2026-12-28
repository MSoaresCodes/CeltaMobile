import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/presentation/controllers/bs_version/bs_version.dart';
import 'package:celta_inventario/features/sale_request/domain/entities/entities.dart';
import 'package:celta_inventario/features/sale_request/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/sale_request/presentation/pages/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PrintAndGeneratePdfActions extends ConsumerWidget {
  final int enterpriseCode;
  final bool isInserting;
  const PrintAndGeneratePdfActions({
    super.key,
    required this.enterpriseCode,
    required this.isInserting,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isInserting) return const SizedBox.shrink();

    final now = DateTime.now();
    Future<void> searchTodaySaleRequests() async {
      final sellerCode = ref.read(selectedSellerTodayFilterControllerProvider);

      ref
          .read(saleRequestsStateControllerProvider(enterpriseCode).notifier)
          .load(
            startDateHourOfCreation: DateTime(now.year, now.month, now.day),
            sellerCode: sellerCode,
          );
    }

    void onTap() {
      showModalPage(
        _TodaySaleRequests(
          enterpriseCode: enterpriseCode,
          searchTodaySaleRequests: searchTodaySaleRequests,
        ),
        context,
      );
    }

    return Row(
      children: [
        PrimaryIconButton(
          onPressed: onTap,
          icon: const PlatformIcon(
            cupertinoIcon: CupertinoIcons.printer,
            materialIcon: Icons.print,
          ),
        ),
        PrimaryIconButton(
          onPressed: onTap,
          icon: const PlatformIcon(
            cupertinoIcon: Icons.picture_as_pdf_rounded,
            materialIcon: Icons.picture_as_pdf_rounded,
          ),
        ),
      ],
    );
  }
}

class _TodaySaleRequests extends ConsumerStatefulWidget {
  final int enterpriseCode;
  final VoidCallback searchTodaySaleRequests;
  const _TodaySaleRequests({
    required this.enterpriseCode,
    required this.searchTodaySaleRequests,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      __TodaySaleRequestsState();
}

class __TodaySaleRequestsState extends ConsumerState<_TodaySaleRequests> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        widget.searchTodaySaleRequests();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      isScrollable: false,
      body: Column(
        children: [
          Row(
            mainAxisAlignment: .center,
            children: [
              Flexible(
                child: BaseText.headline(
                  context.l10n.todaySOrders,
                  textAlign: TextAlign.center,
                ),
              ),
              gapW12,
              PrimaryIconButton(
                icon: const PlatformIcon(
                  cupertinoIcon: CupertinoIcons.refresh,
                  materialIcon: Icons.refresh,
                ),
                onPressed: widget.searchTodaySaleRequests,
              ),
            ],
          ),
          Consumer(
            builder: (_, ref, _) {
              final bsVersion = ref
                  .watch(bsVersionStateControllerProvider)
                  .value;
              if (bsVersion?.isAfter(DateTime(2026, 11, 27)) ?? false) {
                final provider = selectedSellerTodayFilterControllerProvider;
                final selectedSellerCode = ref.watch(provider);

                return SellerDropdown(
                  key: ValueKey(selectedSellerCode),
                  enterpriseCode: widget.enterpriseCode,
                  onChanged: (value) {
                    ref.read(provider.notifier).updateSelectedValue(value.Id);
                    widget.searchTodaySaleRequests();
                  },
                  onRemove: () =>
                      ref.read(provider.notifier).updateSelectedValue(null),
                  selectedSellerCode: selectedSellerCode,
                );
              }

              return const SizedBox.shrink();
            },
          ),
          Expanded(
            child: CustomScrollView(
              slivers: [
                gapSliverH8,
                Consumer(
                  builder: (context, ref, _) {
                    return AsyncValueWidget(
                      isSliver: true,
                      value: ref.watch(
                        saleRequestsStateControllerProvider(
                          widget.enterpriseCode,
                        ),
                      ),
                      tryAgain: null,
                      data: (saleRequests) {
                        final totalRecords = saleRequests?.totalRecords ?? 0;
                        if (totalRecords == 0) {
                          return SliverToBoxAdapter(
                            child: Column(
                              children: [
                                BaseText.error(context.l10n.noOrdersFound),
                                PrimaryButton(
                                  text: context.l10n.searchAgain,
                                  onPressed: widget.searchTodaySaleRequests,
                                ),
                              ],
                            ),
                          );
                        }

                        saleRequests!.collection.sort((a, b) {
                          if (b.DateHourOfCreation == null) return -1;
                          if (a.DateHourOfCreation == null) return 1;
                          return b.DateHourOfCreation!.compareTo(
                            a.DateHourOfCreation!,
                          );
                        });

                        return ResponsiveListFlow(
                          isSliver: true,
                          maxItemWidth: double.infinity,
                          itemCount: totalRecords,
                          itemBuilder: (context, index) {
                            final item = saleRequests.collection[index];
                            final args = SaleRequestArgs(
                              enterpriseCode: widget.enterpriseCode,
                              saleRequestId: item.Id!,
                            );
                            return RequestSummaryWidget(
                              args: args,
                              showPrintAndPdfButtons: true,
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
