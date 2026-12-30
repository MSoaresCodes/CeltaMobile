abstract interface class IAppFeedbackRepository {
  Future<bool> shouldAsk();
  Future<void> postpone({required bool dismiss});
  Future<void> submit(int score, String comment);
}
