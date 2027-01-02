# NaN Launcher (`nan_retro`)

A fully offline, retro-styled Android home screen launcher built with **Flutter (Dart)** and **Kotlin**, targeting **Android 8.0 (API 26)+** portrait phones.

Zero network permissions, no runtime font downloads, and muted monochrome app icons designed to keep phone usage minimal and distraction-free.

---

## Features

- **Home Screen**
  - Live retro clock, uppercase date header, and battery level indicator
  - Configurable favorites grid
  - Bottom-aligned icon-only dock (defaults to Call, Message, Browser, and Camera when installed)
  - Configurable touch gestures (swipe up, swipe down, double tap)
- **App Drawer & Search**
  - Switchable **Grid** and **A–Z List** views (view mode persisted locally)
  - Live search filtering with Enter/Search key launching the top match
  - Empty state when no apps match
  - 3-dot overflow menu for view switching and Settings access
- **App Options (Long-Press Bottom Sheet)**
  - Pin / Unpin apps to Home favorites
  - Rename apps (with Reset to original label)
  - Hide apps from Home and App Drawer
  - Open Android App Info
  - Request uninstall (`REQUEST_DELETE_PACKAGES`)
- **Themes & Customization**
  - Five built-in offline JSON themes:
    - **Synthwave** (default)
    - **8-bit Arcade**
    - **CRT**
    - **Handheld LCD**
    - **Desktop 90s**
  - **Theme Gallery** with live mini-previews, instant apply, active badge, and custom theme edit/delete actions
  - **Theme Editor** for colors, display/body fonts, icon style (Monochrome / Original), sunset/grid toggles, glow blur, grid opacity, and tile radius
  - WCAG 2.1 **low-contrast warning** banner with computed ratio
  - Save custom themes locally (`Save as my theme`)
- **Settings, Layout & Gestures**
  - Navigate to **Theme Gallery** and **Theme Editor**
  - Adjust and persist grid/dock sizes:
    - Favorites columns (`2–6`) and rows (`1–4`)
    - Dock slots (`2–6`)
    - App drawer columns (`3–6`)
  - Bind **Swipe up**, **Swipe down**, and **Double tap** to: `None`, `Open App Drawer`, `Open Settings`, or `Open Theme Gallery`
  - **Set as default launcher** action via Android platform bridge
- **Android Bridge (Kotlin)**
  - Lists launchable apps, loads app icons, launches apps, opens app info, requests uninstall, reads battery level, and checks/requests default launcher role
  - Streams install/update/remove package events to Flutter

---

## Navigation

| Action | How |
| --- | --- |
| Open App Drawer | Swipe up on Home (default gesture) |
| Open Settings | Long-press empty background on Home, **or** open App Drawer → `⋮` menu → **Settings** |
| Open Theme Gallery / Editor | Open **Settings** → **Theme Gallery** or **Theme Editor** |
| App Options Sheet | Long-press any app icon on Home, dock, or App Drawer |

---

## Tech Stack

- **Flutter** (Dart SDK `^3.9.2`)
- **State Management:** [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod) `^3.3.2`
- **Local Persistence:** [`shared_preferences`](https://pub.dev/packages/shared_preferences) `^2.5.5`
- **Native Bridge:** Kotlin `MethodChannel` + `EventChannel` (`MainActivity.kt`)
- **Bundled Offline Fonts:** `Monoton`, `SpaceMono` (regular & bold)
- **Min Android SDK:** API 26 (Android 8.0)

---

## Project Structure

Clean Architecture organized by feature:

```text
lib/
├── app/
│   ├── app.dart                 # Root NaNLauncherApp widget
│   └── router/app_routes.dart   # Route names & onGenerateRoute
├── core/
│   ├── constants/               # Static strings, colors, dimensions, keys, defaults
│   ├── di/                      # Core Riverpod providers
│   ├── errors/                  # Failure types
│   ├── usecases/                # Base use case contracts
│   └── widgets/                 # Shared retro UI widgets (dock, tile, search bar, sunset bg)
└── features/
    ├── launcher/                # Android platform bridge, app list, icons, hide/rename, options sheet
    ├── theme/                   # JSON themes, ThemeExtension, gallery, editor, contrast check
    ├── home/                    # Home screen, clock header, favorites/dock layout
    ├── app_drawer/              # Grid & A–Z list drawer, live search
    ├── settings/                # Settings screen, layout controls, gesture bindings
    └── onboarding/              # Planned onboarding flow
```

---

## Getting Started

### Prerequisites
- Flutter SDK compatible with Dart `^3.9.2`
- Android SDK / emulator or physical Android device (API 26+)

### Install & Run

```powershell
flutter pub get
flutter run
```

> **Note:** After pulling or updating code, do a fresh `flutter run` (or full hot restart `R` if already attached) so new routes and widgets are included in the running build.

### Analyze & Test

```powershell
flutter analyze --no-pub
flutter test --no-pub
```

---

## Coding Conventions

- Follow **Clean Architecture** (`domain/`, `data/`, `presentation/`) inside each feature.
- Keep all static values in dedicated constant classes under `lib/core/constants/`.
- Use **Riverpod** for state management.
- Always use package imports (`import 'package:nan_retro/...';`), never relative imports.
- Add unit and widget tests after each feature implementation.

