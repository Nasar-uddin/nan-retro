/// Contract for persisting user-level per-app customizations offline.
abstract interface class AppPreferencesRepository {
  Set<String> getHiddenAppKeys();
  Future<void> saveHiddenAppKeys(Set<String> keys);

  Map<String, String> getRenamedApps();
  Future<void> saveRenamedApps(Map<String, String> renamed);
}
