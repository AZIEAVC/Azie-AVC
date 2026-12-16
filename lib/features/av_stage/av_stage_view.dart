import 'package:flutter/material.dart';
import '../../core/persistence/workspace_store.dart';
import 'av_stage_models.dart';
import 'independent_av_transport.dart';

class AvStageView extends StatefulWidget {
  final String title;
  final WorkspaceStore? workspaceStore;
  final Map<String, dynamic>? initialState;
  final ValueChanged<Map<String, dynamic>>? onStateChanged;

  const AvStageView({
    super.key,
    this.title = 'AV Stage — Standalone Studio',
    this.workspaceStore,
    this.initialState,
    this.onStateChanged,
  });

  @override
  State<AvStageView> createState() => _AvStageViewState();
}

class _AvStageViewState extends State<AvStageView> {
  late AvStageState _stageState;
  late NativeTransportMode _transportMode;
  late bool _localRecordingEnabled;
  late bool _autoFallbackToAudioSync;
  late TextEditingController _relayController;

  @override
  void initState() {
    super.initState();
    final state = widget.initialState;
    _stageState = AvStageState.fromMap(state);

    final transportMap = state?['transport'] is Map
        ? Map<String, dynamic>.from(state!['transport'] as Map)
        : const <String, dynamic>{};

    final modeName = (transportMap['transportMode'] as String?) ??
        NativeTransportMode.localLanMesh.name;
    _transportMode = NativeTransportMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => NativeTransportMode.localLanMesh,
    );
    _localRecordingEnabled =
        (transportMap['localRecordingEnabled'] as bool?) ?? true;
    _autoFallbackToAudioSync =
        (transportMap['autoFallbackToAudioSync'] as bool?) ?? true;
    _relayController = TextEditingController(
      text: (transportMap['selfHostedEndpointUrl'] as String?) ?? '',
    );
  }

  @override
  void dispose() {
    _relayController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _currentModuleMap() {
    return {
      ..._stageState.toMap(),
      'transport': {
        'transportMode': _transportMode.name,
        'allowExternalPlatformBridges': false,
        'localRecordingEnabled': _localRecordingEnabled,
        'autoFallbackToAudioSync': _autoFallbackToAudioSync,
        'selfHostedEndpointUrl': _relayController.text.trim(),
      },
    };
  }

  Future<void> _persistState() async {
    final payload = _currentModuleMap();
    widget.onStateChanged?.call(payload);
    await widget.workspaceStore?.updateModuleState('av_stage', payload);
  }

  String _modeLabel(AvSessionMode mode) => switch (mode) {
        AvSessionMode.classroom => 'Classroom',
        AvSessionMode.managerialMeeting => 'Managerial',
        AvSessionMode.broadcastStudio => 'Broadcast',
        AvSessionMode.podcastSession => 'Podcast',
        AvSessionMode.filmProduction => 'Film Crew',
      };

  String _layoutLabel(StageCompositeLayout layout) => switch (layout) {
        StageCompositeLayout.sharedAuditorium => 'Shared Stage',
        StageCompositeLayout.splitStage => 'Split Stage',
        StageCompositeLayout.speakerSpotlight => 'Spotlight',
        StageCompositeLayout.productionDesk => 'Production Desk',
      };

  String _transportLabel(NativeTransportMode mode) => switch (mode) {
        NativeTransportMode.localLanMesh => 'Local LAN Mesh',
        NativeTransportMode.directPeerOrSelfHostedRelay => 'Direct / Self-Hosted',
        NativeTransportMode.lowBandwidthAudioAndSync => 'Low-BW Audio + Sync',
        NativeTransportMode.offlineLocalStage => 'Offline Local Stage',
      };

  void _toggleParticipantStage(int index) {
    final list = [..._stageState.participants];
    final target = list[index];
    final activeCount = list.where((p) => p.isOnStage).length;
    if (!target.isOnStage && activeCount >= _stageState.maxStageSlots) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Stage slot limit (${_stageState.maxStageSlots}) reached.',
          ),
        ),
      );
      return;
    }

    list[index] = target.copyWith(isOnStage: !target.isOnStage);
    setState(() => _stageState = AvStageState(
          mode: _stageState.mode,
          layout: _stageState.layout,
          maxStageSlots: _stageState.maxStageSlots,
          unifiedLightingMatch: _stageState.unifiedLightingMatch,
          liveCaptionsEnabled: _stageState.liveCaptionsEnabled,
          participants: list,
        ));
    _persistState();
  }

  void _toggleParticipantMute(int index) {
    final list = [..._stageState.participants];
    final target = list[index];
    list[index] = target.copyWith(isMuted: !target.isMuted);
    setState(() => _stageState = AvStageState(
          mode: _stageState.mode,
          layout: _stageState.layout,
          maxStageSlots: _stageState.maxStageSlots,
          unifiedLightingMatch: _stageState.unifiedLightingMatch,
          liveCaptionsEnabled: _stageState.liveCaptionsEnabled,
          participants: list,
        ));
    _persistState();
  }

  Future<void> _showAddParticipantDialog() async {
    final nameController = TextEditingController();
    final locationController = TextEditingController(text: 'Bahir Dar Lab');
    final roleController = TextEditingController(text: 'Student');

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Remote Node / Participant'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Participant / Feed Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: locationController,
              decoration: const InputDecoration(
                labelText: 'Location or Site',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: roleController,
              decoration: const InputDecoration(
                labelText: 'Role (e.g., Student, Co-Host, Producer)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final cleanName = nameController.text.trim();
              if (cleanName.isEmpty) return;
              final activeCount =
                  _stageState.participants.where((p) => p.isOnStage).length;
              final nextNode = ParticipantNode(
                id: 'node_${DateTime.now().microsecondsSinceEpoch}',
                name: cleanName,
                locationLabel: locationController.text.trim().isEmpty
                    ? 'Remote Node'
                    : locationController.text.trim(),
                roleLabel: roleController.text.trim().isEmpty
                    ? 'Participant'
                    : roleController.text.trim(),
                isOnStage: activeCount < _stageState.maxStageSlots,
              );
              setState(() {
                _stageState = AvStageState(
                  mode: _stageState.mode,
                  layout: _stageState.layout,
                  maxStageSlots: _stageState.maxStageSlots,
                  unifiedLightingMatch: _stageState.unifiedLightingMatch,
                  liveCaptionsEnabled: _stageState.liveCaptionsEnabled,
                  participants: [..._stageState.participants, nextNode],
                );
              });
              _persistState();
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    nameController.dispose();
    locationController.dispose();
    roleController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeParticipants =
        _stageState.participants.where((p) => p.isOnStage).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: 'Add Participant or Remote Feed',
            onPressed: _showAddParticipantDialog,
            icon: const Icon(Icons.person_add_alt_1),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.hub, color: theme.colorScheme.secondary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Standalone Transport (Independent of External Apps)',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final mode in NativeTransportMode.values)
                            ChoiceChip(
                              label: Text(_transportLabel(mode)),
                              selected: _transportMode == mode,
                              onSelected: (selected) {
                                if (!selected) return;
                                setState(() => _transportMode = mode);
                                _persistState();
                              },
                            ),
                        ],
                      ),
                      if (_transportMode ==
                          NativeTransportMode.directPeerOrSelfHostedRelay) ...[
                        const SizedBox(height: 10),
                        TextField(
                          controller: _relayController,
                          decoration: const InputDecoration(
                            labelText: 'Self-Hosted / Direct Node URL',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => _persistState(),
                        ),
                      ],
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Local Session Recording'),
                        value: _localRecordingEnabled,
                        onChanged: (v) {
                          setState(() => _localRecordingEnabled = v);
                          _persistState();
                        },
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Auto-Fallback to Audio + Sync'),
                        value: _autoFallbackToAudioSync,
                        onChanged: (v) {
                          setState(() => _autoFallbackToAudioSync = v);
                          _persistState();
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Session Mode & Stage Layout',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final mode in AvSessionMode.values)
                            ChoiceChip(
                              label: Text(_modeLabel(mode)),
                              selected: _stageState.mode == mode,
                              onSelected: (selected) {
                                if (!selected) return;
                                setState(() {
                                  _stageState = AvStageState(
                                    mode: mode,
                                    layout: _stageState.layout,
                                    maxStageSlots: _stageState.maxStageSlots,
                                    unifiedLightingMatch:
                                        _stageState.unifiedLightingMatch,
                                    liveCaptionsEnabled:
                                        _stageState.liveCaptionsEnabled,
                                    participants: _stageState.participants,
                                  );
                                });
                                _persistState();
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final layout in StageCompositeLayout.values)
                            ChoiceChip(
                              label: Text(_layoutLabel(layout)),
                              selected: _stageState.layout == layout,
                              onSelected: (selected) {
                                if (!selected) return;
                                setState(() {
                                  _stageState = AvStageState(
                                    mode: _stageState.mode,
                                    layout: layout,
                                    maxStageSlots: _stageState.maxStageSlots,
                                    unifiedLightingMatch:
                                        _stageState.unifiedLightingMatch,
                                    liveCaptionsEnabled:
                                        _stageState.liveCaptionsEnabled,
                                    participants: _stageState.participants,
                                  );
                                });
                                _persistState();
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final p in activeParticipants)
                            Chip(
                              avatar: Icon(
                                p.isMuted ? Icons.mic_off : Icons.mic,
                                size: 16,
                              ),
                              label: Text('${p.name} (${p.locationLabel})'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < _stageState.participants.length; i++)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Icon(
                        _stageState.participants[i].isOnStage
                            ? Icons.videocam
                            : Icons.groups_outlined,
                      ),
                    ),
                    title: Text(_stageState.participants[i].name),
                    subtitle: Text(
                      '${_stageState.participants[i].roleLabel} · ${_stageState.participants[i].locationLabel}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            _stageState.participants[i].isMuted
                                ? Icons.mic_off
                                : Icons.mic,
                          ),
                          onPressed: () => _toggleParticipantMute(i),
                        ),
                        TextButton(
                          onPressed: () => _toggleParticipantStage(i),
                          child: Text(
                            _stageState.participants[i].isOnStage
                                ? 'On Stage'
                                : 'Bring Up',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
