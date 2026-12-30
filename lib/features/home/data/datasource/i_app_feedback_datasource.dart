abstract interface class IAppFeedbackDatasource {
  ({int count, DateTime? until}) readPause();
  Future<void> savePause(int count, DateTime until);
  Future<DateTime> installedAt();
  Future<bool> hasFeedback();
  Future<void> submit(int score, String comment);
}
