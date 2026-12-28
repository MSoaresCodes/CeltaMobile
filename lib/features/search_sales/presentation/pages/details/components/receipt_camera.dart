import 'package:camera/camera.dart';
import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ReceiptCamera extends HookConsumerWidget {
  const ReceiptCamera({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final active = useAppLifecycleState() == AppLifecycleState.resumed;
    final access = ref.watch(receiptCameraAccessProvider);
    final camera = active && access.asData?.value == true
        ? ref.watch(receiptCameraControllerProvider)
        : null;
    final controller = camera?.asData?.value;

    Future<void> capture() async {
      final releaseImage = ref
          .read(receiptCaptureControllerProvider.notifier)
          .releaseImage;
      final path = await ref
          .read(receiptCameraControllerProvider.notifier)
          .capture();
      if (path == null) return;
      if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) {
        await releaseImage(path);
        return;
      }
      context.pop(path);
    }

    return Column(
      children: [
        Expanded(
          child: Center(
            child: access.asData?.value == false
                ? BaseText.titleMedium(l.allowCameraAccessInYourDeviceSettings)
                : access.hasError || camera?.hasError == true
                ? BaseText.titleMedium(l.receiptFailed)
                : controller == null
                ? const LoadingWidget()
                : CameraPreview(controller),
          ),
        ),
        gapH12,
        if (access.hasError ||
            access.asData?.value == false ||
            camera?.hasError == true)
          PrimaryTextButton(
            text: l.tryAgain,
            onPressed: () {
              if (access.asData?.value == true) {
                ref.invalidate(receiptCameraControllerProvider);
              } else {
                ref.invalidate(receiptCameraAccessProvider);
              }
            },
          ),
        if (controller != null)
          PrimaryButton(text: l.takePhoto, onPressed: capture),
        PrimaryTextButton(
          text: l.cancel,
          onPressed: context.pop,
          color: Colors.red,
        ),
      ],
    );
  }
}
