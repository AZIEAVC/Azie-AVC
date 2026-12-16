import 'package:flutter/material.dart';
import '../../core/persistence/workspace_store.dart';

class SlideDeckView extends StatefulWidget {
  final String title;
  final WorkspaceStore? workspaceStore;
  final Map<String, dynamic>? initialState;
  final ValueChanged<Map<String, dynamic>>? onStateChanged;

  const SlideDeckView({
    super.key,
    this.title = 'Slide Deck',
    this.workspaceStore,
    this.initialState,
    this.onStateChanged,
  });

  @override
  State<SlideDeckView> createState() => _SlideDeckViewState();
}

class _SlideDeckViewState extends State<SlideDeckView> {
  late List<Map<String, dynamic>> _slides;
  int _currentSlide = 0;
  late TextEditingController _titleController;
  late TextEditingController _bodyController;

  @override
  void initState() {
    super.initState();
    final state = widget.initialState;
    final rawSlides = state?['slides'];
    _slides = rawSlides is List && rawSlides.isNotEmpty
        ? rawSlides
            .whereType>()
            .map((m) => Map<String, dynamic>.from(m))
            .toList()
        : [
            {
              'id': 'slide_1',
              'title': 'Azie AVC — Bahir Dar Boarding School',
              'body':
                  'Low-bandwidth, high-resolution educational & broadcasting workspace.',
            },
          ];

    _currentSlide = ((state?['currentSlide'] as num?)?.toInt() ?? 0)
        .clamp(0, _slides.length - 1);

    _titleController = TextEditingController(
      text: (_slides[_currentSlide]['title'] as String?) ?? '',
    );
    _bodyController = TextEditingController(
      text: (_slides[_currentSlide]['body'] as String?) ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _syncControllersToSlide(int index) {
    _titleController.text = (_slides[index]['title'] as String?) ?? '';
    _bodyController.text = (_slides[index]['body'] as String?) ?? '';
  }

  Future<void> _persist() async {
    final payload = {
      'slides': _slides,
      'currentSlide': _currentSlide,
    };
    widget.onStateChanged?.call(payload);
    await widget.workspaceStore?.updateModuleState('slide_deck', payload);
  }

  void _addSlide() {
    setState(() {
      _slides.add({
        'id': 'slide_${DateTime.now().microsecondsSinceEpoch}',
        'title': 'Slide ${_slides.length + 1}',
        'body': 'Add key points or imported study notes here.',
      });
      _currentSlide = _slides.length - 1;
      _syncControllersToSlide(_currentSlide);
    });
    _persist();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: 'Add New Slide',
            onPressed: _addSlide,
            icon: const Icon(Icons.add_box_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton.filledTonal(
                    onPressed: _currentSlide > 0
                        ? () {
                            setState(() {
                              _currentSlide -= 1;
                              _syncControllersToSlide(_currentSlide);
                            });
                            _persist();
                          }
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text(
                    'Slide ${_currentSlide + 1} of ${_slides.length}',
                    style: theme.textTheme.titleMedium,
                  ),
                  IconButton.filledTonal(
                    onPressed: _currentSlide < _slides.length - 1
                        ? () {
                            setState(() {
                              _currentSlide += 1;
                              _syncControllersToSlide(_currentSlide);
                            });
                            _persist();
                          }
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Slide Title',
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) {
                  _slides[_currentSlide]['title'] = val;
                  _persist();
                },
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TextField(
                  controller: _bodyController,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: const InputDecoration(
                    labelText: 'Slide Content',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) {
                    _slides[_currentSlide]['body'] = val;
                    _persist();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
