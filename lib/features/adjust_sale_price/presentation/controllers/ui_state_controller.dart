import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/models/models.dart';
import 'package:celta_inventario/features/adjust_sale_price/providers.dart';
import 'package:celta_inventario/features/enterprises/presentation/controllers/controllers.dart';
import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ui_state_controller.g.dart';

@riverpod
class UIStateController extends _$UIStateController {
  @override
  FutureOr<AdjustPriceUIModel> build(int enterpriseCode, String plu) async {
    // Retain the selection when the packing or catalog reloads.
    final previous = state.value;
    final selectedEnterprise = ref.watch(
      selectedEnterpriseStateControllerProvider,
    );
    final catalogFuture = ref.watch(
      adjustSalePriceCatalogProvider(enterpriseCode).future,
    );
    final productFuture = ref.watch(
      selectedProductStateControllerProvider(enterpriseCode, plu).future,
    );
    final product = await productFuture;
    final tables = await catalogFuture;
    final editableTables = List<BSFPriceTableEntity>.unmodifiable(
      tables.where((table) => table.userCanChange),
    );
    final previousTable = editableTables.firstWhereOrNull(
      (e) => e.code == previous?.selectedTable?.code,
    );
    final selectedTable =
        previousTable ??
        editableTables.firstWhereOrNull(
          (e) => e.code == SaleType.retail.code,
        ) ??
        editableTables.firstOrNull;
    final selectedMode = previousTable?.allowsOffer == true
        ? previous?.selectedPriceType ?? PriceType.sale
        : PriceType.sale;

    final availableReplications = <ReplicationTypes>{
      ReplicationTypes.packings,
      if (product?.IsFatherOfGrate == true || product?.IsChildOfGrate == true)
        ReplicationTypes.grid,
      if (product?.InClass == true) ReplicationTypes.classess,
      if (selectedEnterprise?.Code == enterpriseCode &&
          selectedEnterprise?.EnterpriseParticipateEnterpriseGroup == true)
        ReplicationTypes.operationalGrouping,
    }.toList();

    final selectedReplications = <ReplicationTypes>{
      if (product?.AlterationPriceForAllPackings == true)
        ReplicationTypes.packings,
      if (product?.MarkUpdateClassInAdjustSalePriceIndividual == true)
        ReplicationTypes.classess,
      if (availableReplications.contains(ReplicationTypes.operationalGrouping))
        ReplicationTypes.operationalGrouping,
    };

    return AdjustPriceUIModel(
      selectedTable: selectedTable,
      editableTables: editableTables,
      selectedPriceType: selectedMode,
      availableReplications: availableReplications,
      selectedReplications: selectedReplications,
    );
  }

  Future<void> updateValues({
    int? selectedTableCode,
    PriceType? selectedPriceType,
    bool? isSelectedClass,
    bool? isSelectedGrid,
    bool? isSelectedOperationalGrouping,
    bool? isSelectedPackings,
    DateTime? selectedStartDate,
    DateTime? selectedEndDate,
    ReplicationTypes? selectedReplication,
    bool? isChangingEndDate,
  }) async {
    if (state.isLoading || state.hasError) return;
    final current = state.requireValue;
    final table = selectedTableCode == null
        ? current.selectedTable
        : current.editableTables.firstWhereOrNull(
            (e) => e.code == selectedTableCode,
          );
    if (selectedTableCode != null && table == null) return;

    final mode = table?.allowsOffer == true
        ? selectedPriceType ?? current.selectedPriceType ?? PriceType.sale
        : PriceType.sale;
    final newSelectedReplications = {...current.selectedReplications};
    if (selectedReplication != null) {
      newSelectedReplications.contains(selectedReplication)
          ? newSelectedReplications.remove(selectedReplication)
          : newSelectedReplications.add(selectedReplication);
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return current
          .annulValues(
            annulEndDate:
                isChangingEndDate == true ||
                (current.selectedPriceType == PriceType.offer &&
                    mode == PriceType.sale),
          )
          .copyWith(
            selectedTable: table,
            selectedPriceType: mode,
            isSelectedClass: isSelectedClass,
            isSelectedGrid: isSelectedGrid,
            isSelectedOperationalGrouping: isSelectedOperationalGrouping,
            isSelectedPackings: isSelectedPackings,
            selectedStartDate: selectedStartDate,
            selectedEndDate: selectedEndDate,
            selectedReplications: newSelectedReplications,
          );
    });
  }
}
