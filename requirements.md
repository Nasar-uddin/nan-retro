# NaN Launcher — Requirements

## 1. Overview
**NaN Launcher** is a retro-styled Android home screen launcher built with **Flutter** and **Kotlin**. It is designed to run completely offline on portrait phones running **Android 8.0 (API 26) and later**, with customizable retro themes starting with **Synthwave** as the default.

- **App Name:** NaN Launcher
- **Platform:** Android 8.0 (API 26)+, portrait phones
- **Stack:** Flutter (Dart) + Kotlin (Android platform channel)
- **Connectivity:** Fully offline (no network permissions required)
- **State Management:** Riverpod
- **Local Persistence:** `shared_preferences`
- **Architecture:** Clean Architecture with all static values centralized in dedicated files and classes
- **Reference Mockups:** [Home.png](./Home.png), [app-drawer.png](./app-drawer.png)

---

## 2. Functional Requirements

### 2.1 Android Launcher Integration & App Bridge
- **FR-01:** Register the main activity as a valid Android home launcher using `MAIN`, `HOME`, and `DEFAULT` intent filters with `launchMode="singleTask"`.
- **FR-02:** Declare the `<queries>` manifest entry so installed launcher activities can be queried on Android 11+ (package visibility).
- **FR-03:** Provide a Kotlin platform channel supporting:
  - Listing all launchable installed applications.
  - Fetching application icons.
  - Launching an application by package/component name.
  - Opening the system App Info screen.
  - Triggering app uninstallation (`REQUEST_DELETE_PACKAGES`).
- **FR-04:** Listen for package lifecycle events (install, update, uninstall) in Kotlin and emit live updates to Flutter so the app list stays synchronized without a restart.
- **FR-05:** Pressing **Home** or **Back** while on Home stays on Home; pressing **Home** or **Back** from the App Drawer or other launcher screens returns to Home.

### 2.2 Theme System & Visual Foundation
- **FR-06:** Define a JSON-based theme schema mapped to a Flutter `ThemeExtension` so all colors, fonts, corner radii, icon styles, and visual effects come strictly from the active theme file.
- **FR-07:** Bundle all required fonts locally (no runtime font downloads).
- **FR-08:** Build reusable theme-aware shared widgets:
  - App tile (rounded-square icon tile + label)
  - Dock container
  - Search bar with overflow menu
  - Retro sunset background (horizon + perspective neon grid)
- **FR-09:** Ship **5 built-in retro themes**:
  1. **Synthwave** *(default)*
  2. **8-bit Arcade**
  3. **CRT**
  4. **Handheld LCD**
  5. **Desktop 90s**
- **FR-10:** Provide a **Theme Gallery** to browse and apply built-in and saved user themes.
- **FR-11:** Provide a **Theme Editor** allowing users to customize:
  - Colors
  - Font
  - Icon style
  - Visual effects
- **FR-12:** Display a **low-contrast warning** in the Theme Editor when chosen color combinations have poor legibility.
- **FR-13:** Allow users to save custom configurations via **"Save as my theme"**.
- **FR-14:** Theme changes apply immediately across the app and persist across restarts.

### 2.3 Home Screen
*(Reference: [Home.png](./Home.png))*
- **FR-15:** Display the current date in uppercase above the clock (e.g., `WED · 30 DEC`).
- **FR-16:** Display a large retro multi-line display clock with neon glow styling (e.g., `18:14`).
- **FR-17:** Display a pill-shaped outlined **Battery** indicator showing the label `"Battery"`, a progress bar fill, and the current percentage (e.g., `72%`).
- **FR-18:** Render the Synthwave striped sunset semicircle resting on a horizon line with a perspective neon grid floor beneath it.
- **FR-19:** Display a **favorites grid** positioned above the dock (4 columns × 2 rows by default; configurable via layout settings). Each tile shows:
  - A rounded-square solid accent-colored tile (cycling palette accents across columns in Synthwave) with a subtle drop shadow.
  - A dark monochrome line icon centered inside.
  - A concise app label centered below.
- **FR-20:** Display a **floating dock** anchored near the bottom with a rounded glowing outline border, holding 4 labelled apps by default (e.g., Phone, Messages, Browser, Settings) styled with the same tile design.
- **FR-21:** Support **swipe up** on Home to open the App Drawer.

### 2.4 App Drawer & Search
*(Reference: [app-drawer.png](./app-drawer.png))*
- **FR-22:** Display the retro neon display title `"ALL APPS"` at the top-left.
- **FR-23:** Support two switchable view modes:
  - **Grid view** (4 columns by default, alphabetically sorted, matching the Home tile style).
  - **A–Z List view**.
- **FR-24:** Anchor a floating pill-shaped **search bar** at the bottom above the system gesture area (below the perspective neon grid floor), containing:
  - Leading search icon and `"Search apps"` placeholder text.
  - Trailing 3-dot overflow menu to switch between Grid and A–Z List views.
- **FR-25:** Persist the selected App Drawer view mode across restarts.
- **FR-26:** Filter installed apps live as the user types in the search bar.
- **FR-27:** Pressing **Enter** on the keyboard opens the top matching search result.
- **FR-28:** Display a clear empty state when no apps match the current search query.

### 2.5 App Options Sheet
- **FR-29:** Provide an app options sheet (e.g., via long-press on an app tile) with actions to:
  - **Pin / unpin** to Home favorites or dock
  - **Rename** the app label within the launcher
  - **Hide** the app from the drawer
  - **App info** (opens system App Info page)
  - **Uninstall** (launches Android uninstall confirmation)

### 2.6 Settings, Layout, Gestures & Onboarding
- **FR-30:** Provide a **Settings** screen allowing configuration of:
  - Theme selection / editor access
  - Grid and dock layout (columns, rows, dock slots)
  - Gesture actions
- **FR-31:** Provide a first-run **Onboarding** flow to:
  - Guide the user to set NaN Launcher as the default home app.
  - Let the user pick an initial retro theme.

---

## 3. UI & Design Specifications (from Mockups)

| Element | Home (`Home.png`) | App Drawer (`app-drawer.png`) |
|---|---|---|
| **Background** | Deep dark purple sky, striped sunset semicircle (yellow → orange → pink), magenta perspective grid floor | Deep dark purple background, magenta perspective grid floor above the search bar |
| **Header** | Centered date (`WED · 30 DEC`), large glowing multi-line neon clock (`18:14`), outlined pill battery bar | Top-left glowing multi-line neon title (`ALL APPS`) |
| **App Tiles** | 4-column × 2-row favorites grid; rounded-square solid tiles cycling pink, amber, cyan, purple with dark line icons, subtle shadow, and centered label below | 4-column alphabetically sorted grid; identical tile, icon, shadow, and label styling |
| **Bottom Region** | Floating rounded dock with glowing magenta outline holding 4 labelled apps | Floating pill search bar (`Search apps`) with glowing magenta outline, search icon, and 3-dot menu icon |

---

## 4. Non-Functional Requirements

### 4.1 Performance & Reliability
- **NFR-01:** Cold/warm return to the Home screen completes in **under 500 ms**.
- **NFR-02:** Maintain smooth **60 fps** scrolling, gestures, and theme transitions, including on budget Android devices.
- **NFR-03:** Keep background battery usage minimal (fully offline, event-driven package updates).
- **NFR-04:** Gracefully fall back to built-in default settings or the default Synthwave theme if stored settings or theme JSON data is missing or corrupted.

### 4.2 Accessibility & Compatibility
- **NFR-05:** Meet readability and accessibility best practices (semantics/labels, touch targets, and low-contrast warnings for custom themes).
- **NFR-06:** Test across multiple phone brands and screen sizes, including at least one budget device running portrait mode on Android 8.0 (API 26)+.

### 4.3 Code Quality & Architecture
- **NFR-07:** Strictly follow **Clean Architecture** (separation of domain, data, and presentation layers).
- **NFR-08:** Store all static values (strings, dimensions, theme keys, channel names, defaults) in dedicated files and classes.
- **NFR-09:** Use **Riverpod** for all state management.

---

## 5. Testing Requirements
- **TR-01:** Unit tests for theme JSON parsing, search filtering logic, and local storage / corruption fallback handling.
- **TR-02:** Widget tests for the core screens (Home, App Drawer, Search) and shared widgets after each feature implementation.
- **TR-03:** Manual device verification across multiple Android phone brands and a budget device.

---

## 6. Release Requirements (Version 1)
- App launcher icon
- Store/marketing screenshots
- Privacy statement (offline-only, no data collection)
- Signed release build (APK/AAB)

---

## 7. Out of Scope for Version 1 (Planned Roadmap)
- **Post-v1:** Folders, hidden apps management screen, wallpaper picker, backup and restore, About page.
- **Later:** Home screen widgets, external icon packs, notification badges, work profile support, tablet layouts.
