import 'avc_models.dart';

/// AVC-20: Replaceable adapter contracts so Azie AVC avoids vendor lock-in
/// and operates standalone even if external integrations are unavailable.

abstract class IdentityAdapter {
  Future<AvcUser?> currentUser();
  Future<bool> verifyStepUpAuth({required String reason});
  Future<void> revokeSession(String sessionId);
}

abstract class RealtimeMediaAdapter {
  Future<void> joinMediaRoom({
    required String sessionId,
    required bool audioEnabled,
    required bool videoEnabled,
    required NetworkProfile networkProfile,
  });
  Future<void> setAudioMuted(bool muted);
  Future<void> setVideoEnabled(bool enabled);
  Future<void> setScreenShare(bool active);
  Future<void> leaveMediaRoom(String sessionId);
}

abstract class StorageAdapter {
  Future<void> saveWorkspaceSnapshot(Map<String, dynamic> snapshot);
  Future?> loadWorkspaceSnapshot();
}

/// INT-01 / INT-02 / INT-03: Scoped, read-only bridge to Physics by Azanaw.
/// Never shares raw databases or learner academic records.
abstract class PhysicsBridgeAdapter {
  Future<AvcSession?> createSessionFromLessonToken({
    required String signedToken,
    required String lessonRefId,
    required String lessonTitle,
    required String hostId,
  });
}
