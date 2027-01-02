import 'package:nan_retro/features/app_drawer/domain/entities/drawer_view_mode.dart';

/// Contract for persisting App Drawer preferences.
abstract interface class AppDrawerRepository {
  DrawerViewMode getViewMode();
  Future<void> saveViewMode(DrawerViewMode mode);
  int getDrawerColumns();
  Future<void> saveDrawerColumns(int columns);
}
