# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Flutter children's Schulte Grid (舒尔特方格) training app targeting Android, iOS, Web, and HarmonyOS. All UI text is Simplified Chinese. The app stores data locally only (no network calls).

## Common Commands

### Flutter Development
```bash
flutter pub get              # Install dependencies
flutter run                  # Run on connected device
flutter test                 # Run unit/widget tests
flutter test test/app_state_test.dart   # Run a single test file
flutter build web            # Build for web (required before UI automation)
```

### UI Automation (three-layer system)
```bash
npm run ui:audit             # CDP-based E2E: builds web, launches Chrome, drives app
npm run ui:layers            # Orchestrates all three layers + Allure reports
npm run ui:visual            # Screenshot validation (PNG checks)
npm run ui:allure            # Generate Allure results
```

Output goes to `build/ui-automation/` — screenshots in `web-cdp/screenshots/`, reports in `allure-report/`.

### HarmonyOS Release
```bash
./scripts/build_ohos_release_arm64.sh   # arm64-only HAP/APP for real devices
```

## Architecture

### State Management
Custom lightweight pattern — no external packages (no Provider/Riverpod/Bloc):
- `AppState` (ChangeNotifier) holds profile, sessions, baseline, splash state
- `AppStateScope` (InheritedNotifier) provides state via `AppStateScope.of(context)`

### Persistence
`LocalStorageService` serializes all state to a single JSON file in the system temp directory (`/tmp/schulte_app_state.json`). For tests, `debugFileName` is overridden to avoid file interference.

### Routing
Named routing via `onGenerateRoute` in `SchulteApp`. Key routes: `/` (splash), `/main`, `/training`, `/result`, `/baseline-test`. Page transitions use custom fade+slide animations (240ms).

### Training Types
- **Number Grid** (数字方格) — 5×5 grid, tap 1–25 in order
- **Letter Grid** (字母方格) — 5×5 grid, tap A–Y in order
- **Poem Sorting** (古诗排序) — tap classical Chinese poem lines in correct order

Three difficulty modes: Beginner (hints), Standard (target shown), Challenge (weakened display).

### Scoring
Stability levels: A+ (no errors, ≥98%), A (≥95%), B+ (≥90%), B (≥80%), C (<80%). Growth index combines accuracy, speed, and error count.

### UI Automation Architecture
Three-layer system with Allure reporting:
1. **Layer 1 (Web/CDP):** `scripts/ui_flow_audit_cdp.mjs` — builds Flutter Web, controls via Chrome DevTools Protocol. Uses `Semantics.identifier` for clicks.
2. **Layer 2 (Flutter Keys):** Widget tests using `ValueKey<String>` from `lib/testing/app_test_keys.dart`. `flutter test --machine` output converted to Allure.
3. **Layer 3 (Screenshot):** `scripts/visual_snapshot_gate.mjs` — validates screenshots (PNG readable, correct size, not blank).

### Test Keys Convention
All interactive elements use centralized keys from `lib/testing/app_test_keys.dart` — both `ValueKey<String>` for Flutter tests and `Semantics.identifier` for CDP automation. When adding a new page button, add the key first, then add YAML test cases and automation click steps.

### Data Models
Pure Dart classes in `lib/models/` — `TrainingSession` and `ChildProfile` are JSON serializable. Enums: `TrainingType` (number/letter/poem), `TrainingMode` (beginner/standard/challenge).

## Key Files

| File | Purpose |
|---|---|
| `lib/app/app_state.dart` | AppState + AppStateScope (state management core) |
| `lib/pages/training_page.dart` | Core training logic (grid, timer, taps, scoring) |
| `lib/services/local_storage_service.dart` | JSON persistence |
| `lib/testing/app_test_keys.dart` | Centralized test keys for all automation layers |
| `test_cases/flutter_ui_cases.yaml` | Test case definitions |
| `docs/flutter_ui_automation_architecture.md` | Full automation architecture docs |

## Dependencies

Minimal by design — only Flutter SDK packages plus `cupertino_icons` and `flutter_lints`. No external state management, HTTP, or database packages.
