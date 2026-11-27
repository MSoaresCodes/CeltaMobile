import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'selected_seller_today_filter_controller.g.dart';

@Riverpod(keepAlive: true)
class SelectedSellerTodayFilterController
    extends _$SelectedSellerTodayFilterController {
  @override
  int? build() {
    return null;
  }

  void updateSelectedValue(int? value) {
    state = value;
  }
}
