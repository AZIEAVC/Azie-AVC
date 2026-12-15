![Azie AVC Banner](assets/banner.jpg)

# azie-avc

Offline-first Flutter educational workspace for **Bahir Dar Special Boarding School**, built for reliable local use alongside cross-device workflows.

## Key Features and Architecture

- **5-Tab Workspace (`WorkspaceHomeScreen`)**: Organized across Simulation Lab, Text-to-Pages, Slide Deck, Interactive Canvas, and AV Stage.
- **Standalone AV Stage**: Dedicated media and presentation stage for audiovisual learning activities.
- **Governance and Tiers**: Multi-tier access and workspace structure managed within the app shell (`AppShell`).
- **Accessibility and Sensors**: Supports acoustic accessibility, sensor input, and light/dark theming (`AzieAvcBrand` / `AppTheme`).
- **Offline-First Persistence (`WorkspaceStore`)**: Saves and loads workspace state locally as JSON via `Future<Map<String, dynamic>> loadWorkspace()`.

## Project Structure

- `lib/app/app_shell.dart`
- `lib/app/app_theme.dart`
- `lib/core/persistence/workspace_store.dart`
- `lib/features/workspace/workspace_home_screen.dart`

## Getting Started

1. Run `flutter doctor` to verify your Flutter SDK setup.
2. Run `flutter pub get` and `flutter run` to launch the workspace.
