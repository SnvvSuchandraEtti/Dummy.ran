<p align="center">
  <img src="screenshots/hero-banner.svg" alt="PulseStep — Flutter Motion Lab" width="100%" />
</p>

# PulseStep (`Dummy.ran`)

An interactive Flutter animated step indicator and color motion lab with live Dart snippet export.

**Type:** UI demo (Flutter / Dart)

![PulseStep desktop Stage screen](screenshots/after-stage-1440.png)

<details>
<summary>More screenshots (mobile, Customize, dark-mode Code export, and before)</summary>

| Before (original) | Customize (1440px) | Code export, dark mode (1440px) | Mobile Stage (375px) |
| --- | --- | --- | --- |
| ![Before](screenshots/before-1440.png) | ![Customize](screenshots/after-customize-1440.png) | ![Code dark](screenshots/after-code-dark-1440.png) | ![Mobile](screenshots/after-stage-375.png) |

</details>

## What it does

PulseStep expands a single-screen Flutter learning experiment (`MySmooth` inside `randomcolor_dart`) into a four-view interactive studio where you can preview animated step indicators, tune their shape and motion curves, save custom presets locally, and copy the resulting Flutter widget snippet.

## Features

- **Interactive Stage**: Tap any node directly, step with Previous / Next buttons, run Auto-play / Pause, generate random contrast-balanced color pairs, or reset to defaults.
- **Keyboard shortcuts**: `←` / `→` to step, `Space` to toggle auto-play, `R` to randomize colors, and `1`–`9` to jump to a specific step (disabled while typing on the Presets tab).
- **Customize panel**: Adjust step count (`3`–`9`), active/inactive sizes, gap, tilt (`0°`–`90°`), corner radius (Square / Soft / Circle), outer border toggle, animation duration (`150`–`1000 ms`), easing curve (`easeInOut`, `easeOutBack`, `easeOutCubic`, `linear`), curated palettes, and a **Reduced motion** toggle (also respects OS `MediaQuery.disableAnimations`).
- **Presets**: Load four built-in presets (*Original Tilt*, *Diamond Pulse*, *Minimal Dots*, *Slow Morph*) or save/delete your own presets in local storage (`shared_preferences`), with inline validation for empty and duplicate names.
- **Live Dart code export**: Generates a copyable `AnimatedRotation` + `AnimatedContainer` snippet matching your current configuration.
- **Responsive light & dark UI**: Navigation rail on desktop (`≥ 840px`), bottom navigation bar on mobile (`< 840px`), plus a theme toggle and About dialog.

## Tech used

- Flutter 3 / Dart 3 (`Material 3`, zero external APIs)
- `shared_preferences` for local preset persistence
- `device_preview` (disabled by default; opt in with `--dart-define=DEVICE_PREVIEW=true`)

## Project structure

```text
lib/
  main.dart                    App entry point, theme setup, responsive shell, keyboard shortcuts
  models/stepper_config.dart   Config model, built-in palettes/presets, randomizer, Dart code generator
  state/stepper_controller.dart ChangeNotifier for step index, auto-play timer, theme, and saved presets
  widgets/stepper_stage.dart   Accessible animated indicator row/wrap widget
  screens/stage_screen.dart    Main interactive preview with live property readouts and controls
  screens/customize_screen.dart Geometry, palette, curve, duration, and reduced-motion controls
  screens/presets_screen.dart  Save/validate/delete custom presets and load built-in presets
  screens/code_screen.dart     Live copyable Flutter Dart snippet view
test/widget_test.dart          Widget and unit tests for stepping, tabs, validation, and serialization
web/                           Flutter web entry page, manifest, and custom SVG favicon
assets/TH.png                  Original unused image kept intact from the initial repository
screenshots/                   Real before and after screenshots at 1440px and 375px
```

## How to run it

Prerequisites: Flutter SDK (`>= 3.4.0` Dart SDK) and Chrome (for web) or a connected mobile emulator/device.

```bash
git clone https://github.com/SnvvSuchandraEtti/Dummy.ran.git
cd Dummy.ran
flutter pub get
flutter run -d chrome
```

To enable the optional `DevicePreview` frame from the original experiment:

```bash
flutter run -d chrome --dart-define=DEVICE_PREVIEW=true
```

Static analysis:

```bash
flutter analyze
```

To build a web bundle for local inspection (debug mode works without shader compilation):

```bash
flutter build web --debug --no-wasm-dry-run
```

## What was improved

| Area | Original (`original-before-upgrade`) | Upgraded |
| --- | --- | --- |
| Runtime stability | `MySmooth` returned a `Scaffold` with no `MaterialApp`, throwing `No Directionality widget found` in the console | Properly wrapped in `MaterialApp` with Material 3 light & dark themes; **0 console errors** |
| Functionality | 5 fixed shapes, prev/next arrows only | 4-view studio: Stage, Customize, Presets (`shared_preferences`), and live Dart Code export |
| Accessibility | No labels, tooltips, keyboard support, or reduced-motion handling | Semantic labels, tooltips, keyboard navigation, and reduced-motion toggle |
| Web & metadata | No `web/` target, placeholder README with encoding artifacts (`Â·`) | Full `web/` target with custom favicon, page title, meta description, responsive layouts |

The original snapshot remains available at the Git tag `original-before-upgrade`.

## Known limitations

- On the Windows verification machine used during this upgrade, Windows Application Control blocked `impellerc.exe` (used by `flutter build web` release shader compilation) and `flutter_tester.exe` (used by `flutter test`). `flutter analyze` passed with zero issues, `flutter build web --debug --no-wasm-dry-run` succeeded, and every screen, form, and control was manually exercised in Chrome at `1440px` and `375px` with zero console errors.
- Custom presets are stored locally per device/browser and are not synced across devices.
- The legacy `assets/TH.png` image is preserved in the repository history/folder and is not referenced by the upgraded UI.
