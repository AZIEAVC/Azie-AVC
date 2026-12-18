import 'package:flutter/material.dart';

class CanvasStroke {
  final String tool;
  final List<Offset> points;

  const CanvasStroke({
    required this.tool,
    required this.points,
  });

  CanvasStroke copyWith({
    String? tool,
    List<Offset>? points,
  }) {
    return CanvasStroke(
      tool: tool ?? this.tool,
      points: points ?? List<Offset>.from(this.points),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'tool': tool,
        'points': points
            .map((p) => <String, double>{'x': p.dx, 'y': p.dy})
            .toList(),
      };

  factory CanvasStroke.fromJson(Map<dynamic, dynamic> json) {
    final rawTool = json['tool']?.toString() ?? 'pen';
    final rawPoints = json['points'];
    final parsed = <Offset>[];
    if (rawPoints is List) {
      for (final item in rawPoints) {
        if (item is Map) {
          final x = item['x'];
          final y = item['y'];
          if (x is num && y is num && x.isFinite && y.isFinite) {
            parsed.add(Offset(x.toDouble(), y.toDouble()));
          }
        }
      }
    }
    return CanvasStroke(tool: rawTool, points: parsed);
  }
}

class InteractiveCanvasSurface extends StatefulWidget {
  final Map<String, dynamic> canvasState;
  final bool canEdit;
  final ValueChanged> onCanvasChanged;

  const InteractiveCanvasSurface({
    super.key,
    required this.canvasState,
    required this.canEdit,
    required this.onCanvasChanged,
  });

  @override
  State<InteractiveCanvasSurface> createState() =>
      _InteractiveCanvasSurfaceState();
}

class _InteractiveCanvasSurfaceState extends State<InteractiveCanvasSurface> {
  static const List<String> _tools = <String>[
    'pen',
    'highlighter',
    'formula',
    'diagram',
  ];

  late String _activeTool;
  late List<CanvasStroke> _strokes;
  CanvasStroke? _activeStroke;

  @override
  void initState() {
    super.initState();
    _syncFromProps();
  }

  @override
  void didUpdateWidget(covariant InteractiveCanvasSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.canvasState != widget.canvasState) {
      _syncFromProps();
    }
  }

  void _syncFromProps() {
    final rawTool = widget.canvasState['activeTool']?.toString() ?? 'pen';
    _activeTool = _tools.contains(rawTool) ? rawTool : 'pen';
    final rawStrokes = widget.canvasState['strokes'];
    final parsed = <CanvasStroke>[];
    if (rawStrokes is List) {
      for (final item in rawStrokes) {
        if (item is Map) {
          parsed.add(CanvasStroke.fromJson(item));
        }
      }
    }
    _strokes = parsed;
    _activeStroke = null;
  }

  Map<String, dynamic> _serializeState() => <String, dynamic>{
        'activeTool': _activeTool,
        'strokes': _strokes.map((s) => s.toJson()).toList(),
      };

  void _selectTool(String tool) {
    setState(() => _activeTool = tool);
    widget.onCanvasChanged(_serializeState());
  }

  void _undoStroke() {
    if (!widget.canEdit || _strokes.isEmpty) return;
    setState(() {
      _strokes = List<CanvasStroke>.from(_strokes)..removeLast();
    });
    widget.onCanvasChanged(_serializeState());
  }

  void _clearStrokes() {
    if (!widget.canEdit || _strokes.isEmpty) return;
    setState(() {
      _strokes = <CanvasStroke>[];
      _activeStroke = null;
    });
    widget.onCanvasChanged(_serializeState());
  }

  void _onPanStart(DragStartDetails details) {
    if (!widget.canEdit) return;
    setState(() {
      _activeStroke = CanvasStroke(
        tool: _activeTool,
        points: <Offset>[details.localPosition],
      );
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!widget.canEdit || _activeStroke == null) return;
    setState(() {
      _activeStroke = _activeStroke!.copyWith(
        points: <Offset>[..._activeStroke!.points, details.localPosition],
      );
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (!widget.canEdit || _activeStroke == null) return;
    final completed = _activeStroke!;
    setState(() {
      _strokes = <CanvasStroke>[..._strokes, completed];
      _activeStroke = null;
    });
    widget.onCanvasChanged(_serializeState());
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text('Active Tool: $_activeTool')),
              Text('Strokes: ${_strokes.length}'),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _tools
                .map(
                  (tool) => ChoiceChip(
                    label: Text(tool),
                    selected: _activeTool == tool,
                    onSelected: (_) => _selectTool(tool),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: widget.canEdit && _strokes.isNotEmpty
                    ? _undoStroke
                    : null,
                icon: const Icon(Icons.undo),
                label: const Text('Undo'),
              ),
              OutlinedButton.icon(
                onPressed: widget.canEdit && _strokes.isNotEmpty
                    ? _clearStrokes
                    : null,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Clear'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: GestureDetector(
                onPanStart: _onPanStart,
                onPanUpdate: _onPanUpdate,
                onPanEnd: _onPanEnd,
                child: CustomPaint(
                  painter: _CanvasStrokePainter(
                    strokes: _strokes,
                    activeStroke: _activeStroke,
                    colorScheme: Theme.of(context).colorScheme,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CanvasStrokePainter extends CustomPainter {
  final List<CanvasStroke> strokes;
  final CanvasStroke? activeStroke;
  final ColorScheme colorScheme;

  const _CanvasStrokePainter({
    required this.strokes,
    required this.activeStroke,
    required this.colorScheme,
  });

  Paint _paintForTool(String tool) {
    switch (tool) {
      case 'highlighter':
        return Paint()
          ..color = Colors.amber.withValues(alpha: 0.42)
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke;
      case 'formula':
        return Paint()
          ..color = colorScheme.tertiary
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke;
      case 'diagram':
        return Paint()
          ..color = colorScheme.secondary
          ..strokeWidth = 3.6
          ..strokeCap = StrokeCap.square
          ..strokeJoin = StrokeJoin.miter
          ..style = PaintingStyle.stroke;
      case 'pen':
      default:
        return Paint()
          ..color = colorScheme.primary
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke;
    }
  }

  void _drawStroke(Canvas canvas, CanvasStroke stroke) {
    if (stroke.points.isEmpty) return;
    final paint = _paintForTool(stroke.tool);
    if (stroke.points.length == 1) {
      canvas.drawCircle(
        stroke.points.first,
        paint.strokeWidth / 2,
        paint..style = PaintingStyle.fill,
      );
      return;
    }
    final path = Path()..moveTo(stroke.points.first.dx, stroke.points.first.dy);
    for (var i = 1; i < stroke.points.length; i++) {
      path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      _drawStroke(canvas, stroke);
    }
    if (activeStroke != null) {
      _drawStroke(canvas, activeStroke!);
    }
  }

  @override
  bool shouldRepaint(covariant _CanvasStrokePainter oldDelegate) {
    return oldDelegate.strokes != strokes ||
        oldDelegate.activeStroke != activeStroke ||
        oldDelegate.colorScheme != colorScheme;
  }
}
