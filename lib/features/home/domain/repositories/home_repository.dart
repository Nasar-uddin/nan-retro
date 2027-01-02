import 'package:nan_retro/features/home/domain/entities/home_layout.dart';

/// Contract for persisting and reading the Home screen layout.
abstract interface class HomeRepository {
  HomeLayout getLayout();
  Future<void> saveFavorites(List<String> appKeys);
  Future<void> saveDockApps(List<String> appKeys);
  Future<void> saveFavoritesColumns(int columns);
  Future<void> saveFavoritesRows(int rows);
  Future<void> saveDockSlots(int slots);
}
