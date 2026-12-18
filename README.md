# Azie AVC (`AZIEAVC/Azie-AVC`)

Offline-first cross-device Flutter workspace for educational content creation, interactive STEM visualization, slide presentations, freehand sketching, and standalone/LAN audio-visual stage sessions.

## Completed Modules

* **`TextToPagesView`** (`lib/features/text_to_pages/text_to_pages_view.dart`): Converts lesson text with STEM symbols and live visual diagram previews (`_VisualBlockPainter`) into structured pages.
* **`SlideDeckView`** (`lib/features/slide_deck/slide_deck_view.dart`): Manages presentation slides with live preview and state persistence.
* **`InteractiveCanvasView`** (`lib/features/interactive_canvas/interactive_canvas_view.dart`): Supports multi-color sketching, stroke undo/clear actions, and state emission.
* **`SimulationLabView`** (`lib/features/simulation_lab/simulation_lab_view.dart`): Provides presets (`Steady Harmonic`, `Damped Oscillator`, `Pendulum Wave`), live sliders for amplitude, frequency, damping, and time window, and custom-painted wave rendering.
* **`AvStageView`** (`lib/features/av_stage/av_stage_view.dart`): Manages session modes, stage layouts, participant/remote node rosters, stage slot limits, mute toggles, and transport settings (`Local LAN Mesh`, `Direct / Self-Hosted`, `Low-BW Audio + Sync`, `Offline Local Stage`).
* **`WorkspaceStore` & `WorkspaceHomeScreen`**: Persists module state via `Map<String, dynamic>` payloads and coordinates multi-tab workspace navigation.

## Widget Tests

Widget tests live in `test/widget_test.dart` and cover rendering and interactive state behavior across the core feature views (`TextToPagesView`, `SlideDeckView`, `InteractiveCanvasView`, `SimulationLabView`, and `AvStageView`).

## Termux + Windows Workflow

* **Termux (Android):** Handles Git operations (`status`, `add`, `commit`, `push`, `pull`) and script-assisted file edits in `~/projects/azie_avc` on `master`.
* **Windows PC:** Runs the Flutter toolchain (`flutter pub get`, `flutter analyze`, `flutter test`, and device/desktop builds).

### Run Verification on Windows

```powershell
git checkout master
git pull origin master
flutter pub get
flutter analyze
flutter test

## Offline Pilot Rollout

Azie AVC runs completely offline after installation. All workspace state, physics presets, authored pages, slides, canvas strokes, and accessibility preferences are stored locally in `workspace.json` via `path_provider` (`getApplicationDocumentsDirectory()`).

### Local Storage Paths

| Platform | Resolved Workspace Directory |
| :--- | :--- |
| **Android** | App-private internal storage: `<app_flutter>/azie_avc_workspace/` |
| **Windows** | User Documents folder: `%USERPROFILE%\Documents\azie_avc_workspace\` |

Both `workspace.json` and exported `workspace_backup.azie` files live inside this directory and persist across app restarts and device reboots.

### `.azie` Encrypted USB Backup Exchange

Because classrooms operate without continuous internet access, lesson packages are moved between faculty PCs and student/lab Android devices using passphrase-encrypted `.azie` archives:

1. **Export (Faculty / Lab Lead only):** Tap **Export .azie Backup** in the app bar, enter a session passphrase, and confirm the saved path (`workspace_backup.azie`).
2. **Transfer via USB:** Copy `workspace_backup.azie` from the source device's `azie_avc_workspace` folder onto a USB drive (or OTG flash drive for Android) and place it inside the target device's `azie_avc_workspace` folder.
3. **Restore:** Tap **Restore .azie Backup** in the app bar and enter the matching passphrase. Wrong passphrases or tampered archive bytes are automatically rejected before overwriting `workspace.json`.
