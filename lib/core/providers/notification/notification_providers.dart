import 'package:celta_inventario/core/data/datasource/notification/notification.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_providers.g.dart';

@riverpod
INotificationDatasource notificationDatasource(Ref ref) {
  return NotificationDatasource();
}
