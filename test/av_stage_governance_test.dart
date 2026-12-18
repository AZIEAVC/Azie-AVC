import 'package:azie_avc/data/av_stage_governance.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AvStageState, Role Governance & Accessibility', () {
    test('advances cues and stops at end when not looping', () {
      var state = const AvStageState(
        cues: <StageCue>[
          StageCue(id: 'c1', title: 'Intro', scriptSummary: 'Launch track', durationSeconds: 20),
          StageCue(id: 'c2', title: 'Analysis', scriptSummary: 'Compare velocity', durationSeconds: 25),
        ],
      ).play();

      state = state.advanceSeconds(20);
      expect(state.activeCueIndex, 1);
      expect(state.elapsedSecondsInCue, 0);
      expect(state.isPlaying, isTrue);

      state = state.advanceSeconds(25);
      expect(state.activeCueIndex, 1);
      expect(state.isPlaying, isFalse);
    });

    test('enforces role permissions and round-trips accessibility settings', () {
      const studentState = AvStageState(
        role: WorkspaceRole.student,
        accessibility: AccessibilitySettings(
          highContrast: true,
          reducedMotion: true,
          captionsEnabled: true,
          acousticCueChimes: false,
          sensorHapticsEnabled: true,
          textScaleFactor: 1.25,
        ),
      );

      expect(studentState.role.canEditLesson, isFalse);
      expect(studentState.role.canExportArchive, isFalse);
      expect(WorkspaceRole.faculty.canManageGovernance, isTrue);

      final roundTripped = AvStageState.fromJson(studentState.toJson());
      expect(roundTripped.role, WorkspaceRole.student);
      expect(roundTripped.accessibility.highContrast, isTrue);
      expect(roundTripped.accessibility.reducedMotion, isTrue);
      expect(roundTripped.accessibility.acousticCueChimes, isFalse);
      expect(roundTripped.accessibility.textScaleFactor, closeTo(1.25, 1e-9));
    });
  });
}
