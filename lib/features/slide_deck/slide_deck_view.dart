import 'package:material_ui/material_ui.dart';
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
            .whereType<Map>()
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
        .toInt().clamp(0, _slides.length - 1);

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

  void _syncCurrentSlide() {
    if (_slides.isEmpty) return;
    _slides[_currentSlide] = {
      ..._slides[_currentSlide],
      'title': _titleController.text.trim().isEmpty
          ? 'Slide ${_currentSlide + 1}'
          : _titleController.text.trim(),
      'body': _bodyController.text,
    };
  }

  void _emitState() {
    _syncCurrentSlide();
    widget.onStateChanged?.call(<String, dynamic>{
      'slides': _slides,
      'currentSlide': _currentSlide,
    });
  }

  void _selectSlide(int index) {
    _syncCurrentSlide();
    setState(() {
      _currentSlide = index.toInt().clamp(0, _slides.length - 1);
      final slide = _slides[_currentSlide];
      _titleController.text = (slide['title'] as String?) ?? '';
      _bodyController.text = (slide['body'] as String?) ?? '';
    });
    _emitState();
  }

  void _addSlide() {
    _syncCurrentSlide();
    final nextIndex = _slides.length;
    setState(() {
      _slides.add({
        'id': 'slide_${nextIndex + 1}_${DateTime.now().millisecondsSinceEpoch}',
        'title': 'Slide ${nextIndex + 1}',
        'body': '',
      });
      _currentSlide = nextIndex;
      _titleController.text = 'Slide ${nextIndex + 1}';
      _bodyController.text = '';
    });
    _emitState();
  }

  void _removeCurrentSlide() {
    if (_slides.length <= 1) return;
    setState(() {
      _slides.removeAt(_currentSlide);
      _currentSlide = _currentSlide.toInt().clamp(0, _slides.length - 1);
      final slide = _slides[_currentSlide];
      _titleController.text = (slide['title'] as String?) ?? '';
      _bodyController.text = (slide['body'] as String?) ?? '';
    });
    _emitState();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final previewTitle = _titleController.text.trim().isEmpty
        ? 'Untitled Slide'
        : _titleController.text.trim();
    final previewBody = _bodyController.text.trim().isEmpty
        ? 'Add key lesson points or formulas below.'
        : _bodyController.text.trim();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(widget.title, style: theme.textTheme.titleLarge),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _addSlide,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Slide'),
                ),
                if (_slides.length > 1)
                  OutlinedButton.icon(
                    onPressed: _removeCurrentSlide,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remove'),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _slides.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final label =
                  (_slides[index]['title'] as String?)?.trim().isNotEmpty == true
                      ? (_slides[index]['title'] as String).trim()
                      : 'Slide ${index + 1}';
              return ChoiceChip(
                label: Text('${index + 1}. $label'),
                selected: index == _currentSlide,
                onSelected: (_) => _selectSlide(index),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: theme.colorScheme.surfaceContainerHighest,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SLIDE ${_currentSlide + 1} OF ${_slides.length}',
                  style: theme.textTheme.labelSmall,
                ),
                const SizedBox(height: 6),
                Text(previewTitle, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(previewBody, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Edit Slide', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Slide Title',
                  ),
                  onChanged: (_) {
                    setState(() {});
                    _emitState();
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _bodyController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Slide Notes & Key Points',
                  ),
                  onChanged: (_) {
                    setState(() {});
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
