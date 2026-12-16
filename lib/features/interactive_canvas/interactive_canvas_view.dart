import 'package:flutter/material.dart';
import '../../core/persistence/workspace_store.dart';

class InteractiveCanvasView extends StatefulWidget {
  final String title;
  final WorkspaceStore? workspaceStore;
  final Map<String, dynamic>? initialState;
  final ValueChanged<Map<String, dynamic>>? onStateChanged;

  const InteractiveCanvasView({
    super.key,
    this.title = 'Interactive Canvas',
    this.workspaceStore,
    this.initialState,
    this.onStateChanged,
  });

  @override
  State<InteractiveCanvasView> createState() => _InteractiveCanvasViewState();
}

class _InteractiveCanvasViewState extends State<InteractiveCanvasView> {
  late List<List<Offset>> _strokes;
  List<Offset> _activeStroke = [];
  String _toolMode = 'pen';

  @override
  void initState() {
    super.initState();
    final state = widget.initialState;
    _toolMode = (state?['toolMode'] as String?) ?? 'pen';
    final rawStrokes = state?['strokes'];
    _strokes = [];
    if (rawStrokes is List) {
      for (final stroke in rawStrokes) {
        if (stroke is List) {
          final pts = <Offset>[];
          for (final pt in stroke) {
            if (pt is Map && pt['dx'] is num && pt['dy'] is num) {
              pts.add(
                Offset(
                  (pt['dx'] as num).toDouble(),
                  (pt['dy'] as num).toDouble(),
                ),
              );
            }
          }
          if (pts.isNotEmpty) _strokes.add(pts);
        }
      }
    }
  }

  Future<void> _persist() async {
    final serialized = _strokes
        .map(
          (stroke) => stroke
              .map((pt) => {'dx': pt.dx, 'dy': pt.dy})
              .toList(),
        )
        .toList();

    final payload = {
      'toolMode': _toolMode,
      'strokes': serialized,
    };
    widget.onStateChanged?.call(payload);
    await widget.workspaceStore?.updateModuleState('interactive_canvas', payload);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: 'Undo Last Stroke',
            onPressed: _strokes.isEmpty
                ? null
                : () {
                    setState(() => _strokes.removeLast());
                    _persist();
                  },
            icon: const Icon(Icons.undo),
          ),
          IconButton(
            tooltip: 'Clear Canvas',
            onPressed: _strokes.isEmpty
                ? null
                : () {
                    setState(() => _strokes.clear());
                    _persist();
                  },
            icon: const Icon(Icons.delete_outline),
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
                children: [
                  ChoiceChip(
                    label: const Text('Vector Pen'),
                    selected: _toolMode == 'pen',
                    onSelected: (v) {
                      if (!v) return;
                      setState(() => _toolMode = 'pen');
                      _persist();
                    },
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Diagram Marker'),
                    selected: _toolMode == 'marker',
                    onSelected: (v) {
                      if (!v) return;
                      setState(() => _toolMode = 'marker');
                      _persist();
                    },
                  ),
                  const Spacer(),
                  Text(
                    'Strokes: ${_strokes.length}',
                    style: theme.textTheme.labelMedium,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: GestureDetector(
                    onPanStart: (details) {
                      setState(() {
                        _activeStroke = [details.localPosition];
                      });
                    },
                    onPanUpdate: (details) {
                      setState(() {
                        _activeStroke = [..._activeStroke, details.localPosition];
                      });
                    },
                    onPanEnd: (_) {
                      if (_activeStroke.isNotEmpty) {
                        setState(() {
                          _strokes.add(_activeStroke);
                          _activeStroke = [];
                        });
                        _persist();
                      }
                    },
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _VectorCanvasPainter(
                        strokes: _strokes,
                        activeStroke: _activeStroke,
                        strokeColor: theme.colorScheme.primary,
                        strokeWidth: _toolMode == 'marker' ? 5.0 : 2.5,
                      ),
                    ),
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

class _VectorCanvasPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final List<Offset> activeStroke;
  final Color strokeColor;
  final double strokeWidth;

  _VectorCanvasPainter({
    required this.strokes,
    required this.activeStroke,
    required this.strokeColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = strokeColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    void drawList(List<Offset> pts) {
      if (pts.isEmpty) return;
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (int i = 1; i < pts.length; i++) {
        path.lineTo(pts[i].dx, pts[i].dy);
      }
      canvas.drawPath(path, paint);
    }

    for (final s in strokes) {
      drawList(s);
    }
    drawList(activeStroke);
  }

  @override
  bool shouldRepaint(covariant _VectorCanvasPainter oldDelegate) => true;
}
