import 'package:nan_retro/core/usecase/usecase.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';

/// Input parameters for [FilterApps].
final class FilterAppsParams {
  const FilterAppsParams({
    required this.apps,
    required this.query,
  });

  final List<InstalledApp> apps;
  final String query;
}

/// Filters and ranks installed apps by search query.
///
/// Prefix matches on [InstalledApp.label] rank before substring matches,
/// and ties break alphabetically (case-insensitive).
class FilterApps implements SyncUseCase<List<InstalledApp>, FilterAppsParams> {
  const FilterApps();

  @override
  List<InstalledApp> call(FilterAppsParams params) {
    final trimmed = params.query.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return List<InstalledApp>.unmodifiable(params.apps);
    }

    final prefixMatches = <InstalledApp>[];
    final containsMatches = <InstalledApp>[];

    for (final app in params.apps) {
      final lowerLabel = app.label.toLowerCase();
      if (lowerLabel.startsWith(trimmed)) {
        prefixMatches.add(app);
      } else if (lowerLabel.contains(trimmed)) {
        containsMatches.add(app);
      }
    }

    int byLabel(InstalledApp a, InstalledApp b) =>
        a.label.toLowerCase().compareTo(b.label.toLowerCase());

    prefixMatches.sort(byLabel);
    containsMatches.sort(byLabel);

    return List<InstalledApp>.unmodifiable(<InstalledApp>[
      ...prefixMatches,
      ...containsMatches,
    ]);
  }
}
