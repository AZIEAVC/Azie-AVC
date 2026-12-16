import 'package:flutter/material.dart';
import '../../core/persistence/workspace_store.dart';

class InteractiveCanvasView extends StatefulWidget {
  final String title;
  final WorkspaceStore? workspaceStore;
  final <Map<String, dynamicMap<String, dynamic>Map<String, dynamic>? initialState;
  final ValueChanged<<Map<String, dynamicMap<String, dynamic>Map<String, dynamic>Map<String, dynamic>? onStateChanged;

  const InteractiveCanvasView({
    super.key,
    this.title = 'Interactive Canvas',
    this.workspaceStore,
    this.initialState,
    this.onStateChanged,
  });

  @override
  State<InteractiveCanvasViewMap<String, dynamic> createState() =Map<String, dynamic> _InteractiveCanvasViewState();
}

class _InteractiveCanvasViewState extends State<InteractiveCanvasViewMap<String, dynamic> {
  static const List<intMap<String, dynamic> _paletteColors = [
    0xFF00B8D9,
    0xFF7C4DFF,
    0xFF00E676,
    0xFFFF5252,
    0xFFFFAB40,
  ];

  late List<List<OffsetMap<String, dynamic>Map<String, dynamic> _strokes;
  late List<intMap<String, dynamic> _strokeColors;
  List<OffsetMap<String, dynamic> _activeStroke = [];
  int _selectedColorValue = 0xFF00B8D9;
  String _toolMode = 'pen';

  @override
  void initState() {
    super.initState();
    final state = widget.initialState;
    _toolMode = (state?['toolMode'] as String?) ?? 'pen';
    _selectedColorValue =
        (state?['colorValue'] as int?) ?? _paletteColors.first;
    final rawStrokes = state?['strokes'];
    final rawColors = state?['strokeColors'];
    _strokes = [];
    _strokeColors = [];
    if (rawStrokes is List) {
      for (var i = 0; i < rawStrokes.length; i++) {
        final stroke = rawStrokes[i];
        if (stroke is List) {
          final pts = <OffsetMap<String, dynamic>[];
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
          if (pts.isNotEmpty) {
            _strokes.add(pts);
            final colorVal = (rawColors is List && i < rawColors.length && rawColors[i] is int)
                ? rawColors[i] as int
                : _selectedColorValue;
            _strokeColors.add(colorVal);
          }
        }
      }
    }
  }

  Future<voidMap<String, dynamic> _persist() async {
    final serializedStrokes = _strokes
        .map(
          (stroke) =Map<String, dynamic> stroke
              .map((pt) =Map<String, dynamic> {'dx': pt.dx, 'dy': pt.dy})
              .toList(),
        )
        .toList();

    final payload = <String, dynamicMap<String, dynamic>{
      'toolMode': _toolMode,
      'colorValue': _selectedColorValue,
      'strokes': serializedStrokes,
      'strokeColors': List<intMap<String, dynamic>.from(_strokeColors),
    };

    widget.onStateChanged?.call(payload);
    final store = widget.workspaceStore;
    if (store != null) {
      await store.saveModuleState('interactive_canvas', payload);
    }
  }

  void _undoStroke() {
    if (_strokes.isEmpty) return;
    setState(() {
      _strokes.removeLast();
      if (_strokeColors.isNotEmpty) {
        _strokeColors.removeLast();
      }
    });
    _persist();
  }

  void _clearCanvas() {
    if (_strokes.isEmpty && _activeStroke.isEmpty) return;
    setState(() {
      _strokes.clear();
      _strokeColors.clear();
      _activeStroke = [];
    });
    _persist();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${widget.title} (${_strokes.length} strokes)',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Undo Stroke',
                onPressed: _strokes.isEmpty ? null : _undoStroke,
                icon: const Icon(Icons.undo),
              ),
              IconButton(
                tooltip: 'Clear Canvas',
                onPressed: _strokes.isEmpty ? null : _clearCanvas,
                icon: const Icon(Icons.delete_sweep),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (final colorVal in _paletteColors) ...[
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedColorValue = colorVal;
                      _toolMode = 'pen';
                    });
                    _persist();
                  },
                  child: Container(
                    width: 28,
                    height: 28,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: Color(colorVal),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _selectedColorValue == colorVal
                            ? theme.colorScheme.onSurface
                            : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: GestureDetector(
                onPanStart: (details) {
                  setState(() {
                    _activeStroke = [details.localPosition];
                  });
                },
                onPanUpdate: (details) {
                  setState(() {
                    _activeStroke.add(details.localPosition);
                  });
                },
                onPanEnd: (_) {
                  if (_activeStroke.isNotEmpty) {
                    setState(() {
                      _strokes.add(List<OffsetMap<String, dynamic>.from(_activeStroke));
                      _strokeColors.add(_selectedColorValue);
                      _activeStroke = [];
                    });
                    _persist();
                  }
                },
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _CanvasPainter(
                    strokes: _strokes,
                    strokeColors: _strokeColors,
                    activeStroke: _activeStroke,
                    activeColor: Color(_selectedColorValue),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CanvasPainter extends CustomPainter {
  final List<List<OffsetMap<String, dynamic>Map<String, dynamic> strokes;
  final List<intMap<String, dynamic> strokeColors;
  final List<OffsetMap<String, dynamic> activeStroke;
  final Color activeColor;

  const _CanvasPainter({
    required this.strokes,
    required this.strokeColors,
    required this.activeStroke,
    required this.activeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < strokes.length; i++) {
      final stroke = strokes[i];
      if (stroke.length < 2) continue;
      final paint = Paint()
        ..color = Color(i < strokeColors.length ? strokeColors[i] : 0xFF00B8D9)
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      _drawPoints(canvas, stroke, paint);
    }

    if (activeStroke.length Map<String, dynamic>= 2) {
      final paint = Paint()
        ..color = activeColor
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      _drawPoints(canvas, activeStroke, paint);
    }
  }

  void _drawPoints(Canvas canvas, List<OffsetMap<String, dynamic> pts, Paint paint) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CanvasPainter oldDelegate) =Map<String, dynamic> true;
}
