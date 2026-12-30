import 'package:flutter_test/flutter_test.dart';
import 'package:nan_retro/core/constants/app_constants.dart';
import 'package:nan_retro/core/constants/channel_constants.dart';
import 'package:nan_retro/core/constants/storage_keys.dart';
import 'package:nan_retro/core/error/failures.dart';
import 'package:nan_retro/core/usecase/usecase.dart';

void main() {
  group('Core constants', () {
    test('default layout and theme constants match requirements', () {
      expect(AppConstants.appName, 'NaN Launcher');
      expect(AppConstants.defaultFavoritesColumns, 4);
      expect(AppConstants.defaultFavoritesRows, 2);
      expect(AppConstants.defaultDockSlots, 4);
      expect(AppConstants.defaultDrawerColumns, 4);
      expect(AppConstants.defaultThemeId, 'synthwave');
      expect(AppConstants.defaultDrawerViewMode, 'grid');
      expect(AppConstants.minAndroidApiLevel, 26);
    });

    test('storage keys are all unique and non-empty', () {
      final keys = <String>[
        StorageKeys.activeThemeId,
        StorageKeys.customThemesJson,
        StorageKeys.drawerViewMode,
        StorageKeys.favoritesList,
        StorageKeys.dockAppsList,
        StorageKeys.hiddenAppsList,
        StorageKeys.renamedAppsMap,
        StorageKeys.favoritesColumns,
        StorageKeys.favoritesRows,
        StorageKeys.dockSlots,
        StorageKeys.drawerColumns,
        StorageKeys.onboardingCompleted,
      ];

      expect(keys.every((k) => k.isNotEmpty), isTrue);
      expect(keys.toSet().length, keys.length);
    });

    test('platform channel names are non-empty and distinct', () {
      expect(ChannelConstants.appBridgeMethodChannel, isNotEmpty);
      expect(ChannelConstants.appEventsChannel, isNotEmpty);
      expect(
        ChannelConstants.appBridgeMethodChannel,
        isNot(ChannelConstants.appEventsChannel),
      );
    });
  });

  group('Failure value equality', () {
    test('failures of same type and message are equal', () {
      const a = StorageFailure('disk error');
      const b = StorageFailure('disk error');
      const c = PlatformFailure('disk error');

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(a.toString(), contains('StorageFailure'));
    });

    test('NoParams instances are equal', () {
      expect(const NoParams(), equals(const NoParams()));
      expect(const NoParams().hashCode, equals(const NoParams().hashCode));
    });
  });
}
