import 'package:flutter/material.dart';
import '../core/avc_models.dart';
import '../state/avc_workspace_controller.dart';

class AvcGovernanceAndBridgeView extends StatefulWidget {
  final AvcWorkspaceController controller;

  const AvcGovernanceAndBridgeView({
    super.key,
    required this.controller,
  });

  @override
  State<AvcGovernanceAndBridgeView> createState() =>
      _AvcGovernanceAndBridgeViewState();
}

class _AvcGovernanceAndBridgeViewState
    extends State<AvcGovernanceAndBridgeView> {
  final TextEditingController _lessonRefCtrl = TextEditingController();
  final TextEditingController _lessonTitleCtrl = TextEditingController();
  bool _stepUpConfirmed = false;
  String? _notice;

  @override
  void dispose() {
    _lessonRefCtrl.dispose();
    _lessonTitleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            if (_notice != null)
              Card(
                color: Theme.of(context).colorScheme.tertiaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Expanded(child: Text(_notice!)),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _notice = null),
                      ),
                    ],
                  ),
                ),
              ),
            _buildOwnerGuardCard(c),
            const SizedBox(height: 12),
            _buildPhysicsBridgeCard(c),
            const SizedBox(height: 12),
            _buildDiagnosticsCard(c),
          ],
        );
      },
    );
  }

  Widget _buildOwnerGuardCard(AvcWorkspaceController c) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Owner & Security Controls (AVC-02 / AVC-17)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Active Role: ${c.currentUser.role.name} | Privileged: ${c.currentUser.isPrivileged}',
            ),
            const Text(
              'Boundaries: Azie AVC and Physics by Azanaw remain separate products with no direct database sharing.',
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Confirm step-up verification for sensitive policy/admin actions',
              ),
              value: _stepUpConfirmed,
              onChanged: (v) => setState(() => _stepUpConfirmed = v ?? false),
            ),
            ElevatedButton(
              onPressed: () {
                if (!c.currentUser.isPrivileged || !_stepUpConfirmed) {
                  setState(() {
                    _notice =
                        'Requires privileged role and step-up verification confirmation.';
                  });
                  return;
                }
                c.updatePresence(
                  c.currentUser.presence,
                  shareLastSeen: !c.currentUser.shareLastSeen,
                );
                setState(() {
                  _notice =
                      'Updated last-seen privacy flag with step-up verification logged.';
                });
              },
              child: const Text('Toggle Last-Seen Privacy (Step-Up)'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhysicsBridgeCard(AvcWorkspaceController c) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Scoped Physics Lesson Launch (INT-01 Candidate)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            const Text(
              'Creates an AVC classroom session linked only by a lesson reference ID—no learner records or shared DB.',
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _lessonRefCtrl,
              decoration: const InputDecoration(
                labelText: 'Physics lesson ref ID (e.g. phys-g11-kinematics-01)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _lessonTitleCtrl,
              decoration: const InputDecoration(
                labelText: 'Session title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                final ref = _lessonRefCtrl.text.trim();
                final title = _lessonTitleCtrl.text.trim().isEmpty
                    ? (ref.isEmpty ? 'Physics Live Session' : 'Lesson: $ref')
                    : _lessonTitleCtrl.text.trim();
                c.createSession(
                  title: title,
                  type: SessionType.classroom,
                  physicsLessonRefId: ref.isEmpty ? null : ref,
                );
                _lessonRefCtrl.clear();
                _lessonTitleCtrl.clear();
                setState(() {
                  _notice = 'Created classroom session with scoped reference.';
                });
              },
              child: const Text('Create Linked Classroom'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiagnosticsCard(AvcWorkspaceController c) {
    final redactedSummary = {
      'networkProfile': c.networkProfile.name,
      'sessionsCount': c.sessions.length,
      'queuedMessagesCount': c.messages.where((m) => m.pendingSync).length,
      'auditEventsCount': c.auditLog.length,
      'messageBodiesIncluded': false,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Redacted Diagnostics Summary (AVC-19)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            SelectableText(redactedSummary.toString()),
          ],
        ),
      ),
    );
  }
}
