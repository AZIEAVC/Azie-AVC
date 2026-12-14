import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/branding/azie_avc_brand.dart';
import '../../core/governance/avc_governance_and_bandwidth_models.dart';
import '../../core/persistence/workspace_store.dart';
import '../interactive_canvas/interactive_canvas_view.dart';
import '../simulation_lab/simulation_lab_view.dart';
import '../slide_deck/slide_deck_view.dart';
import '../text_to_pages/text_to_pages_view.dart';

class WorkspaceHomeScreen extends StatefulWidget {
  final WorkspaceStore? workspaceStore;
  final bool isDarkTheme;
  final VoidCallback? onToggleTheme;

  const WorkspaceHomeScreen({
    super.key,
    this.workspaceStore,
    this.isDarkTheme = false,
    this.onToggleTheme,
  });

  @override
  State<WorkspaceHomeScreen> createState() => _WorkspaceHomeScreenState();
}

class _WorkspaceHomeScreenState extends State<WorkspaceHomeScreen> {
  static const List<String> _moduleKeys = [
    'simulation_lab',
    'text_to_pages',
    'slide_deck',
    'interactive_canvas',
  ];

  late final WorkspaceStore _store;
  Map<String, dynamic>? _workspaceData;
  BandwidthAndDomainPolicy _governancePolicy = const BandwidthAndDomainPolicy();
  int _selectedIndex = 0;
  bool _isLoading = true;
  late bool _isDarkMode;
  int _workspaceRevision = 0;
  int _pagesRevision = 0;
  int _deckRevision = 0;

  @override
  void initState() {
    super.initState();
    _store = widget.workspaceStore ?? WorkspaceStore();
    _isDarkMode = widget.isDarkTheme;
    _loadInitialWorkspace();
  }

  @override
  void didUpdateWidget(covariant WorkspaceHomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isDarkTheme != widget.isDarkTheme) {
      _isDarkMode = widget.isDarkTheme;
    }
  }

  Future<void> _loadInitialWorkspace() async {
    final loaded = await _store.loadWorkspace();
    final activeKey = (loaded['activeModule'] as String?) ?? 'simulation_lab';
    final idx = _moduleKeys.indexOf(activeKey);
    final savedDark = (loaded['useDarkTheme'] as bool?) ?? _isDarkMode;
    final loadedPolicy = loaded['governance'] is Map
        ? BandwidthAndDomainPolicy.fromMap(loaded['governance'] as Map)
        : const BandwidthAndDomainPolicy();

    if (savedDark != _isDarkMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onToggleTheme?.call();
      });
    }

    if (!mounted) return;
    setState(() {
      _workspaceData = loaded;
      _governancePolicy = loadedPolicy;
      _selectedIndex = idx >= 0 ? idx : 0;
      _isDarkMode = savedDark;
      _isLoading = false;
    });
  }

  Future<void> _saveGovernancePolicy(BandwidthAndDomainPolicy next) async {
    setState(() => _governancePolicy = next);
    final current = await _store.loadWorkspace();
    current['governance'] = next.toMap();
    await _store.saveWorkspace(current);
    if (mounted) {
      setState(() => _workspaceData = current);
    }
  }

  Future<void> _handleThemeTogglePressed() async {
    final nextDark = !_isDarkMode;
    setState(() => _isDarkMode = nextDark);
    widget.onToggleTheme?.call();

    final current = await _store.loadWorkspace();
    current['useDarkTheme'] = nextDark;
    await _store.saveWorkspace(current);
    if (mounted) {
      setState(() => _workspaceData = current);
    }
  }

  Map<String, dynamic> _moduleState(String key) {
    final modules = _workspaceData?['modules'];
    if (modules is Map && modules[key] is Map) {
      return Map<String, dynamic>.from(modules[key] as Map);
    }
    return <String, dynamic>{};
  }

  Future<void> _onTabSelected(int index) async {
    if (index < 0 || index >= _moduleKeys.length) return;
    final key = _moduleKeys[index];
    setState(() => _selectedIndex = index);

    final current = await _store.loadWorkspace();
    current['activeModule'] = key;
    await _store.saveWorkspace(current);
    if (mounted) {
      setState(() => _workspaceData = current);
    }
  }

  Future<void> _handleModuleStateChanged(
    String key,
    Map<String, dynamic> state,
  ) async {
    if (_workspaceData != null) {
      final modules = Map<String, dynamic>.from(
        (_workspaceData!['modules'] as Map?)?.cast<String, dynamic>() ??
            <String, dynamic>{},
      );
      modules[key] = {
        ...(modules[key] is Map
            ? Map<String, dynamic>.from(modules[key] as Map)
            : <String, dynamic>{}),
        ...state,
      };
      _workspaceData!['modules'] = modules;
    }
    await _store.updateModuleState(key, state);
  }

  String _bandwidthLabel(BandwidthRangeTier tier) => switch (tier) {
        BandwidthRangeTier.ultraLowMetered => 'Ultra-Low (<150 kbps)',
        BandwidthRangeTier.standardHybrid => 'Standard Hybrid (900 kbps)',
        BandwidthRangeTier.lanOrHighSpeedStudio => 'LAN / Studio (4.5 Mbps)',
      };

  String _scopeLabel(SessionScope scope) => switch (scope) {
        SessionScope.localDeviceOnly => 'Local Device',
        SessionScope.schoolLanSubroom => 'School LAN Subroom',
        SessionScope.regionalHub => 'Regional Hub',
        SessionScope.globalBroadcast => 'Global Broadcast',
      };

  String _domainLabel(FieldDomainPreset preset) => switch (preset) {
        FieldDomainPreset.stemEducation => 'STEM & Boarding School',
        FieldDomainPreset.broadcastAndPodcast => 'Broadcast & Podcast',
        FieldDomainPreset.filmProduction => 'Film Production',
        FieldDomainPreset.managerialCouncil => 'Managerial Council',
        FieldDomainPreset.remoteSensorResearch => 'Remote Sensor Lab',
      };

  String _buildWorkspaceSummary(Map<String, dynamic> latest) {
    final modules = latest['modules'] is Map
        ? Map<String, dynamic>.from(latest['modules'] as


mkdir -p lib/features/av_stage && cat << 'EOF' > lib/features/av_stage/av_stage_view.dart
import 'package:flutter/material.dart';
import '../../core/persistence/workspace_store.dart';
import 'av_stage_models.dart';
import 'independent_av_transport.dart';

class AvStageView extends StatefulWidget {
  final String title;
  final WorkspaceStore? workspaceStore;
  final Map<String, dynamic>? initialState;
  final ValueChanged>? onStateChanged;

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
            'Stage slot limit (${_stageState.maxStageSlots}) reached. Remove a speaker first.',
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
                              'Standalone Transport (Zero External Meeting Apps)',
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
                            labelText: 'Self-Hosted / Direct Node URL (Optional)',
                            hintText: 'wss://lan-or-school-node.local/avc',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => _persistState(),
                        ),
                      ],
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Local Session Recording'),
                        subtitle: const Text(
                          'Keep session cues & snapshots locally on device/LAN',
                        ),
                        value: _localRecordingEnabled,
                        onChanged: (v) {
                          setState(() => _localRecordingEnabled = v);
                          _persistState();
                        },
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Auto-Fallback to Audio + Sync'),
                        subtitle: const Text(
                          'Protects participation when network bandwidth drops',
                        ),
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
                        'Session Mode & Spatial Stage Layout',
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
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Composite Preview · ${_modeLabel(_stageState.mode)} ·${_layoutLabel(_stageState.layout)}',
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Active on stage: ${activeParticipants.length}/${_stageState.maxStageSlots} · '
                              'Transport: ${_transportLabel(_transportMode)} · '
                              'Matched Lighting: ${_stageState.unifiedLightingMatch ? "ON" : "OFF"}',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(

mkdir -p lib/features/workspace && cat << 'EOF' > lib/features/workspace/workspace_home_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/branding/azie_avc_brand.dart';
import '../../core/governance/avc_governance_and_bandwidth_models.dart';
import '../../core/persistence/workspace_store.dart';
import '../av_stage/av_stage_view.dart';
import '../interactive_canvas/interactive_canvas_view.dart';
import '../simulation_lab/simulation_lab_view.dart';
import '../slide_deck/slide_deck_view.dart';
import '../text_to_pages/text_to_pages_view.dart';

class WorkspaceHomeScreen extends StatefulWidget {
  final WorkspaceStore? workspaceStore;
  final bool isDarkTheme;
  final VoidCallback? onToggleTheme;

  const WorkspaceHomeScreen({
    super.key,
    this.workspaceStore,
    this.isDarkTheme = false,
    this.onToggleTheme,
  });

  @override
  State<WorkspaceHomeScreen> createState() => _WorkspaceHomeScreenState();
}

class _WorkspaceHomeScreenState extends State<WorkspaceHomeScreen> {
  static const List<String> _moduleKeys = [
    'simulation_lab',
    'text_to_pages',
    'slide_deck',
    'interactive_canvas',
    'av_stage',
  ];

  late final WorkspaceStore _store;
  Map<String, dynamic>? _workspaceData;
  BandwidthAndDomainPolicy _governancePolicy = const BandwidthAndDomainPolicy();
  int _selectedIndex = 0;
  bool _isLoading = true;
  late bool _isDarkMode;
  int _workspaceRevision = 0;
  int _pagesRevision = 0;
  int _deckRevision = 0;

  @override
  void initState() {
    super.initState();
    _store = widget.workspaceStore ?? WorkspaceStore();
    _isDarkMode = widget.isDarkTheme;
    _loadInitialWorkspace();
  }

  @override
  void didUpdateWidget(covariant WorkspaceHomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isDarkTheme != widget.isDarkTheme) {
      _isDarkMode = widget.isDarkTheme;
    }
  }

  Future<void> _loadInitialWorkspace() async {
    final loaded = await _store.loadWorkspace();
    final activeKey = (loaded['activeModule'] as String?) ?? 'simulation_lab';
    final idx = _moduleKeys.indexOf(activeKey);
    final savedDark = (loaded['useDarkTheme'] as bool?) ?? _isDarkMode;
    final loadedPolicy = loaded['governance'] is Map
        ? BandwidthAndDomainPolicy.fromMap(loaded['governance'] as Map)
        : const BandwidthAndDomainPolicy();

    if (savedDark != _isDarkMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onToggleTheme?.call();
      });
    }

    if (!mounted) return;
    setState(() {
      _workspaceData = loaded;
      _governancePolicy = loadedPolicy;
      _selectedIndex = idx >= 0 ? idx : 0;
      _isDarkMode = savedDark;
      _isLoading = false;
    });
  }

  Future<void> _saveGovernancePolicy(BandwidthAndDomainPolicy next) async {
    setState(() => _governancePolicy = next);
    final current = await _store.loadWorkspace();
    current['governance'] = next.toMap();
    await _store.saveWorkspace(current);
    if (mounted) {
      setState(() => _workspaceData = current);
    }
  }

  Future<void> _handleThemeTogglePressed() async {
    final nextDark = !_isDarkMode;
    setState(() => _isDarkMode = nextDark);
    widget.onToggleTheme?.call();

    final current = await _store.loadWorkspace();
    current['useDarkTheme'] = nextDark;
    await _store.saveWorkspace(current);
    if (mounted) {
      setState(() => _workspaceData = current);
    }
  }

  Map<String, dynamic> _moduleState(String key) {
    final modules = _workspaceData?['modules'];
    if (modules is Map && modules[key] is Map) {
      return Map<String, dynamic>.from(modules[key] as Map);
    }
    return <String, dynamic>{};
  }

  Future<void> _onTabSelected(int index) async {
    if (index < 0 || index >= _moduleKeys.length) return;
    final key = _moduleKeys[index];
    setState(() => _selectedIndex = index);

    final current = await _store.loadWorkspace();
    current['activeModule'] = key;
    await _store.saveWorkspace(current);
    if (mounted) {
      setState(() => _workspaceData = current);
    }
  }

  Future<void> _handleModuleStateChanged(
    String key,
    Map<String, dynamic> state,
  ) async {
    if (_workspaceData != null) {
      final modules = Map<String, dynamic>.from(
        (_workspaceData!['modules'] as Map?)?.cast<String, dynamic>() ??
            <String, dynamic>{},
      );
      modules[key] = {
        ...(modules[key] is Map
            ? Map<String, dynamic>.from(modules[key] as Map)
            : <String, dynamic>{}),
        ...state,
      };
      _workspaceData!['modules'] = modules;
    }
    await _store.updateModuleState(key, state);
  }

  String _bandwidthLabel(BandwidthRangeTier tier) => switch (tier) {
        BandwidthRangeTier.ultraLowMetered => 'Ultra-Low (<150 kbps)',
        BandwidthRangeTier.standardHybrid => 'Standard Hybrid (900 kbps)',
        BandwidthRangeTier.lanOrHighSpeedStudio => 'LAN / Studio (4.5 Mbps)',
      };

  String _scopeLabel(SessionScope scope) => switch (scope) {
        SessionScope.localDeviceOnly => 'Local Device',
        SessionScope.schoolLanSubroom => 'School LAN Subroom',
        SessionScope.regionalHub => 'Regional Hub',
        SessionScope.globalBroadcast => 'Global Broadcast',
      };

  String _domainLabel(FieldDomainPreset preset) => switch (preset) {
        FieldDomainPreset.stemEducation => 'STEM & Boarding School',
        FieldDomainPreset.broadcastAndPodcast => 'Broadcast & Podcast',
        FieldDomainPreset.filmProduction => 'Film Production',
        FieldDomainPreset.managerialCouncil => 'Managerial Council',
        FieldDomainPreset.remoteSensorResearch => 'Remote Sensor Lab',
      };

  String _buildWorkspaceSummary(Map<String, dynamic> latest) {
    final modules = latest['modules'] is Map
        ? Map<String, dynamic>.from(latest['modules'] as Map)
        : <String, dynamic>{};

    final sim = modules['simulation_lab'] is Map
        ? Map<String, dynamic>.from(modules['simulation_lab'] as Map)
        : <String, dynamic>{};
    final deck = modules['slide_deck'] is Map
        ? Map<String, dynamic>.from(modules['slide_deck'] as Map)
        : <String, dynamic>{};
    final canvas = modules['interactive_canvas'] is Map
        ? Map<String, dynamic>.from(modules['interactive_canvas'] as Map)
        : <String, dynamic>{};
    final stage = modules['av_stage'] is Map
        ? Map<String, dynamic>.from(modules['av_stage'] as Map)
        : <String, dynamic>{};

    final presetId = (sim['presetId'] as String?) ?? 'steady_harmonic';
    final amp = ((sim['amplitude'] as num?)?.toDouble() ?? 22.0).toStringAsFixed(1);
    final freq = ((sim['frequency'] as num?)?.toDouble() ?? 1.5).toStringAsFixed(2);
    final damp = ((sim['damping'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2);
    final scrubPct =
        (((sim['scrubFraction'] as num?)?.toDouble() ?? 1.0) * 100).round();

    final slidesList = deck['slides'] is List ? (deck['slides'] as List) : const [];
    final currentSlide = ((deck['currentSlide'] as num?)?.toInt() ?? 0) + 1;

    final strokesList =
        canvas['strokes'] is List ? (canvas['strokes'] as List) : const [];
    final canvasTool = (canvas['toolMode'] as String?) ?? 'pen';

    final stageMode = (stage['mode'] as String?) ?? 'classroom';
    final stageLayout = (stage['layout'] as String?) ?? 'sharedAuditorium';

    final timestamp = DateTime.now().toIso8601String();

    return [
      'Azie AVC Workspace Summary ($timestamp)',
      'Domain: ${_domainLabel(_governancePolicy.domainPreset)} | Scope: ${_scopeLabel(_governancePolicy.scope)}',
      'Bandwidth Budget: ${_governancePolicy.recommendedKbpsBudget} kbps (Max ${_governancePolicy.maxImageResolutionPx}px)',
      'Mini-Admins Configured: ${_governancePolicy.miniAdmins.length}',
      '',
      '1. Simulation Lab',
      '- Scenario: $presetId',
      '- Amplitude: $amp | Frequency: $freq Hz | Damping: $damp | Scrub: $scrubPct%',
      '',
      '2. Slide Deck',
      '- Total Slides: ${slidesList.length} (Active Slide: $currentSlide)',
      '',
      '3. Interactive Canvas',
      '- Recorded Strokes: ${strokesList.length} (Active Tool: $canvasTool)',
      '',
      '4. Standalone AV Stage',
      '- Mode: $stageMode | Layout: $stageLayout',
    ].join('\n');
  }

  Future<void> _sendSummaryToTextToPages() async {
    final latest = await _store.loadWorkspace();
    final summary = _buildWorkspaceSummary(latest);

    final pagesState = latest['modules'] is Map &&
            (latest['modules'] as Map)['text_to_pages'] is Map
        ? Map<String, dynamic>.from(
            (latest['modules'] as Map)['text_to_pages'] as Map,
          )
        : <String, dynamic>{};

    final existingText = ((pagesState['sourceText'] as String?) ?? '').trim();
    final mergedText =
        existingText.isEmpty ? summary : '$existingText\n\n---\n\n$summary';

    final updatedPagesState = {
      ...pagesState,
      'sourceText': mergedText,
      'currentPage': 0,
      'activeModule': 'text_to_pages',
    };

    await _store.updateModuleState('text_to_pages', updatedPagesState);
    final refreshed = await _store.loadWorkspace();
    refreshed['activeModule'] = 'text_to_pages';
    await _store.saveWorkspace(refreshed);

    if (!mounted) return;
    setState(() {
      _workspaceData = refreshed;
      _pagesRevision += 1;
      _selectedIndex = 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Workspace summary sent to Text to Pages'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _sendPageToSlideDeck(String pageText) async {
    final clean = pageText.trim();
    if (clean.isEmpty) return;

    final deckState = _moduleState('slide_deck');
    final existingSlides = >[];
    if (deckState['slides'] is List) {
      for (final item in (deckState['slides'] as List)) {
        if (item is Map) {
          existingSlides.add(Map<String, dynamic>.from(item));
        }
      }
    }

    final slideNumber = existingSlides.length + 1;
    final firstLine = clean.split('\n').first.trim();
    final derivedTitle = firstLine.isEmpty
        ? 'Imported Page $slideNumber'
        : (firstLine.length > 48
            ? '${firstLine.substring(0, 48)}...'
            : firstLine);

    existingSlides.add({
      'id': 'slide_${DateTime.now().microsecondsSinceEpoch}',
      'title': derivedTitle,
      'body': clean,
    });

    final updatedDeckState = {
      ...deckState,
      'slides': existingSlides,
      'currentSlide': existingSlides.length - 1,
    };

    await _store.updateModuleState('slide_deck', updatedDeckState);
    final refreshed = await _store.loadWorkspace();

    if (!mounted) return;
    setState(() {
      _workspaceData = refreshed;
      _deckRevision += 1;
      _selectedIndex = 2;
    });
  }

  Future<void> _showAddMiniAdminDialog(
    BandwidthAndDomainPolicy currentPolicy,
    ValueChanged<BandwidthAndDomainPolicy> onPolicyUpdated,
  ) async {
    final nameController = TextEditingController();
    SessionScope selectedScope = currentPolicy.scope;
    bool canManageFloor = true;
    bool canSwitchScenes = true;
    bool canApproveExports = false;
    bool canConfigBandwidth = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Scoped Mini-Admin'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Mini-Admin Name or Role',
                        hintText: 'e.g., Grade 11 Physics Lead',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<SessionScope>(
                      value: selectedScope,
                      decoration: const InputDecoration(
                        labelText: 'Allowed Scope',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final scope in SessionScope.values)
                          DropdownMenuItem(
                            value: scope,
                            child: Text(_scopeLabel(scope)),
                          ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedScope = val);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Manage Stage Floor & Muting'),
                      value: canManageFloor,
                      onChanged: (v) =>
                          setDialogState(() => canManageFloor = v ?? false),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Switch Scenes & Lab Presets'),
                      value: canSwitchScenes,
                      onChanged: (v) =>
                          setDialogState(() => canSwitchScenes = v ?? false),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Approve Content & Exports'),
                      value: canApproveExports,
                      onChanged: (v) =>
                          setDialogState(() => canApproveExports = v ?? false),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Configure Sensors & Bandwidth'),
                      value: canConfigBandwidth,
                      onChanged: (v) =>
                          setDialogState(() => canConfigBandwidth = v ?? false),
                    ),
                  ],
                ),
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
                    final grant = MiniAdminPermissionGrant(
                      adminId: 'madmin_${DateTime.now().microsecondsSinceEpoch}',
                      displayName: cleanName,
                      allowedScope: selectedScope,
                      canManageStageFloor: canManageFloor,
                      canSwitchScenesOrPresets: canSwitchScenes,
                      canApproveContentAndExports: canApproveExports,
                      canConfigureSensorsAndBandwidth: canConfigBandwidth,
                    );
                    onPolicyUpdated(
                      currentPolicy.copyWith(
                        miniAdmins: [...currentPolicy.miniAdmins, grant],
                      ),
                    );
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Grant Access'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
  }

  Future<void> _showGovernanceAndBandwidthSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        BandwidthAndDomainPolicy working = _governancePolicy;
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final theme = Theme.of(context);

            Future<void> applyPolicy(BandwidthAndDomainPolicy updated) async {
              setSheetState(() => working = updated);
              await _saveGovernancePolicy(updated);
            }

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.85,
              maxChildSize: 0.95,
              minChildSize: 0.5,
              builder: (_, scrollController) {
                return ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.admin_panel_settings,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Governance, Bandwidth & Domain',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Budget: ${working.recommendedKbpsBudget} kbps · '
                      'Max Res: ${working.maxImageResolutionPx}px · '
                      'Effective FPS: ${working.effectiveFrameRate}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '1. Field & Area Preset',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final preset in FieldDomainPreset.values)
                          ChoiceChip(
                            label: Text(_domainLabel(preset)),
                            selected: working.domainPreset == preset,
                            onSelected: (selected) {
                              if (selected) {
                                applyPolicy(
                                  working.copyWith(domainPreset: preset),
                                );
                              }
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '2. Bandwidth Range & Low-Data High-Res Engine',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final tier in BandwidthRangeTier.values)
                          ChoiceChip(
                            label: Text(_bandwidthLabel(tier)),
                            selected: working.bandwidthTier == tier,
                            onSelected: (selected) {
                              if (selected) {
                                applyPolicy(
                                  working.copyWith(bandwidthTier: tier),
                                );
                              }
                            },
                          ),
                      ],
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Vector & Delta Sync Over Raw Video'),
                      subtitle: const Text(
                        'Keeps data tiny while rendering crisp local visuals',
                      ),
                      value: working.preferVectorAndDeltaOverRawVideo,
                      onChanged: (val) => applyPolicy(
                        working.copyWith(
                          preferVectorAndDeltaOverRawVideo: val,
                        ),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Progressive High-Resolution Tiles'),
                      subtitle: Text(
                        'Loads up to ${working.maxImageResolutionPx}px detail on demand',
                      ),
                      value: working.progressiveHighResTiles,
                      onChanged: (val) => applyPolicy(
                        working.copyWith(progressiveHighResTiles: val),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '3. Operational Scope',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final scope in SessionScope.values)
                          ChoiceChip(
                            label: Text(_scopeLabel(scope)),
                            selected: working.scope == scope,
                            onSelected: (selected) {
                              if (selected) {
                                applyPolicy(working.copyWith(scope: scope));
                              }
                            },
                          ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '4. Mini-Admin Permissions (${working.miniAdmins.length})',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () => _showAddMiniAdminDialog(
                            working,
                            applyPolicy,
                          ),
                          icon: const Icon(Icons.person_add, size: 18),
                          label: const Text('Add Mini-Admin'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (working.miniAdmins.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            'No delegated mini-admins yet. Add department leads, lab assistants, or co-producers with scoped permissions.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      )
                    else
                      for (int i = 0; i < working.miniAdmins.length; i++)
                        Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.verified_user, size: 18),
                            ),
                            title: Text(working.miniAdmins[i].displayName),
                            subtitle: Text(
                              'Scope: ${_scopeLabel(working.miniAdmins[i].allowedScope)} · '
                              '${[
                                if (working.miniAdmins[i].canManageStageFloor) 'Floor',
                                if (working.miniAdmins[i].canSwitchScenesOrPresets) 'Scenes',
                                if (working.miniAdmins[i].canApproveContentAndExports) 'Exports',
                                if (working.miniAdmins[i].canConfigureSensorsAndBandwidth) 'Sensors/BW',
                              ].join(', ')}',
                            ),
                            trailing: IconButton(
                              tooltip: 'Revoke Mini-Admin',
                              icon: Icon(
                                Icons.remove_circle_outline,
                                color: theme.colorScheme.error,
                              ),
                              onPressed: () {
                                final updatedList = [...working.miniAdmins]
                                  ..removeAt(i);
                                applyPolicy(
                                  working.copyWith(miniAdmins: updatedList),
                                );
                              },
                            ),
                          ),
                        ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _resetWorkspaceToDefaults() async {
    final fresh = WorkspaceStore.defaultWorkspace();
    await _store.saveWorkspace(fresh);
    if (!mounted) return;
    setState(() {
      _workspaceData = fresh;
      _governancePolicy = const BandwidthAndDomainPolicy();
      _selectedIndex = 0;
      _isDarkMode = false;
      _workspaceRevision += 1;
      _pagesRevision += 1;
      _deckRevision += 1;
    });
  }

  Future<String?> _importJsonFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.textPlain);
    final rawText = data?.text?.trim();
    if (rawText == null || rawText.isEmpty) {
      return 'Clipboard is empty.';
    }

    try {
      final decoded = jsonDecode(rawText);
      if (decoded is! Map) {
        return 'Clipboard JSON must be a top-level object.';
      }

      final defaults = WorkspaceStore.defaultWorkspace();
      final incoming = Map<String, dynamic>.from(decoded);

      final defaultModules = Map<String, dynamic>.from(
        (defaults['modules'] as Map?)?.cast<String, dynamic>() ??
            <String, dynamic>{},
      );
      final incomingModules = incoming['modules'] is Map
          ? Map<String, dynamic>.from(incoming['modules'] as Map)
          : <String, dynamic>{};

      final mergedModules = <String, dynamic>{...defaultModules};
      for (final key in _moduleKeys) {
        if (incomingModules[key] is Map) {
          mergedModules[key] = {
            ...(defaultModules[key] is Map
                ? Map<String, dynamic>.from(defaultModules[key] as Map)
                : <String, dynamic>{}),
            ...Map<String, dynamic>.from(incomingModules[key] as Map),
          };
        }
      }

      final nextActiveKey =
          (incoming['activeModule'] as String?) ?? 'simulation_lab';
      final nextIdx = _moduleKeys.indexOf(nextActiveKey);
      final resolvedIndex = nextIdx >= 0 ? nextIdx : 0;
      final nextDark = (incoming['useDarkTheme'] as bool?) ?? false;
      final nextPolicy = incoming['governance'] is Map
          ? BandwidthAndDomainPolicy.fromMap(incoming['governance'] as Map)
          : const BandwidthAndDomainPolicy();

      final normalized = <String, dynamic>{
        ...defaults,
        ...incoming,
        'activeModule': _moduleKeys[resolvedIndex],
        'useDarkTheme': nextDark,
        'governance': nextPolicy.toMap(),
        'modules': mergedModules,
      };

      await _store.saveWorkspace(normalized);

      if (nextDark != _isDarkMode && widget.onToggleTheme != null) {
        widget.onToggleTheme!();
      }

      if (!mounted) return null;
      setState(() {
        _workspaceData = normalized;
        _governancePolicy = nextPolicy;
        _selectedIndex = resolvedIndex;
        _isDarkMode = nextDark;
        _workspaceRevision += 1;
        _pagesRevision += 1;
        _deckRevision += 1;
      });

      return null;
    } catch (e) {
      return 'Invalid JSON format: $e';
    }
  }

  Future<void> _showWorkspaceInspectorDialog() async {
    final latest = await _store.loadWorkspace();
    if (!mounted) return;
    setState(() => _workspaceData = latest);

    const encoder = JsonEncoder.withIndent('  ');
    final formattedJson = encoder.convert(latest);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.data_object, size: 22),
              SizedBox(width: 8),
              Expanded(child: Text('workspace.json')),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _store.filePath,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SingleChildScrollView(
                      child: SelectableText(
                        formattedJson,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontFamily: 'monospace',
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: formattedJson));
                if (!dialogContext.mounted) return;
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text('Copied workspace.json to clipboard'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Copy'),
            ),
            TextButton.icon(
              onPressed: () async {
                final errorMessage = await _importJsonFromClipboard();
                if (!dialogContext.mounted) return;
                if (errorMessage != null) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(
                      content: Text(errorMessage),
                      duration: const Duration(seconds: 3),
                    ),
                  );
                  return;
                }
                Navigator.of(dialogContext).pop();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Restored workspace.json from clipboard'),
                  ),
                );
              },
              icon: const Icon(Icons.content_paste_go, size: 18),
              label: const Text('Paste / Import'),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: dialogContext,
                  builder: (confirmContext) => AlertDialog(
                    title: const Text('Reset workspace.json?'),
                    content: const Text(
                      'This will restore Simulation Lab, Pages, Slides, Canvas, and Stage back to default values.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(confirmContext).pop(false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: theme.colorScheme.error,
                        ),
                        onPressed: () => Navigator.of(confirmContext).pop(true),
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                );

                if (confirmed == true) {
                  await _resetWorkspaceToDefaults();
                  if (!dialogContext.mounted) return;
                  Navigator.of(dialogContext).pop();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('workspace.json reset to defaults'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.restore, size: 18),
              label: const Text('Reset'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AzieAvcBrandMark(size: 56, showWordmark: false),
              SizedBox(height: 16),
              CircularProgressIndicator(),
            ],
          ),
        ),
      );
    }

    final pages = <Widget>[
      SimulationLabView(
        key: ValueKey('mod_simulation_lab_$_workspaceRevision'),
        initialState: _moduleState('simulation_lab'),
        onStateChanged: (s) => _handleModuleStateChanged('simulation_lab', s),
      ),
      TextToPagesView(
        key: ValueKey('mod_text_to_pages_${_workspaceRevision}_$_pagesRevision'),
        workspaceStore: _store,
        initialState: _moduleState('text_to_pages'),
        onSendPageToSlideDeck: _sendPageToSlideDeck,
        onStateChanged: (s) => _handleModuleStateChanged('text_to_pages', s),
      ),
      SlideDeckView(
        key: ValueKey('mod_slide_deck_${_workspaceRevision}_$_deckRevision'),
        workspaceStore: _store,
        initialState: _moduleState('slide_deck'),
        onStateChanged: (s) => _handleModuleStateChanged('slide_deck', s),
      ),
      InteractiveCanvasView(
        key: ValueKey('mod_interactive_canvas_$_workspaceRevision'),
        workspaceStore: _store,
        initialState: _moduleState('interactive_canvas'),
        onStateChanged: (s) =>
            _handleModuleStateChanged('interactive_canvas', s),
      ),
      AvStageView(
        key: ValueKey('mod_av_stage_$_workspaceRevision'),
        workspaceStore: _store,
        initialState: _moduleState('av_stage'),
        onStateChanged: (s) => _handleModuleStateChanged('av_stage', s),
      ),
    ];

    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 6,
              left: 14,
              right: 6,
              bottom: 6,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLowest,
              border: Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: AzieAvcBrandMark(size: 32, showWordmark: true),
                ),
                IconButton(
                  tooltip: 'Governance, Bandwidth & Mini-Admins',
                  onPressed: _showGovernanceAndBandwidthSheet,
                  icon: const Icon(Icons.admin_panel_settings),
                ),
                IconButton(
                  tooltip: _isDarkMode
                      ? 'Switch to Light Theme'
                      : 'Switch to Dark Theme',
                  onPressed: _handleThemeTogglePressed,
                  icon: Icon(_isDarkMode ? Icons.light_mode : Icons.dark_mode),
                ),
                IconButton(
                  tooltip: 'Send Workspace Summary to Pages',
                  onPressed: _sendSummaryToTextToPages,
                  icon: const Icon(Icons.post_add),
                ),
                IconButton(
                  tooltip: 'Inspect or Reset workspace.json',
                  onPressed: _showWorkspaceInspectorDialog,
                  icon: const Icon(Icons.data_object),
                ),
              ],
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: pages,
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onTabSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.show_chart),
            label: 'Sim Lab',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_stories),
            label: 'Pages',
          ),
          NavigationDestination(
            icon: Icon(Icons.slideshow),
            label: 'Slides',
          ),
          NavigationDestination(
            icon: Icon(Icons.draw),
            label: 'Canvas',
          ),
          NavigationDestination(
            icon: Icon(Icons.live_tv),
            label: 'Stage',
          ),
        ],
      ),
    );
  }
}
