import 'dart:async';

import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/details/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ReceiptCapture extends HookConsumerWidget {
  const ReceiptCapture(this.query, {super.key});
  final SaleMovementQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final operation = ref.watch(receiptCaptureControllerProvider);
    final captureController = ref.watch(
      receiptCaptureControllerProvider.notifier,
    );
    final releaseImage = captureController.releaseImage;
    final l = context.l10n;
    final path = useState<String?>(null);
    final fromCamera = useState(false);
    final busy = operation != ReceiptCaptureOperation.idle;
    final error = useState<String?>(null);
    final transferred = useRef(false);
    final selected = path.value;

    useEffect(() {
      return () {
        if (selected != null && !transferred.value) {
          unawaited(releaseImage(selected));
        }
      };
    }, [selected]);

    Future<void> run(Future<void> Function() action) async {
      if (busy) return;
      error.value = null;
      try {
        await action();
      } catch (e) {
        if (context.mounted) {
          error.value = e is FormatException
              ? l.receiptInvalidImage
              : l.receiptFailed;
        }
      }
    }

    Future<void> read(String imagePath) async {
      final captured = await captureController.read(query, imagePath);
      if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (captured == null) return;
      var input = captured;
      final invalidDate = captured.reading.invalidPaymentDate;
      if (invalidDate != null) {
        final edit = await showAlertDialog(
          context: context,
          title: l.invalidDate,
          contentWidget: BaseText(invalidDate),
          cancelActionText: l.cancel,
          defaultActionText: l.edit,
        );
        if (edit != true || !context.mounted) return;
        final today = DateTime.now();
        final date = await GetNewDate.get(
          context: context,
          insertHoursAndMinutes: false,
          currentSelectedDate: today,
          minimumDate: DateTime(1900),
          maximumDate: today,
        );
        if (date == null ||
            !context.mounted ||
            ModalRoute.of(context)?.isCurrent != true) {
          return;
        }
        input = PaymentReceiptInput(
          query,
          imagePath,
          captured.reading.withPaymentDate(date),
        );
      }
      final issues = captureController.check(input);
      if (issues.isNotEmpty) {
        final blocked = issues.any((issue) => issue.rejection != null);
        final proceed = await showAlertDialog(
          context: context,
          title: l.receiptScan,
          contentWidget: SingleChildScrollView(
            child: BaseText(issues.map(l.receiptFeedback).join('\n\n')),
          ),
          cancelActionText: blocked ? null : l.cancel,
          defaultActionText: blocked ? l.ok : l.continueAction,
        );
        if (blocked ||
            proceed != true ||
            !context.mounted ||
            ModalRoute.of(context)?.isCurrent != true) {
          return;
        }
      }
      transferred.value = true;
      context.pop(input);
    }

    Future<void> pick(bool camera) => run(() async {
      final next = await captureController.pick(
        camera: camera
            ? () => showModalPage<String>(const ReceiptCamera(), context)
            : null,
      );
      if (next == null) return;
      if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) {
        await releaseImage(next);
        return;
      }
      fromCamera.value = camera;
      path.value = next;
      if (camera) await read(next);
    });

    return Padding(
      padding: const EdgeInsets.all(Sizes.p16),
      child: Column(
        children: [
          BaseText.titleMedium(l.receiptScan),
          gapH12,
          Expanded(
            child: selected == null
                ? Center(
                    child: BaseText(
                      l.receiptPrivacy,
                      textAlign: TextAlign.center,
                    ),
                  )
                : ReceiptImagePreview(selected),
          ),
          gapH8,
          if (error.value != null) BaseText.error(error.value!),
          if (busy) ...[
            if (operation == ReceiptCaptureOperation.reading)
              BaseText(l.receiptReading),
            const LoadingWidget(),
          ] else ...[
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                PrimaryTextButton(
                  text: l.takePhoto,
                  onPressed: () => pick(true),
                ),
                PrimaryTextButton(
                  text: error.value != null ? l.receiptRetry : l.receiptChoose,
                  onPressed: () => pick(false),
                ),
                if (selected != null)
                  PrimaryTextButton(
                    text: l.receiptRemove,
                    color: Colors.red,
                    onPressed: () {
                      path.value = null;
                      error.value = null;
                    },
                  ),
              ],
            ),
            if (selected != null && !fromCamera.value)
              PrimaryButton(
                text: l.receiptRead,
                onPressed: () => run(() => read(selected)),
              ),
          ],
          PrimaryTextButton(
            text: l.cancel,
            onPressed: context.pop,
            color: Colors.red,
          ),
        ],
      ),
    );
  }
}
