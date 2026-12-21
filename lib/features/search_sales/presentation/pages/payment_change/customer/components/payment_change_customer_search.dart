part of '../payment_change_customer_page.dart';

class _PaymentChangeCustomerSearch extends HookConsumerWidget {
  final int enterpriseId;
  final void Function(int customerId, int? covenantId) onSelected;

  const _PaymentChangeCustomerSearch({
    required this.enterpriseId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final field = useTextEditingController();
    final searchByPersonalizedCode = useState(false);
    final submitted = useState(false);
    final provider = paymentChangeCustomersControllerProvider;
    final result = ref.watch(provider);
    final l10n = context.l10n;
    final internal = useFuture(
      useMemoized(
        () => ref.read(provider.notifier).findInternalCustomer(enterpriseId),
        [enterpriseId],
      ),
    );
    final internalCustomer = internal.data;
    final customers = (result.asData?.value ?? const <BSFCustomerEntity>[])
        .where((customer) => customer.code != internalCustomer?.code)
        .toList();

    Future<void> search() async {
      final text = field.text.trim();
      if (result.isLoading || text.isEmpty) return;
      FocusScope.of(context).unfocus();
      final completed = await ref
          .read(provider.notifier)
          .loadCustomers(
            searchValue: text,
            searchByPersonalizedCode: searchByPersonalizedCode.value,
          );
      if (context.mounted && completed) submitted.value = true;
    }

    return Padding(
      padding: const .all(Sizes.p8),
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverList.list(
            children: [
              BaseTextFormField(
                controller: field,
                labelText: l10n.customer,
                hintText: searchByPersonalizedCode.value
                    ? l10n.personalizedCode
                    : l10n.customerSearchHint,
                enabled: !result.isLoading,
                textInputAction: TextInputAction.search,
                onFieldSubmitted: (_) => search(),
              ),
              gapH8,
              BaseSwitch(
                title: l10n.personalizedCode,
                value: searchByPersonalizedCode.value,
                onChanged: result.isLoading
                    ? null
                    : (value) => searchByPersonalizedCode.value = value,
              ),
              gapH8,
              PrimaryButton(
                text: l10n.search,
                onPressed: result.isLoading ? null : () => search(),
              ),
              gapH8,
              PrimaryTextButton(
                text: l10n.cancel,
                onPressed: Navigator.of(context).pop,
                color: Colors.red,
              ),
              gapH8,
            ],
          ),
          if (internalCustomer != null)
            SliverToBoxAdapter(
              //TODO use AsyncValueWidget instead
              child: _PaymentChangeInternalCustomer(
                customer: internalCustomer,
                onSelected: onSelected,
              ),
            )
          else if (internal.connectionState == ConnectionState.waiting)
            const SliverToBoxAdapter(child: Center(child: LoadingWidget())),
          SliverToBoxAdapter(
            child: Column(
              children: [
                if (result.isLoading)
                  const Center(child: LoadingWidget())
                else if (submitted.value && result.hasError)
                  PaymentErrorText(l10n.paymentCustomerSearchFailed)
                else if (submitted.value && customers.isEmpty)
                  BaseText(l10n.noCustomersFound),
              ],
            ),
          ),
          if (submitted.value && !result.isLoading)
            SliverList.builder(
              itemCount: customers.length,
              itemBuilder: (context, index) {
                return _PaymentChangeInternalCustomer(
                  key: ValueKey(customers[index].code),
                  customer: customers[index],
                  onSelected: onSelected,
                );
              },
            ),
        ],
      ),
    );
  }
}
