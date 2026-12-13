import 'package:flutter/material.dart';

class AvcSlide {
  final String id;
  final String title;
  final List<String> bullets;
  final String speakerNotes;
  final String? physicsRefCode;

  const AvcSlide({
    required this.id,
    required this.title,
    required this.bullets,
    required this.speakerNotes,
    this.physicsRefCode,
  });
}

class SlideDeckView extends StatefulWidget {
  final String deckTitle;
  final List<AvcSlide> slides;
  final bool offlineMode;

  const SlideDeckView({
    super.key,
    this.deckTitle = 'Azie AVC — Physics Seminar Deck',
    this.offlineMode = false,
    this.slides = defaultAvcSlides,
  });

  static const List<AvcSlide> defaultAvcSlides = [
    AvcSlide(
      id: 'slide-1',
      title: 'Standalone Shell & Data Boundaries',
      bullets: [
        'Azie AVC runs as an independent modular Flutter shell.',
        'Isolated workspace state (workspace.json) prevents cross-store coupling.',
        'Approved integrations remain scoped to INT-01, INT-02, and INT-03.',
      ],
      speakerNotes:
          'Keep AVC state and Physics by Azanaw storage isolated at all times.',
      physicsRefCode: 'INT-01',
    ),
    AvcSlide(
      id: 'slide-2',
      title: 'Consent, Recording & Live Participation',
      bullets: [
        'Explicit recording consent gates capture and logs an audit entry.',
        'In-session polls and moderated prompts support active classrooms.',
        'Offline-cached mode queues updates locally until connectivity returns.',
      ],
      speakerNotes:
          'Confirm consent before starting recording and verify queued sync state.',
      physicsRefCode: 'INT-02',
    ),
    AvcSlide(
      id: 'slide-3',
      title: 'Resilient Cross-Device Workflow',
      bullets: [
        'Draft and commit modules cleanly from mobile Termux.',
        'Run flutter analyze and flutter test on desktop for full verification.',
        'Keep adapter contracts decoupled from external providers.',
      ],
      speakerNotes:
          'Review test coverage on controller actions and offline queue flags.',
      physicsRefCode: 'INT-03',
    ),
  ];

  @override
  State<SlideDeckView> createState() => _SlideDeckViewState();
}

class _SlideDeckViewState extends State<SlideDeckView> {
  late final PageController _pageController;
  int _currentIndex = 0;
  bool _showNotes = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToSlide(int index) {
    if (index < 0 || index >= widget.slides.length) return;
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final slides = widget.slides;
    if (slides.isEmpty) {
      return const Center(child: Text('No slides in deck'));
    }

    final safeIndex = _currentIndex.clamp(0, slides.length - 1);
    final activeSlide = slides[safeIndex];
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.deckTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Slide ${safeIndex + 1} of ${slides.length}'
                      '${widget.offlineMode ? ' • Offline Cached' : ''}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (activeSlide.physicsRefCode != null)
                Chip(
                  label: Text(activeSlide.physicsRefCode!),
                  visualDensity: VisualDensity.compact,
                ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: _showNotes ? 'Hide speaker notes' : 'Show speaker notes',
                icon: Icon(
                  _showNotes ? Icons.notes : Icons.speaker_notes_off,
                ),
                onPressed: () => setState(() => _showNotes = !_showNotes),
              ),
            ],
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: slides.length,
            onPageChanged: (idx) => setState(() => _currentIndex = idx),
            itemBuilder: (context, idx) {
              final slide = slides[idx];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Card(
                  elevation: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          slide.title,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...slide.bullets.map(
                          (point) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 6, right: 10),
                                  child: Icon(Icons.circle, size: 7),
                                ),
                                Expanded(
                                  child: Text(
                                    point,
                                    style: theme.textTheme.bodyLarge,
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
            },
          ),
        ),
        if (_showNotes)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Notes: ${activeSlide.speakerNotes}',
              style: theme.textTheme.bodyMedium,
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(
                onPressed: safeIndex > 0 ? () => _goToSlide(safeIndex - 1) : null,
                icon: const Icon(Icons.chevron_left),
                label: const Text('Previous'),
              ),
              Text(
                '${safeIndex + 1} / ${slides.length}',
                style: theme.textTheme.labelLarge,
              ),
              FilledButton.icon(
                onPressed: safeIndex < slides.length - 1
                    ? () => _goToSlide(safeIndex + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
                label: const Text('Next'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
