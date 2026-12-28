import 'dart:async';

import 'package:camera/camera.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'receipt_camera_controller.g.dart';

// The permission prompt can temporarily put the app in the inactive state.
@riverpod
Future<bool> receiptCameraAccess(Ref ref) =>
    ref.watch(receiptCameraServiceProvider).requestAccess();

@riverpod
class ReceiptCameraController extends _$ReceiptCameraController {
  @override
  Future<CameraController> build() async {
    final lifecycle = ref;
    final service = ref.watch(receiptCameraServiceProvider);
    final camera = await service.createCamera();
    if (!lifecycle.mounted) {
      await camera.dispose();
      throw StateError('Camera preview closed');
    }
    lifecycle.onDispose(() => unawaited(camera.dispose()));
    await camera.initialize();
    return camera;
  }

  Future<String?> capture() async {
    final camera = state.asData?.value;
    if (camera == null || !camera.value.isInitialized) return null;
    final lifecycle = ref;
    final releaseImage = ref
        .read(receiptCaptureControllerProvider.notifier)
        .releaseImage;
    state = const AsyncLoading();
    try {
      final image = await camera.takePicture();
      if (!lifecycle.mounted) {
        await releaseImage(image.path);
        return null;
      }
      state = AsyncData(camera);
      return image.path;
    } catch (error, stackTrace) {
      if (lifecycle.mounted) state = AsyncError(error, stackTrace);
      return null;
    }
  }
}
