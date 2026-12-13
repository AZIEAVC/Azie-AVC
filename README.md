<<<<<<< HEAD
# Azie AVC

Azie AVC is a mobile-first audiovisual communication and collaboration platform built for real-time calls, meetings, chat, screen sharing, handouts, and low-bandwidth resilience. Kept strictly separate from Physics by Azanaw, it uses provider-independent adapters, strong privacy and access controls, and phased smart presentation and media tools.

---

## Core Capabilities

- **Real-time calls and meetings:** Low-latency audio and video sessions designed for mobile devices.
- **Chat and screen sharing:** In-session messaging and live screen broadcasting.
- **Handouts and collaborative sharing:** Structured distribution of session materials and documents.
- **Low-bandwidth resilience:** Adaptive media quality and graceful fallback under constrained network conditions.
- **Phased smart presentation and media tools:** Modular presentation features rolled out iteratively across development phases.

---

## Architecture & Principles

- **Mobile-first design:** Built around mobile workflows, touch ergonomics, and varying network conditions.
- **Provider-independent adapters:** Decouples core platform behavior from specific underlying media, signaling, or storage providers so backends can be swapped without rewriting core logic.
- **Privacy & access controls:** Enforces strict session boundaries, role-based permissions, and data isolation.
- **Project separation:** Maintained strictly separate from Physics by Azanaw in codebase, infrastructure, and branding.

---

## Planned Repository Structure

```text
Azie-AVC/
├── docs/                  # Architecture notes, specs, and milestone plans
├── lib/                   # Core mobile application source code
│   ├── core/              # Shared utilities, constants, error handling, and theme
│   ├── adapters/          # Provider-independent interfaces (media, signaling, storage)
│   ├── features/          # Modular feature slices
│   │   ├── auth/          # Identity, session tokens, and access boundaries
│   │   ├── meetings/      # Audio/video rooms, participant state, low-bandwidth logic
│   │   ├── chat/          # Real-time messaging and session threads
│   │   ├── sharing/       # Screen sharing and collaborative handouts
│   │   └── presentation/  # Phased smart presentation and media tools
│   └── main.dart          # Application entry point
├── test/                  # Unit, widget, and adapter contract tests
├── .gitignore             # Excludes build artifacts, local env files, and secrets
└── README.md              # Project overview and roadmap
=======
# Azie AVC Workspace (`azie-avc-workspace-`)

Cross-device educational platform and research workspace built with Flutter and Dart.

## Overview

- **Repository:** `https://github.com/AZIEAVC/azie-avc-workspace-.git`
- **Environment:** Flutter / Dart workspace developed across Termux (Android) and desktop/PC workflows
- **Current Baseline:** `main` branch synced with `origin/main`

## Project Structure

- `lib/` — Application modules and views (including slide deck and feature views)
- `pubspec.yaml` — Flutter dependencies and workspace configuration

## Getting Started

1. Ensure Flutter and Dart are installed in your development environment.
2. Fetch packages:

```bash
flutter pub get

flutter run

## Verify and Commit `README.md`

After creating the file, check its contents and push it to `origin/main` when ready:

```bash
cd ~/azie_avc && head -n 15 README.md && git status -sb
cd ~/azie_avc && ls -la && find lib -maxdepth 3 -type f 2>/dev/null | sort

cd ~/azie_avc && find lib -type f | sort

[200~cd ~/azie_avc && find lib -type f | sort
~
cd ~/azie_avc && git add README.md && git commit -m "Add README.md" && git push -u origin main

cd ~/azie_avc && git add README.md && git commit -m "Add README.md" && git push -u origin main
cd ~/azie_avc && find lib -type f | sort
cd ~/azie_avc && flutter pub get && flutter analyze
cd ~/azie_avc && find lib -type f | sort && ls -la README* TODO* PLAN* 2>/dev/null || true

cd ~/azie_avc && git add README.md && git commit -m "Add README.md" && git push -u origin main

cd ~/azie_avc && cat << 'EOF' > README.md
# Azie AVC Workspace (`azie-avc-workspace-`)

Cross-device educational platform and research workspace built with Flutter and Dart.

## Overview

- **Repository:** `https://github.com/AZIEAVC/azie-avc-workspace-.git`
- **Environment:** Flutter / Dart workspace developed across Termux (Android) and desktop/PC workflows
- **Current Baseline:** `main` branch synced with `origin/main`

## Project Structure

- `lib/` — Application modules and views (including slide deck and feature views)
- `pubspec.yaml` — Flutter dependencies and workspace configuration

## Getting Started

1. Ensure Flutter and Dart are installed in your development environment.
2. Fetch packages:

```bash
flutter pub get

flutter run

## Verify and Commit `README.md`

After creating the file, check its contents and push it to `origin/main` when ready:

```bash
cd ~/azie_avc && head -n 15 README.md && git status -sb
cd ~/azie_avc && ls -la && find lib -maxdepth 3 -type f 2>/dev/null | sort

cd ~/azie_avc && find lib -type f | sort

[200~cd ~/azie_avc && find lib -type f | sort
~
cd ~/azie_avc && git add README.md && git commit -m "Add README.md" && git push -u origin main

cd ~/azie_avc && git add README.md && git commit -m "Add README.md" && git push -u origin main
cd ~/azie_avc && find lib -type f | sort
cd ~/azie_avc && flutter pub get && flutter analyze
cd ~/azie_avc && find lib -type f | sort && ls -la README* TODO* PLAN* 2>/dev/null || true

cd ~/azie_avc && git add README.md && git commit -m "Add README.md" && git push -u origin main

cd ~/azie_avc && git add README.md && git commit -m "Add README.md" && git push -u origin main && find lib -type f | sort

cd ~/azie_avc && find lib -type f | sort && ls -la

cd ~/azie_avc && find lib -type f | sort && ls -la README.md 2>/dev/null || true

[200~cd ~/azie_avc && find lib -type f | sort && ls -la README.md 2>/dev/null || true
~
cd ~/azie_avc && git add README.md && git commit -m "Add README.md" && git push -u origin main

cd ~/azie_avc && git status -sb && echo "--- lib files ---" && find lib -type f | sort

[200~cd ~/azie_avc && git status -sb && echo "--- lib files ---" && find lib -type f | sort
~
mkdir -p lib/core && cat << 'EOF' > lib/core/avc_models.dart
enum ProductBoundary {
  aziePlatform,
  azieAvc,
  physicsByAzanaw,
}

enum AvcRole {
  platformOwner,
  securityAdmin,
  orgAdmin,
  host,
  coHost,
  member,
  guest,
  supportOperator,
  auditor,
}

enum AccountState {
  invited,
  pendingVerification,
  active,
  suspended,
  locked,
  closed,
}

enum PresenceState {
  available,
  busy,
  inMeeting,
  doNotDisturb,
  offline,
}

enum SessionType {
  audioCall,
  videoCall,
  meeting,
  classroom,
  webinar,
  broadcast,
}

enum NetworkProfile {
  standard,
  lowData,
  audioOnly,
  offlineCached,
}

class AvcUser {
  final String id;
  final String displayName;
  final String? organizationId;
  final AvcRole role;
  final AccountState state;
  final PresenceState presence;
  final bool shareLastSeen;
  final DateTime? guestExpiresAt;

  const AvcUser({
    required this.id,
    required this.displayName,
    this.organizationId,
    required this.role,
    this.state = AccountState.active,
    this.presence = PresenceState.available,
    this.shareLastSeen = false,
    this.guestExpiresAt,
  });

  bool get isPrivileged =>
      role == AvcRole.platformOwner ||
      role == AvcRole.securityAdmin ||
      role == AvcRole.orgAdmin;

  bool get isGuestExpired =>
      role == AvcRole.guest &&
      guestExpiresAt != null &&
      DateTime.now().isAfter(guestExpiresAt!);

  Map<String, dynamic> toJson() => {
        'id': id,
        'displayName': displayName,
        'organizationId': organizationId,
        'role': role.name,
        'state': state.name,
        'presence': presence.name,
        'shareLastSeen': shareLastSeen,
        'guestExpiresAt': guestExpiresAt?.toIso8601String(),
      };

  factory AvcUser.fromJson(Map<String, dynamic> json) => AvcUser(
        id: json['id'] as String,
        displayName: json['displayName'] as String,
        organizationId: json['organizationId'] as String?,
        role: AvcRole.values.byName(json['role'] as String),
        state: AccountState.values.byName(json['state'] as String),
        presence: PresenceState.values.byName(json['presence'] as String),
        shareLastSeen: (json['shareLastSeen'] as bool?) ?? false,
        guestExpiresAt: json['guestExpiresAt'] != null
            ? DateTime.parse(json['guestExpiresAt'] as String)
            : null,
      );
}

class AvcSession {
  final String id;
  final String title;
  final SessionType type;
  final String hostId;
  final String? organizationId;
  final DateTime scheduledAt;
  final bool waitingRoomEnabled;
  final bool isLocked;
  final bool recordingActive;
  final bool recordingConsentGiven;
  final bool captionsEnabled;
  final String captionLanguage;
  final String? translatedLanguage;
  final String? physicsLessonRefId; // Scoped reference only (INT-01/03)

  const AvcSession({
    required this.id,
    required this.title,
    required this.type,
    required this.hostId,
    this.organizationId,
    required this.scheduledAt,
    this.waitingRoomEnabled = true,
    this.isLocked = false,
    this.recordingActive = false,
    this.recordingConsentGiven = false,
    this.captionsEnabled = false,
    this.captionLanguage = 'en',
    this.translatedLanguage,
    this.physicsLessonRefId,
  });

  AvcSession copyWith({
    bool? waitingRoomEnabled,
    bool? isLocked,
    bool? recordingActive,
    bool? recordingConsentGiven,
    bool? captionsEnabled,
    String? captionLanguage,
    String? translatedLanguage,
  }) {
    return AvcSession(
      id: id,
      title: title,
      type: type,
      hostId: hostId,
      organizationId: organizationId,
      scheduledAt: scheduledAt,
      waitingRoomEnabled: waitingRoomEnabled ?? this.waitingRoomEnabled,
      isLocked: isLocked ?? this.isLocked,
      recordingActive: recordingActive ?? this.recordingActive,
      recordingConsentGiven:
          recordingConsentGiven ?? this.recordingConsentGiven,
      captionsEnabled: captionsEnabled ?? this.captionsEnabled,
      captionLanguage: captionLanguage ?? this.captionLanguage,
      translatedLanguage: translatedLanguage ?? this.translatedLanguage,
      physicsLessonRefId: physicsLessonRefId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'type': type.name,
        'hostId': hostId,
        'organizationId': organizationId,
        'scheduledAt': scheduledAt.toIso8601String(),
        'waitingRoomEnabled': waitingRoomEnabled,
        'isLocked': isLocked,
        'recordingActive': recordingActive,
        'recordingConsentGiven': recordingConsentGiven,
        'captionsEnabled': captionsEnabled,
        'captionLanguage': captionLanguage,
        'translatedLanguage': translatedLanguage,
        'physicsLessonRefId': physicsLessonRefId,
      };

  factory AvcSession.fromJson(Map<String, dynamic> json) => AvcSession(
        id: json['id'] as String,
        title: json['title'] as String,
        type: SessionType.values.byName(json['type'] as String),
        hostId: json['hostId'] as String,
        organizationId: json['organizationId'] as String?,
        scheduledAt: DateTime.parse(json['scheduledAt'] as String),
        waitingRoomEnabled: (json['waitingRoomEnabled'] as bool?) ?? true,
        isLocked: (json['isLocked'] as bool?) ?? false,
        recordingActive: (json['recordingActive'] as bool?) ?? false,
        recordingConsentGiven:
            (json['recordingConsentGiven'] as bool?) ?? false,
        captionsEnabled: (json['captionsEnabled'] as bool?) ?? false,
        captionLanguage: (json['captionLanguage'] as String?) ?? 'en',
        translatedLanguage: json['translatedLanguage'] as String?,
        physicsLessonRefId: json['physicsLessonRefId'] as String?,
      );
}

class AvcMessage {
  final String id;
  final String channelId;
  final String senderId;
  final String senderName;
  final String body;
  final DateTime sentAt;
  final bool isEdited;
  final bool isDeleted;
  final bool pendingSync; // Offline queue marker (AVC-14)

  const AvcMessage({
    required this.id,
    required this.channelId,
    required this.senderId,
    required this.senderName,
    required this.body,
    required this.sentAt,
    this.isEdited = false,
    this.isDeleted = false,
    this.pendingSync = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'channelId': channelId,
        'senderId': senderId,
        'senderName': senderName,
        'body': body,
        'sentAt': sentAt.toIso8601String(),
        'isEdited': isEdited,
        'isDeleted': isDeleted,
        'pendingSync': pendingSync,
      };

  factory AvcMessage.fromJson(Map<String, dynamic> json) => AvcMessage(
        id: json['id'] as String,
        channelId: json['channelId'] as String,
        senderId: json['senderId'] as String,
        senderName: json['senderName'] as String,
        body: json['body'] as String,
        sentAt: DateTime.parse(json['sentAt'] as String),
        isEdited: (json['isEdited'] as bool?) ?? false,
        isDeleted: (json['isDeleted'] as bool?) ?? false,
        pendingSync: (json['pendingSync'] as bool?) ?? false,
      );
}

class AvcPoll {
  final String id;
  final String sessionId;
  final String question;
  final List<String> options;
  final Map<int, int> votes;
  final bool isAnonymous;
  final bool isOpen;

  const AvcPoll({
    required this.id,
    required this.sessionId,
    required this.question,
    required this.options,
    this.votes = const {},
    this.isAnonymous = true,
    this.isOpen = true,
  });
}

class AuditLogEntry {
  final String id;
  final DateTime timestamp;
  final String actorId;
  final String action;
  final String target;
  final bool stepUpVerified;

  const AuditLogEntry({
    required this.id,
    required this.timestamp,
    required this.actorId,
    required this.action,
    required this.target,
    this.stepUpVerified = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'actorId': actorId,
        'action': action,
        'target': target,
        'stepUpVerified': stepUpVerified,
      };

  factory AuditLogEntry.fromJson(Map<String, dynamic> json) => AuditLogEntry(
        id: json['id'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        actorId: json['actorId'] as String,
        action: json['action'] as String,
        target: json['target'] as String,
        stepUpVerified: (json['stepUpVerified'] as bool?) ?? false,
      );
}
>>>>>>> bd22804 (Add AVC core models, adapters, workspace state, and UI views)
