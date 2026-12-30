import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/home/presentation/controllers/controllers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class AppFeedbackCard extends HookConsumerWidget {
  const AppFeedbackCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useAutomaticKeepAlive();
    final comment = useTextEditingController();
    final feedback = ref.watch(appFeedbackControllerProvider).value;
    ref.listen(
      appFeedbackControllerProvider.select((value) => value.value?.action),
      (_, action) => action?.showAlertDialogOnError(context),
    );
    if (feedback == null) return const SizedBox.shrink();

    final controller = ref.read(appFeedbackControllerProvider.notifier);
    final busy = feedback.action.isLoading;
    final labels = context.l10n;
    const faces = ['😞', '🙁', '😐', '🙂', '😍'];
    return ResponsiveCenter(
      maxContentWidth: Breakpoint.tablet,
      child: Card(
        margin: const EdgeInsets.all(Sizes.p12),
        child: Padding(
          padding: const EdgeInsets.all(Sizes.p12),
          child: Column(
            children: [
              BaseText.titleMedium(
                labels.appFeedbackQuestion,
                textAlign: TextAlign.center,
              ),
              gapH8,
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  for (var i = 0; i < faces.length; i++)
                    PrimaryIconButton(
                      tooltip: '${i + 1}/5',
                      onPressed: busy
                          ? null
                          : () => controller.selectScore(i + 1),
                      icon: CircleAvatar(
                        backgroundColor: feedback.score == i + 1
                            ? context.theme.colorScheme.primaryContainer
                            : context.theme.colorScheme.surface,
                        child: BaseText.headline(faces[i]),
                      ),
                    ),
                ],
              ),
              if (feedback.score != null) ...[
                gapH8,
                BaseTextFormField(
                  controller: comment,
                  enabled: !busy,
                  maxLength: 1000,
                  maxLines: 3,
                  keyboardType: TextInputType.multiline,
                  labelText: labels.appFeedbackComment,
                ),
                gapH8,
                PrimaryButton(
                  text: labels.appFeedbackSubmit,
                  onPressed: busy
                      ? null
                      : () async {
                          final submitted = await controller.submit(
                            comment.text,
                          );
                          if (context.mounted && submitted) {
                            await showAlertDialog(
                              context: context,
                              title: labels.appFeedbackThanks,
                            );
                          }
                        },
                ),
              ],
              if (busy) const LinearProgressIndicator(),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  PrimaryTextButton(
                    text: labels.appFeedbackDismiss,
                    onPressed: busy
                        ? null
                        : () => controller.postpone(dismiss: true),
                  ),
                  PrimaryTextButton(
                    text: labels.appFeedbackLater,
                    onPressed: busy
                        ? null
                        : () => controller.postpone(dismiss: false),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
