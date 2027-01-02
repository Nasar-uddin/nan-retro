import 'package:nan_retro/core/constants/app_constants.dart';

/// Immutable representation of the Home screen layout configuration.
final class HomeLayout {
  const HomeLayout({
    required this.favoriteKeys,
    required this.dockKeys,
    this.favoritesColumns = AppConstants.defaultFavoritesColumns,
    this.favoritesRows = AppConstants.defaultFavoritesRows,
    this.dockSlots = AppConstants.defaultDockSlots,
  });

  final List<String> favoriteKeys;
  final List<String> dockKeys;
  final int favoritesColumns;
  final int favoritesRows;
  final int dockSlots;

  int get maxFavorites => favoritesColumns * favoritesRows;

  HomeLayout copyWith({
    List<String>? favoriteKeys,
    List<String>? dockKeys,
    int? favoritesColumns,
    int? favoritesRows,
    int? dockSlots,
  }) {
    return HomeLayout(
      favoriteKeys: favoriteKeys ?? this.favoriteKeys,
      dockKeys: dockKeys ?? this.dockKeys,
      favoritesColumns: favoritesColumns ?? this.favoritesColumns,
      favoritesRows: favoritesRows ?? this.favoritesRows,
      dockSlots: dockSlots ?? this.dockSlots,
    );
  }

  static const HomeLayout defaults = HomeLayout(
    favoriteKeys: <String>[],
    dockKeys: <String>[],
  );
}
