import 'package:equatable/equatable.dart';

class SaleRequestPriceTable extends Equatable {
  final bool isActiveForStore;
  final bool isAllowedToUser;
  final int? fallbackCode;
  const SaleRequestPriceTable({
    required this.isActiveForStore,
    required this.isAllowedToUser,
    required this.fallbackCode,
  });
  @override
  List<Object?> get props => [isActiveForStore, isAllowedToUser, fallbackCode];
}
