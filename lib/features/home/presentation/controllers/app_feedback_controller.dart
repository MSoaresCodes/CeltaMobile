import 'package:celta_inventario/features/home/domain/repository/repository.dart';
import 'package:celta_inventario/features/home/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_feedback_controller.g.dart';

typedef AppFeedbackState = ({int? score, AsyncValue<void> action});

@riverpod
class AppFeedbackController extends _$AppFeedbackController {
  @override
  Future<AppFeedbackState?> build() async {
    final eligible = await ref.watch(appFeedbackRepositoryProvider).shouldAsk();
    if (!eligible) return null;
    return (score: null, action: const AsyncData<void>(null));
  }

  void selectScore(int score) {
    final current = state.value;
    if (current == null || current.action.isLoading || score < 1 || score > 5) {
      return;
    }
    state = AsyncData((score: score, action: const AsyncData<void>(null)));
  }

  Future<bool> submit(String comment) async {
    final score = state.value?.score;
    if (score == null) return false;
    return _save((repository) => repository.submit(score, comment));
  }

  Future<void> postpone({required bool dismiss}) async {
    await _save((repository) => repository.postpone(dismiss: dismiss));
  }

  Future<bool> _save(Future<void> Function(IAppFeedbackRepository) save) async {
    final current = state.value;
    if (current == null || current.action.isLoading) return false;
    state = AsyncData((
      score: current.score,
      action: const AsyncLoading<void>(),
    ));
    final result = await AsyncValue.guard(
      () => save(ref.read(appFeedbackRepositoryProvider)),
    );
    if (!ref.mounted) return false;
    if (result.hasError) {
      state = AsyncData((score: current.score, action: result));
      return false;
    }
    state = const AsyncData(null);
    return true;
  }
}
