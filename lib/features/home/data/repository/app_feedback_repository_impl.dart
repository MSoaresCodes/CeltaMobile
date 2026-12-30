import 'package:celta_inventario/features/home/data/datasource/datasource.dart';
import 'package:celta_inventario/features/home/domain/repository/repository.dart';

class AppFeedbackRepositoryImpl implements IAppFeedbackRepository {
  AppFeedbackRepositoryImpl(this.source);
  final IAppFeedbackDatasource source;

  @override
  Future<bool> shouldAsk() async {
    final pause = source.readPause();
    if (pause.count >= 5 || (pause.until?.isAfter(DateTime.now()) ?? false)) {
      return false;
    }
    final installed = await source.installedAt();
    if (DateTime.now().difference(installed).inDays < 30) return false;
    return !await source.hasFeedback();
  }

  @override
  Future<void> postpone({required bool dismiss}) => source.savePause(
    source.readPause().count + (dismiss ? 1 : 0),
    DateTime.now().add(Duration(days: dismiss ? 1 : 7)),
  );

  @override
  Future<void> submit(int score, String comment) =>
      source.submit(score, comment);
}
