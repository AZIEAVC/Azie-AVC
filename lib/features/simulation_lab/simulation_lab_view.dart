import 'dart:math' as math;
import 'package:flutter/material.dart';

class SimulationPreset {
  final String id;
  final String label;
  final String subtitle;
  final double amplitude;
  final double frequency;
  final double damping;
  final double phaseOffset;
  final double secondaryWaveWeight;
  final double scrubFraction;

  const SimulationPreset({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.amplitude,
    required this.frequency,
    required this.damping,
    this.phaseOffset = 0.0,
    this.secondaryWaveWeight = 0.0,
    this.scrubFraction = 1.0,
  });

  static const List<SimulationPreset> defaults = [
    SimulationPreset(
      id: 'steady_harmonic',
      label: 'Steady Harmonic',
      subtitle: 'Undamped sinusoidal oscillation with constant energy',
      amplitude: 22.0,
      frequency: 1.5,
      damping: 0.0,
      phaseOffset: 0.0,
      secondaryWaveWeight: 0.0,
      scrubFraction: 1.0,
    ),
    SimulationPreset(
      id: 'damped_oscillator',
      label: 'Damped Oscillator',
      subtitle: 'Exponentially decaying envelope due to resistive damping',
      amplitude: 28.0,
      frequency: 2.0,
      damping: 0.28,
      phaseOffset: 0.2,
      secondaryWaveWeight: 0.0,
      scrubFraction: 1.0,
    ),
    SimulationPreset(
      id: 'pendulum_wave',
      label: 'Pendulum Wave',
      subtitle: 'Coupled multi-frequency wave interference pattern',
      amplitude: 24.0,
      frequency: 1.35,
      damping: 0.05,
      phaseOffset: 0.65,
      secondaryWaveWeight: 0.45,
      scrubFraction: 1.0,
    ),
  ];

  static SimulationPreset byId(String? id) {
    return defaults.firstWhere(
      (p) => p.id == id,
      orElse: () => defaults.first,
    );
  }
}

class SimulationLabView extends StatefulWidget {
  final String title;
  final Map<String, dynamic>? initialState;
  final ValueChanged<Map<String, dynamic>>? onStateChanged;

  const SimulationLabView({
    super.key,
    this.title = 'Simulation Lab — Trend Analysis',
    this.initialState,
    this.onStateChanged,
  });

  @override
  State<SimulationLabView> createState() => _SimulationLabViewState();
}

class _SimulationLabViewState extends State<SimulationLabView> {
  String _presetId = 'steady_harmonic';
  double _amplitude = 22.0;
  double _frequency = 1.5;
  double _damping = 0.0;
  double _phaseOffset = 0.0;
  double _secondaryWaveWeight = 0.0;
  double _scrubFraction = 1.0;
  List<Offset> _samples = const [];

  @override
  void initState() {
    super.initState();
    final state = widget.initialState;
    if (state != null) {
      _presetId = (state['presetId'] as String?) ?? 'steady_harmonic';
      final fallback = SimulationPreset.byId(_presetId);

      _amplitude = ((state['amplitude'] as num?)?.toDouble() ?? fallback.amplitude)
          .clamp(2.0, 40.0);
      _frequency = ((state['frequency'] as num?)?.toDouble() ?? fallback.frequency)
          .clamp(0.2, 5.0);
      _damping = ((state['damping'] as num?)?.toDouble() ?? fallback.damping)
          .clamp(0.0, 0.8);
      _phaseOffset =
          ((state['phaseOffset'] as num?)?.toDouble() ?? fallback.phaseOffset)
              .clamp(0.0, math.pi * 2);
      _secondaryWaveWeight = ((state['secondaryWaveWeight'] as num?)?.toDouble() ??
              fallback.secondaryWaveWeight)
          .clamp(0.0, 1.0);
      _scrubFraction =
          ((state['scrubFraction'] as num?)?.toDouble() ?? fallback.scrubFraction)
              .clamp(0.0

mkdir -p lib/features/workspace && cat << 'EOF' > lib/features/workspace/workspace_home_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/branding/azie_avc_brand.dart';
import '../../core/persistence/workspace_store.dart';
import '../interactive_canvas/interactive_canvas_view.dart';
import '../simulation_lab/simulation_lab_view.dart';
import '../slide_deck/slide_deck_view.dart';
import '../text_to_pages/text_to_pages_view.dart';

class WorkspaceHomeScreen extends StatefulWidget {
  final WorkspaceStore? workspaceStore;

  const WorkspaceHomeScreen({
    super.key,
    this.workspaceStore,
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
  int _selectedIndex = 0;
  bool _isLoading = true;
  int _workspaceRevision = 0;
  int _pagesRevision = 0;
  int _deckRevision = 0;

  @override
  void initState() {
    super.initState();
    _store = widget.workspaceStore ?? WorkspaceStore();
    _loadInitialWorkspace();
  }

  Future<void> _loadInitialWorkspace() async {
    final loaded = await _store.loadWorkspace();
    final activeKey = (loaded['activeModule'] as String?) ?? 'simulation_lab';
    final idx = _moduleKeys.indexOf(activeKey);

    if (!mounted) return;
    setState(() {
      _workspaceData = loaded;
      _selectedIndex = idx >= 0 ? idx : 0;
      _isLoading = false;
    });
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

    final timestamp = DateTime.now().toIso8601String();

    return [
      'Azie AVC Workspace Summary ($timestamp)',
      'Active Tab: ${_moduleKeys[_selectedIndex]}',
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
      _selectedIndex = 1; // Text to Pages tab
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

  Future<void> _resetWorkspaceToDefaults() async {
    final fresh = WorkspaceStore.defaultWorkspace();
    await _store.saveWorkspace(fresh);
    if (!mounted) return;
    setState(() {
      _workspaceData = fresh;
      _selectedIndex = 0;
      _workspaceRevision += 1;
      _pagesRevision += 1;
      _deckRevision += 1;
    });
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
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: dialogContext,
                  builder: (confirmContext) => AlertDialog(
                    title: const Text('Reset workspace.json?'),
                    content: const Text(
                      'This will restore Simulation Lab, Pages, Slides, and Canvas back to default values.',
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
    ];

    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 6,
              left: 14,
              right: 8,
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
        ],
      ),
    );
  }
}
