import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../core/avc_models.dart';

class AvcWorkspaceController extends ChangeNotifier {
  AvcUser currentUser;
  NetworkProfile networkProfile;
  final List<AvcUser> directory;
  final List<AvcSession> sessions;
  final List<AvcMessage> messages;
  final List<AvcPoll> polls;
  final List<AuditLogEntry> auditLog;

  AvcWorkspaceController({
    AvcUser? currentUser,
    this.networkProfile = NetworkProfile.standard,
    List<AvcUser>? directory,
    List<AvcSession>? sessions,
    List<AvcMessage>? messages,
    List<AvcPoll>? polls,
    List<AuditLogEntry>? auditLog,
  })  : currentUser = currentUser ??
            const AvcUser(
              id: 'usr-owner-01',
              displayName: 'Platform Owner',
              organizationId: 'org-azie-main',
              role: AvcRole.platformOwner,
              state: AccountState.active,
              presence: PresenceState.available,
              shareLastSeen: false,
            ),
        directory = directory ??
            const [
              AvcUser(
                id: 'usr-owner-01',
                displayName: 'Platform Owner',
                organizationId: 'org-azie-main',
                role: AvcRole.platformOwner,
                presence: PresenceState.available,
              ),
              AvcUser(
                id: 'usr-host-02',
                displayName: 'Session Host',
                organizationId: 'org-azie-main',
                role: AvcRole.host,
                presence: PresenceState.inMeeting,
              ),
              AvcUser(
                id: 'usr-guest-03',
                displayName: 'Timed Guest',
                organizationId: 'org-azie-main',
                role: AvcRole.guest,
                presence: PresenceState.available,
              ),
            ],
        sessions = sessions ?? [],
        messages = messages ?? [],
        polls = polls ?? [],
        auditLog = auditLog ?? [];

  void setNetworkProfile(NetworkProfile profile) {
    networkProfile = profile;
    _logAudit('SET_NETWORK_PROFILE', profile.name, stepUp: false);
    notifyListeners();
  }

  void updatePresence(PresenceState presence, {bool? shareLastSeen}) {
    currentUser = AvcUser(
      id: currentUser.id,
      displayName: currentUser.displayName,
      organizationId: currentUser.organizationId,
      role: currentUser.role,
      state: currentUser.state,
      presence: presence,
      shareLastSeen: shareLastSeen ?? currentUser.shareLastSeen,
      guestExpiresAt: currentUser.guestExpiresAt,
    );
    _logAudit('UPDATE_PRESENCE', presence.name, stepUp: false);
    notifyListeners();
  }

  void createSession({
    required String title,
    required SessionType type,
    bool waitingRoomEnabled = true,
    String? physicsLessonRefId,
  }) {
    final session = AvcSession(
      id: 'ses-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim().isEmpty ? 'Untitled AVC Session' : title.trim(),
      type: type,
      hostId: currentUser.id,
      organizationId: currentUser.organizationId,
      scheduledAt: DateTime.now(),
      waitingRoomEnabled: waitingRoomEnabled,
      physicsLessonRefId: physicsLessonRefId,
    );
    sessions.insert(0, session);
    _logAudit('CREATE_SESSION', session.id, stepUp: false);
    notifyListeners();
  }

  /// AVC-10: Recording requires explicit consent/notice before activating.
  bool toggleRecording(String sessionId, {required bool consentConfirmed}) {
    final index = sessions.indexWhere((s) => s.id == sessionId);
    if (index == -1) return false;
    final current = sessions[index];

    if (!current.recordingActive && !consentConfirmed) {
      return false;
    }

    final nextActive = !current.recordingActive;
    sessions[index] = current.copyWith(
      recordingActive: nextActive,
      recordingConsentGiven: nextActive ? true : current.recordingConsentGiven,
    );
    _logAudit(
      nextActive ? 'START_RECORDING_WITH_CONSENT' : 'STOP_RECORDING',
      sessionId,
      stepUp: currentUser.isPrivileged,
    );
    notifyListeners();
    return true;
  }

  void toggleCaptions(String sessionId, {String? language, String? translateTo}) {
    final index = sessions.indexWhere((s) => s.id == sessionId);
    if (index == -1) return;
    final current = sessions[index];
    sessions[index] = current.copyWith(
      captionsEnabled: !current.captionsEnabled,
      captionLanguage: language ?? current.captionLanguage,
      translatedLanguage: translateTo,
    );
    notifyListeners();
  }

  void sendMessage(String channelId, String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return;
    final isOffline = networkProfile == NetworkProfile.offlineCached;
    messages.add(
      AvcMessage(
        id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
        channelId: channelId,
        senderId: currentUser.id,
        senderName: currentUser.displayName,
        body: trimmed,
        sentAt: DateTime.now(),
        pendingSync: isOffline,
      ),
    );
    notifyListeners();
  }

  void createPoll(String sessionId, String question, List<String> options,
      {bool isAnonymous = true}) {
    final cleanOptions =
        options.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (question.trim().isEmpty || cleanOptions.length < 2) return;
    polls.insert(
      0,
      AvcPoll(
        id: 'poll-${DateTime.now().millisecondsSinceEpoch}',
        sessionId: sessionId,
        question: question.trim(),
        options: cleanOptions,
        isAnonymous: isAnonymous,
        isOpen: true,
      ),
    );
    notifyListeners();
  }

  void votePoll(String pollId, int optionIndex) {
    final idx = polls.indexWhere((p) => p.id == pollId);
    if (idx == -1) return;
    final poll = polls[idx];
    if (!poll.isOpen || optionIndex < 0 || optionIndex >= poll.options.length) {
      return;
    }
    final updatedVotes = Map<int, int>.from(poll.votes);
    updatedVotes[optionIndex] = (updatedVotes[optionIndex] ?? 0) + 1;
    polls[idx] = AvcPoll(
      id: poll.id,
      sessionId: poll.sessionId,
      question: poll.question,
      options: poll.options,
      votes: updatedVotes,
      isAnonymous: poll.isAnonymous,
      isOpen: poll.isOpen,
    );
    notifyListeners();
  }

  Map<String, dynamic> toWorkspaceJson() => {
        'specRevision': '0.2',
        'exportedAt': DateTime.now().toIso8601String(),
        'networkProfile': networkProfile.name,
        'currentUser': currentUser.toJson(),
        'sessions': sessions.map((s) => s.toJson()).toList(),
        'messages': messages.map((m) => m.toJson()).toList(),
        'auditLog': auditLog.map((a) => a.toJson()).toList(),
      };

  Future<String> writeWorkspaceFile(String filePath) async {
    final file = File(filePath);
    await file.parent.create(recursive: true);
    final encoded = const JsonEncoder.withIndent('  ').convert(toWorkspaceJson());
    await file.writeAsString(encoded);
    _logAudit('SAVE_WORKSPACE_JSON', filePath, stepUp: false);
    notifyListeners();
    return file.path;
  }

  void _logAudit(String action, String target, {required bool stepUp}) {
    auditLog.insert(
      0,
      AuditLogEntry(
        id: 'aud-${DateTime.now().millisecondsSinceEpoch}-${auditLog.length}',
        timestamp: DateTime.now(),
        actorId: currentUser.id,
        action: action,
        target: target,
        stepUpVerified: stepUp,
      ),
    );
  }
}
