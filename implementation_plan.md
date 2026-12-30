# Retro Launcher: Implementation Plan

Flutter + Kotlin, Android 8.0 (API 26) and later, portrait phones, fully offline.


## Pages that will be in the MVP
| Page | What it does |
| --- | --- |
| Onboarding | Set as default launcher, pick a starting theme |
| Home | Clock, date, battery, favorite apps, dock |
| App drawer and search | All apps, A–Z list or grid, search box |
| App options (bottom sheet) | Pin, rename, hide, app info, uninstall |
| Settings | Entry point to every option below |
| Theme gallery | Preview and apply built-in themes |
| Theme editor | Change colors, font, icon style, effects |
| Layout and gestures | Grid size, dock, swipe and tap actions |
| Folders (overlay) | Group apps on the home screen |
| Hidden apps | View and restore hidden apps |
| Wallpaper picker | Retro wallpapers or your own image |
| Backup and restore | Export or import layout and themes as a file |
| About | Version, licenses, privacy statement |

## Phase 1: Project setup and Android bridge
- [x] Create the Flutter project; add Riverpod and `shared_preferences`.
- [x] Configure the activity: `MAIN`, `HOME`, `DEFAULT` intent filters and `singleTask`.
- [x] Add the `<queries>` entry for launcher activities.
- [x] Write the Kotlin platform channel: list apps, get icons, launch, app info, uninstall (`REQUEST_DELETE_PACKAGES`).
- [x] Send install, update and uninstall events to Flutter.

**Done when:** the app can be set as home and launches any installed app.

## Phase 2: Theme foundation
- [x] Define the theme JSON model and a `ThemeExtension`.
- [x] Bundle the fonts.
- [x] Build shared widgets: app tile, dock, search bar, sunset background.
- [x] Add the Synthwave theme as the default.

**Done when:** all colors, fonts and corner shapes come from the theme file.

## Phase 3: Core screens
- [x] **Home:** clock, date, battery, favorites, labelled dock, swipe up for all apps.
- [x] **App drawer:** grid and A–Z list, bottom search bar, 3-dot menu to switch view (saved).
- [x] **Search:** filter as you type, open the top result with Enter, empty state.
- [x] Make Home and Back return to or stay on Home.

**Done when:** the three screens match the design and work with real apps.

## Phase 4: Themes and customization
- [x] Add 8-bit Arcade, CRT, Handheld LCD and Desktop 90s.
- [x] Build the theme gallery and theme editor (colors, font, icon style, effects).
- [x] Add the low-contrast warning and "save as my theme".

**Done when:** themes change instantly and survive a restart.

## Phase 5: Launcher features
- [ ] App options sheet: pin, rename, hide, app info, uninstall.
- [ ] Settings, grid and dock layout, gestures.
- [ ] Onboarding: set as default, pick a theme.

**Done when:** every version 1 page is usable.

## Phase 6: Testing and release
- [ ] Unit tests for theme parsing, search and storage; widget tests for the core screens.
- [ ] Test on several phone brands and a budget device.
- [ ] Check speed (home in under 500 ms, 60 fps), accessibility and battery use.
- [ ] Fall back to defaults if a settings or theme file is damaged.
- [ ] Prepare the icon, screenshots, privacy statement and signed release build.

## After version 1
Folders, hidden apps screen, wallpaper picker, backup and restore, About page. Later: widgets, icon packs, notification badges, work profile, tablets.