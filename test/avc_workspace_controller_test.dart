import 'package:flutter_test/flutter_test.dart';
import 'package:azie_avc/core/avc_models.dart';
import 'package:azie_avc/state/avc_workspace_controller.dart';

void main() {
  group('AvcWorkspaceController Rev 0.2 checks', () {
    test('blocks recording without consent and allows with consent (AVC-10)', () {
      final c = AvcWorkspaceController();
      c.createSession(title: 'Physics Seminar', type: SessionType.classroom);
      final sessionId = c.sessions.first.id;

      final blocked = c.toggleRecording(sessionId, consentConfirmed: false);
      expect(blocked, isFalse);
      expect(c.sessions.first.recordingActive, isFalse);

      final allowed = c.toggleRecording(sessionId, consentConfirmed: true);
      expect(allowed, isTrue);
      expect(c.sessions.first.recordingActive, isTrue);
      expect(
        c.auditLog.any((e) => e.action == 'START_RECORDING_WITH_CONSENT'),
        isTrue,
      );
    });

    test('creates poll and records votes (AVC-12)', () {
      final c = AvcWorkspaceController();
      c.createPoll('ses-1', 'Ready for next topic?', ['Yes', 'No']);
      expect(c.polls.length, 1);

      c.votePoll(c.polls.first.id, 0);
      expect(c.polls.first.votes[0], 1);
    });

    test('queues message with pendingSync in offlineCached mode (AVC-14)', () {
      final c = AvcWorkspaceController(
        networkProfile: NetworkProfile.offlineCached,
      );
      c.sendMessage('main-channel', 'Offline note');
      expect(c.messages.length, 1);
      expect(c.messages.first.pendingSync, isTrue);
    });
  });
}
