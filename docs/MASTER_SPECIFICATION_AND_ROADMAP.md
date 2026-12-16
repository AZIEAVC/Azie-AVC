# AZIE Integrated Digital Platform & Azie AVC — Master Specification & Roadmap (Rev 0.4)

**Repository:** `AZIEAVC/Azie-AVC` | **Verified CI Anchor:** `95935a2` | **Status:** Working Specification

## 1. Product Boundaries
- **AZIE Integrated Digital Platform:** Unified umbrella shell and shared services.
- **Azie AVC (`AVC-01`–`AVC-20`):** Specialist audio-visual communication and collaboration product.
- **Physics by Azanaw:** Separately governed educational product; integrates only via versioned, signed-token APIs (`INT-01`–`INT-05`).
- **Biometric & Privacy Rule (`AVC-02`, `AVC-17`):** OS-native biometric step-up for owner/admin actions; zero DNA/genetic inference or raw template storage.

## 2. Active App Baseline (`APP-01`–`APP-09`)
- `APP-01`: `WorkspaceHomeScreen` & `AppShell` (5-tab navigation)
- `APP-02`: `AzieAvcBrand` & `AppTheme`
- `APP-03`: `WorkspaceStore` (offline-first JSON persistence)
- `APP-04`: `SimulationLabView` (interactive wave/motion lab)
- `APP-05`: `TextToPagesView` (lesson text-to-pages & diagram blocks)
- `APP-06`: `SlideDeckView` (slide builder & presenter)
- `APP-07`: `InteractiveCanvasView` (freehand & diagram canvas)
- `APP-08`: `AVStageView` (audio-visual stage shell)
- `APP-09`: `PhysicsFormulaEditor`, `PhysicsUnitConverterBar`, & `PhysicsFormulaPresets`

## 3. Sprint 1–6 Execution Checklist
- [x] `P1-01`: Integrate `PhysicsFormulaEditor` into `SimulationLabView` & `TextToPagesView` (`95935a2`)
- [x] `P1-02`: Save consolidated Master Specification & Roadmap to `docs/MASTER_SPECIFICATION_AND_ROADMAP.md`
- [ ] `P1-03`: Create `PhysicsFormulaPresets` categorized formula chip bar (`PROD-04`)
- [ ] `P1-04`: Wire "Simulate This" equation-to-simulation auto-wiring (`EDGE-11`)
- [ ] `P1-05`: Expand `test/widget_test.dart` for presets, auto-wiring, and 360x800 phone layout (`PROD-08`)
- [ ] `P1-06`: Upgrade `WorkspaceStore` with encrypted storage (`PROD-03`) & `.azie` backup export (`PROD-05`)
- [ ] `P2-01`–`P2-05`: Replaceable adapters (`AVC-20`), RBAC (`AVC-01`), biometric owner gate (`AVC-02`), Offline Outbox (`PROD-01`)
- [ ] `P3-01`–`P3-05`: Contacts/presence, chat, WebRTC/Opus calls, Vector-First Live Mode (`EDGE-01`), QR join (`EDGE-14`)
- [ ] `P4-01`–`P4-05`: Live Executable Canvas (`EDGE-06`), LAN Mesh (`EDGE-02`), Replay Capsules (`EDGE-03`), Bilingual Captions (`EDGE-04`)
- [ ] `P5-01`–`P5-05`: Universal Analyzer (`Part 333`), Design Maker (`Part 334`), ERP (`Part 330`), Physics integration (`INT-01`–`03`), Release Gate
