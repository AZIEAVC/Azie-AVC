import 'package:flutter/material.dart';
import '../core/avc_models.dart';
import '../state/avc_workspace_controller.dart';

class AvcHubView extends StatefulWidget {
  final AvcWorkspaceController controller;
  final String workspaceJsonPath;

  const AvcHubView({
    super.key,
    required this.controller,
    this.workspaceJsonPath = 'workspace.json',
  });

  @override
  State<AvcHubView> createState() => _AvcHubViewState();
}

class _AvcHubViewState extends State<AvcHubView> {
  final TextEditingController _sessionTitleCtrl = TextEditingController();
  final TextEditingController _messageCtrl = TextEditingController();
  final TextEditingController _pollQuestionCtrl = TextEditingController();
  final TextEditingController _pollOptionsCtrl =
      TextEditingController(text: 'Yes, No');
  SessionType _selectedType = SessionType.classroom;
  bool _consentChecked = false;
  String? _statusBanner;

  @override
  void dispose() {
    _sessionTitleCtrl.dispose();
    _messageCtrl.dispose();
    _pollQuestionCtrl.dispose();
    _pollOptionsCtrl.dispose();
    super.dispose();
  }

  void _showStatus(String msg) {
    setState(() => _statusBanner = msg);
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
            if (_statusBanner != null)
              Card(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Expanded(child: Text(_statusBanner!)),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _statusBanner = null),
                      ),
                    ],
                  ),
                ),
              ),
            _buildUserAndNetworkCard(c),
            const SizedBox(height: 12),
            _buildSessionCreatorCard(c),
            const SizedBox(height: 12),
            _buildSessionsListCard(c),
            const SizedBox(height: 12),
            _buildPollsCard(c),
            const SizedBox(height: 12),
            _buildChatCard(c),
            const SizedBox(height: 12),
            _buildAuditAndSnapshotCard(c),
          ],
        );
      },
    );
  }

  Widget _buildUserAndNetworkCard(AvcWorkspaceController c) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${c.currentUser.displayName} (${c.currentUser.role.name})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                DropdownButton<PresenceState>(
                  value: c.currentUser.presence,
                  onChanged: (v) {
                    if (v != null) c.updatePresence(v);
                  },
                  items: PresenceState.values
                      .map((p) => DropdownMenuItem(
                            value: p,
                            child: Text('Presence: ${p.name}'),
                          ))
                      .toList(),
                ),
                DropdownButton<NetworkProfile>(
                  value: c.networkProfile,
                  onChanged: (v) {
                    if (v != null) c.setNetworkProfile(v);
                  },
                  items: NetworkProfile.values
                      .map((n) => DropdownMenuItem(
                            value: n,
                            child: Text('Mode: ${n.name}'),
                          ))
                      .toList(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionCreatorCard(AvcWorkspaceController c) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Create Session', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
              controller: _sessionTitleCtrl,
              decoration: const InputDecoration(
                labelText: 'Session title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButton<SessionType>(
                    value: _selectedType,
                    isExpanded: true,
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedType = v);
                    },
                    items: SessionType.values
                        .map((t) => DropdownMenuItem(
                              value: t,
                              child: Text(t.name),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    c.createSession(
                      title: _sessionTitleCtrl.text,
                      type: _selectedType,
                    );
                    _sessionTitleCtrl.clear();
                    _showStatus('Session created.');
                  },
                  child: const Text('Create'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionsListCard(AvcWorkspaceController c) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Active & Scheduled Sessions (${c.sessions.length})',
                style: Theme.of(context).textTheme.titleMedium),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Confirm participant recording notice & consent (AVC-10)',
              ),
              value: _consentChecked,
              onChanged: (v) => setState(() => _consentChecked = v ?? false),
            ),
            if (c.sessions.isEmpty)
              const Text('No sessions yet. Create one above.'),
            ...c.sessions.map(
              (s) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${s.title} [${s.type.name}]'),
                subtitle: Text(
                  'Recording: ${s.recordingActive ? "ON" : "OFF"} | Captions: ${s.captionsEnabled ? "ON (${s.captionLanguage})" : "OFF"}',
                ),
                trailing: Wrap(
                  spacing: 4,
                  children: [
                    IconButton(
                      tooltip: 'Toggle Recording',
                      icon: Icon(
                        s.recordingActive
                            ? Icons.stop_circle
                            : Icons.fiber_manual_record,
                      ),
                      onPressed: () {
                        final ok = c.toggleRecording(
                          s.id,
                          consentConfirmed: _consentChecked,
                        );
                        if (!ok) {
                          _showStatus(
                            'Recording blocked: confirm participant notice/consent first.',
                          );
                        }
                      },
                    ),
                    IconButton(
                      tooltip: 'Toggle Captions',
                      icon: Icon(
                        s.captionsEnabled
                            ? Icons.closed_caption
                            : Icons.closed_caption_disabled,
                      ),
                      onPressed: () => c.toggleCaptions(s.id),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPollsCard(AvcWorkspaceController c) {
    final targetSessionId =
        c.sessions.isNotEmpty ? c.sessions.first.id : 'general-session';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Session Polls (AVC-12)',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
              controller: _pollQuestionCtrl,
              decoration: const InputDecoration(
                labelText: 'Poll question',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _pollOptionsCtrl,
              decoration: const InputDecoration(
                labelText: 'Options (comma-separated)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                c.createPoll(
                  targetSessionId,
                  _pollQuestionCtrl.text,
                  _pollOptionsCtrl.text.split(','),
                );
                _pollQuestionCtrl.clear();
              },
              child: const Text('Start Poll'),
            ),
            ...c.polls.map(
              (poll) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  Text(poll.question,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  ...List.generate(poll.options.length, (i) {
                    final count = poll.votes[i] ?? 0;
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${poll.options[i]} ($count votes)'),
                      trailing: ElevatedButton(
                        onPressed: () => c.votePoll(poll.id, i),
                        child: const Text('Vote'),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatCard(AvcWorkspaceController c) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Workspace Chat (AVC-04 / AVC-14)',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Type message',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    c.sendMessage('main-channel', _messageCtrl.text);
                    _messageCtrl.clear();
                  },
                  child: const Text('Send'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...c.messages.reversed.take(10).map(
                  (m) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('${m.senderName}: ${m.body}'),
                    subtitle: Text(
                      m.pendingSync ? 'Queued for sync (offline mode)' : 'Synced',
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuditAndSnapshotCard(AvcWorkspaceController c) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Audit Log (${c.auditLog.length})',
                    style: Theme.of(context).textTheme.titleMedium),
                OutlinedButton(
                  onPressed: () async {
                    final saved =
                        await c.writeWorkspaceFile(widget.workspaceJsonPath);
                    _showStatus('Saved snapshot to $saved');
                  },
                  child: const Text('Save workspace.json'),
                ),
              ],
            ),
            ...c.auditLog.take(8).map(
                  (a) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('${a.action} -> ${a.target}'),
                    subtitle: Text('By ${a.actorId} at ${a.timestamp.toIso8601String()}'),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
