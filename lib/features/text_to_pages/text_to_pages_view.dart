import 'package:flutter/material.dart';
import '../../core/persistence/workspace_store.dart';

class TextToPagesView extends StatefulWidget {
  final WorkspaceStore? workspaceStore;
  final Map<String, dynamic>? initialState;
  final void Function(Map<String, dynamic> page)? onSendPageToSlideDeck;
  final ValueChanged<Map<String, dynamic>>? onStateChanged;

  const TextToPagesView({
    super.key,
    this.workspaceStore,
    this.initialState,
    this.onSendPageToSlideDeck,
    this.onStateChanged,
  });

  @override
  State<TextToPagesView> createState() => _TextToPagesViewState();
}

class _TextToPagesViewState extends State<TextToPagesView> {
  static const List<String> _stemSymbols = [
    'Δ', 'θ', 'λ', 'μ', 'π', 'σ', 'Ω', '→', '∑', '∫', '√', '≈', '×', '÷',
  ];

  static const List<String> _formulaSnippets = [
    'F_net = m · a',
    'v = v₀ + a·t',
    'Δx = v₀·t + ½·a·t²',
    'E_k = ½·m·v²',
    'p = m · v',
  ];

  late List<Map<String, dynamic>> _pages;
  int _activePageIndex = 0;
  late TextEditingController _rawTextController;
  late TextEditingController _pageTitleController;
  late TextEditingController _pageBodyController;
  String _diagramType = 'free_body_diagram';

  @override
  void initState() {
    super.initState();
    final state = widget.initialState;
    final rawPages = state?['pages'];
    if (rawPages is List && rawPages.isNotEmpty) {
      _pages = rawPages
          .whereType>()
          .map((p) => Map<String, dynamic>.from(p))
          .toList();
    } else {
      _pages = [
        {
          'id': 'page_1',
          'title': 'Kinematics & Free-Body Notes',
          'body':
              'Uniformly accelerated motion along an incline.\nFormula: F_net = m · a',
          'diagramType': 'free_body_diagram',
        },
      ];
    }

    _activePageIndex = ((state?['activePage'] as num?)?.toInt() ?? 0)
        .clamp(0, _pages.length - 1);
    _diagramType =
        (_pages[_activePageIndex]['diagramType'] as String?) ??
            'free_body_diagram';

    _pageTitleController = TextEditingController(
      text: (_pages[_activePageIndex]['title'] as String?) ?? '',
    );
    _pageBodyController = TextEditingController(
      text: (_pages[_activePageIndex]['body'] as String?) ?? '',
    );
    _rawTextController = TextEditingController(
      text: (state?['sourceDraft'] as String?) ??
          'Newton's Second Law:\nA block of mass m on a smooth surface experiences net force F_net = m · a.\n\nWave & Oscillation:\nPeriod T = 1 / f and angular frequency ω = 2·π·f.',
    );
  }

  @override
  void dispose() {
    _rawTextController.dispose();
    _pageTitleController.dispose();
    _pageBodyController.dispose();
    super.dispose();
  }

  void _syncCurrentPageFromEditors() {
    if (_pages.isEmpty) return;
    _pages[_activePageIndex] = {
      ..._pages[_activePageIndex],
      'title': _pageTitleController.text.trim().isEmpty
          ? 'Untitled Study Page'
          : _pageTitleController.text.trim(),
      'body': _pageBodyController.text,
      'diagramType': _diagramType,
    };
  }

  void _emitState() {
    _syncCurrentPageFromEditors();
    final payload = <String, dynamic>{
      'pages': _pages,
      'activePage': _activePageIndex,
      'sourceDraft': _rawTextController.text,
    };
    widget.onStateChanged?.call(payload);
  }

  void _selectPage(int index) {
    _syncCurrentPageFromEditors();
    setState(() {
      _activePageIndex = index.clamp(0, _pages.length - 1);
      final page = _pages[_activePageIndex];
      _pageTitleController.text = (page['title'] as String?) ?? '';
      _pageBodyController.text = (page['body'] as String?) ?? '';
      _diagramType = (page['diagramType'] as String?) ?? 'free_body_diagram';
    });
    _emitState();
  }

  void _convertDraftToPages() {
    final blocks = _rawTextController.text
        .split(RegExp(r'\n\s*\n'))
        .map((b) => b.trim())
        .where((b) => b.isNotEmpty)
        .toList();

    if (blocks.isEmpty) return;

    final generated = List<Map<String, dynamic>>[];
    for (var i = 0; i < blocks.length; i++) {
      final lines = blocks[i].split('\n');
      final rawTitle = lines.first.replaceAll(':', '').trim();
      final bodyText =
          lines.length > 1 ? lines.sublist(1).join('\n').trim() : blocks[i];
      generated.add({
        'id': 'page_${i + 1}_${DateTime.now().millisecondsSinceEpoch}',
        'title': rawTitle.isEmpty ? 'Page ${i + 1}' : rawTitle,
        'body': bodyText,
        'diagramType': i.isEven ? 'free_body_diagram' : 'motion_chart',
      });
    }

    setState(() {
      _pages = generated;
      _activePageIndex = 0;
      _pageTitleController.text = (_pages[0]['title'] as String?) ?? '';
      _pageBodyController.text = (_pages[0]['body'] as String?) ?? '';
      _diagramType = (_pages[0]['diagramType'] as String?) ?? 'free_body_diagram';
    });
    _emitState();
  }

  void _insertIntoBody(String token) {
    final text = _pageBodyController.text;
    final sel = _pageBodyController.selection;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    final updated = text.replaceRange(start, end, token);
    setState(() {
      _pageBodyController.text = updated;
      _pageBodyController.selection = TextSelection.collapsed(
        offset: start + token.length,
      );
    });
    _emitState();
  }

  void _addNewPage() {
    _syncCurrentPageFromEditors();
    final nextIndex = _pages.length;
    setState(() {
      _pages.add({
        'id': 'page_${nextIndex + 1}_${DateTime.now().millisecondsSinceEpoch}',
        'title': 'Study Page ${nextIndex + 1}',
        'body': '',
        'diagramType': _diagramType,
      });
      _activePageIndex = nextIndex;
      _pageTitleController.text = 'Study Page ${nextIndex + 1}';
      _pageBodyController.text = '';
    });
    _emitState();
  }

  void _sendActivePageToDeck() {
    _syncCurrentPageFromEditors();
    final current = _pages[_activePageIndex];
    widget.onSendPageToSlideDeck?.call({
      'title': current['title'] ?? 'Study Page',
      'body':
          '${current['body'] ?? ''}\n[Visual Block: $_diagramType]'.trim(),
    });
    _emitState();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sent page to Slide Deck')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Lesson Text → Study Pages', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                TextField(
                  controller: _rawTextController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Paste lesson notes separated by blank lines...',
                  ),
                  onChanged: (_) => _emitState(),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: _convertDraftToPages,
                      icon: const Icon(Icons.auto_stories),
                      label: const Text('Convert to Pages'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _addNewPage,
                      icon: const Icon(Icons.add),
                      label: const Text('New Page'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _sendActivePageToDeck,
                      icon: const Icon(Icons.slideshow),
                      label: const Text('Send to Deck'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_pages.isNotEmpty)
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _pages.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final selected = idx == _activePageIndex;
                final label = (_pages[idx]['title'] as String?) ?? 'Page ${idx + 1}';
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  onSelected: (_) => _selectPage(idx),
                );
              },
            ),
          ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Page Editor & STEM Symbols', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                TextField(
                  controller: _pageTitleController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Page Title',
                  ),
                  onChanged: (_) => _emitState(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _pageBodyController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Page Content & Formulas',
                  ),
                  onChanged: (_) => _emitState(),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final sym in _stemSymbols)
                      ActionChip(
                        label: Text(sym),
                        onPressed: () => _insertIntoBody(sym),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final eq in _formulaSnippets)
                      ActionChip(
                        label: Text(eq),
                        onPressed: () => _insertIntoBody('\n$eq'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _diagramType,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Attached Visual / Diagram Block',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'free_body_diagram',
                      child: Text('Free-Body Diagram (FBD)'),
                    ),
                    DropdownMenuItem(
                      value: 'motion_chart',
                      child: Text('Kinematics / Wave Chart'),
                    ),
                    DropdownMenuItem(
                      value: 'none',
                      child: Text('Text & Formulas Only'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val == null) return;
                    setState(() => _diagramType = val);
                    _emitState();
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
