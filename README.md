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

