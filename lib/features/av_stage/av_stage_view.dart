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
  final List<Map<String, dynamic>> _stagedItems = [];
  Map<String, dynamic>? _activeStageItem;

  void _hydrateStagedItemsFromInitial() {
    _stagedItems.clear();
    _activeStageItem = null;
    final init = widget.initialState;
    if (init == null) return;
    final rawList = init['stagedItems'];
    if (rawList is List) {
      for (final raw in rawList) {
        if (raw is Map) {
          _stagedItems.add(Map<String, dynamic>.from(raw));
        }
      }
    }
    final rawActive = init['activeStageItem'];
    if (rawActive is Map) {
      _activeStageItem = Map<String, dynamic>.from(rawActive);
    } else if (_stagedItems.isNotEmpty) {
      _activeStageItem = Map<String, dynamic>.from(_stagedItems.last);
    }
  }

  late AvStageState _stageState;
  late NativeTransportMode _transportMode;
  late bool _localRecordingEnabled;
  late bool _autoFallbackToAudioSync;
  late TextEditingController _relayController;

  @override
  void initState() {
    super.initState();
    _hydrateStagedItemsFromInitial();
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
      'stagedItems': _stagedItems.map((e) => Map<String, dynamic>.from(e)).toList(),
      'activeStageItem': _activeStageItem == null
          ? null
          : Map<String, dynamic>.from(_activeStageItem!),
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
    final activeItem = _activeStageItem ??
                    (_stagedItems.isNotEmpty ? _stagedItems.last : null);
                final payloadMap = activeItem?['payload'] is Map
                    ? Map<String, dynamic>.from(activeItem!['payload'] as Map)
                    : null;
                Card(
                  elevation: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'On-Stage Content (${_stagedItems.length})',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (_stagedItems.isNotEmpty)
                              TextButton.icon(
                                onPressed: () {
                                  setState(() {
                                    _stagedItems.clear();
                                    _activeStageItem = null;
                                  });
                                  _persistState();
                                },
                                icon: const Icon(Icons.clear_all, size: 18),
                                label: const Text('Clear'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (activeItem == null)
                          const Text(
                            'No slide or simulation snapshot staged yet. Use the top bar in Workspace to send content here.',
                          )
                        else ...[
                          Row(
                            children: [
                              Chip(
                                label: Text(
                                  ((activeItem['type'] as String?) ?? 'item').toUpperCase(),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  (activeItem['title'] as String?) ?? 'Staged Item',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (((activeItem['summary'] as String?) ?? '').trim().isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text((activeItem['summary'] as String).trim()),
                          ],
                          if (payloadMap != null && payloadMap.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                payloadMap.entries
                                    .map((e) => '${e.key}: ${e.value}')
                                    .join(' · '),
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                          if (_stagedItems.length > 1) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                for (final staged in _stagedItems)
                                  ChoiceChip(
                                    label: Text(
                                      (staged['title'] as String?) ?? 'Item',
                                    ),
                                    selected: staged['id'] != null &&
                                        staged['id'] == activeItem['id'],
                                    onSelected: (selected) {
                                      if (!selected) return;
                                      setState(() {
                                        _activeStageItem =
                                            Map<String, dynamic>.from(staged);
                                      });
                                      _persistState();
                                    },
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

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
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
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
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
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
