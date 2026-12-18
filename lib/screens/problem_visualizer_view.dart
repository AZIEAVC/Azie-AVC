import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../data/problem_visualizer.dart';

class ProblemVisualizerView extends StatefulWidget {
  final bool canEdit;
  final void Function(Map<String, dynamic> page) onSendToPages;
  final void Function(Map<String, dynamic> slide) onSendToSlides;

  const ProblemVisualizerView({
    super.key,
    required this.canEdit,
    required this.onSendToPages,
    required this.onSendToSlides,
  });

  @override
  State<ProblemVisualizerView> createState() => _ProblemVisualizerViewState();
}

class _ProblemVisualizerViewState extends State<ProblemVisualizerView>
    with SingleTickerProviderStateMixin {
  final TextEditingController _promptController = TextEditingController(
    text: 'A 5 kg block slides down a 30 degree incline with friction 0.2',
  );

  late ProblemVisualSpec _spec;
  late final Ticker _ticker;
  bool _playing = true;
  double _phase = 0.0;
  int _activeCue = 0;

  @override
  void initState() {
    super.initState();
    _spec = ProblemVisualizerEngine.parsePrompt(_promptController.text);
    _ticker = createTicker((elapsed) {
      if (!_playing || !mounted) return;
      setState(() {
        _phase = (elapsed.inMilliseconds / 1800.0) % 1.0;
        _activeCue = (_phase * _spec.videoCues.length)
            .floor()
            .clamp(0, _spec.videoCues.length - 1);
      });
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _promptController.dispose();
    super.dispose();
  }

  void _generate() {
    setState(() {
      _spec = ProblemVisualizerEngine.parsePrompt(_promptController.text);
      _phase = 0.0;
      _activeCue = 0;
      _playing = true;
    });
  }

  Map<String, dynamic> _buildVisualPayload() => <String, dynamic>{
        'id': 'visual_${DateTime.now().millisecondsSinceEpoch}',
        'title': 'Visual: ${_spec.topic.name}',
        'body': '${_spec.prompt}\n${_spec.summaryEquation}',
        'visualBlock': <String, dynamic>{
          'kind': 'problem_simulation',
          'label': _spec.summaryEquation,
          'formula': _spec.summaryEquation,
          'spec': _spec.toJson(),
        },
      };

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          'Problem & Sentence → Simulation / Video Storyboard',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _promptController,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Enter a physics problem or classroom statement',
            hintText:
                'e.g., A 5 kg block slides down a 30 degree incline with friction 0.2',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            FilledButton.icon(
              onPressed: _generate,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Generate Visual'),
            ),
            OutlinedButton.icon(
              onPressed: () => setState(() => _playing = !_playing),
              icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
              label: Text(_playing ? 'Pause Video' : 'Play Video'),
            ),
            if (widget.canEdit) ...<Widget>[
              OutlinedButton.icon(
                onPressed: () => widget.onSendToPages(_buildVisualPayload()),
                icon: const Icon(Icons.article_outlined),
                label: const Text('Save to Pages'),
              ),
              FilledButton.tonalIcon(
                onPressed: () => widget.onSendToSlides(_buildVisualPayload()),
                icon: const Icon(Icons.slideshow_outlined),
                label: const Text('Send to Slides'),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Card(
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: 250,
            width: double.infinity,
            child: CustomPaint(
              painter: _ProblemSimulationPainter(
                spec: _spec,
                phase: _phase,
                colorScheme: Theme.of(context).colorScheme,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _spec.summaryEquation,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        ...List<Widget>.generate(_spec.videoCues.length, (i) {
          final selected = i == _activeCue;
          return Card(
            color: selected
                ? Theme.of(context).colorScheme.primaryContainer
                : null,
            child: ListTile(
              dense: true,
              leading: Icon(
                selected ? Icons.videocam : Icons.movie_creation_outlined,
              ),
              title: Text(_spec.videoCues[i]),
            ),
          );
        }),
      ],
    );
  }
}

class _ProblemSimulationPainter extends CustomPainter {
  final ProblemVisualSpec spec;
  final double phase;
  final ColorScheme colorScheme;

  const _ProblemSimulationPainter({
    required this.spec,
    required this.phase,
    required this.colorScheme,
  });

  void _drawArrow(
    Canvas canvas,
    Offset start,
    double angle,
    double length,
    Color color,
    String label,
  ) {
    final end = Offset(
      start.dx + math.cos(angle) * length,
      start.dy + math.sin(angle) * length,
    );
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawLine(start, end, paint);

    const headLen = 10.0;
    const headAngle = 0.45;
    final p1 = Offset(
      end.dx - headLen * math.cos(angle - headAngle),
      end.dy - headLen * math.sin(angle - headAngle),
    );
    final p2 = Offset(
      end.dx - headLen * math.cos(angle + headAngle),
      end.dy - headLen * math.sin(angle + headAngle),
    );
    final head = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..close();
    canvas.drawPath(head, Paint()..color = color);

    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, end + const Offset(4, -6));
  }

  Color _colorForKind(String kind) {
    switch (kind) {
      case 'gravity':
        return Colors.redAccent;
      case 'normal':
        return Colors.teal;
      case 'parallel':
        return Colors.orange;
      case 'friction':
        return Colors.purple;
      case 'velocity':
      default:
        return colorScheme.primary;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = colorScheme.surfaceContainerLow;
    canvas.drawRect(Offset.zero & size, bg);

    if (spec.topic == VisualTopic.inclinedPlane) {
      final theta = (spec.angleDeg.clamp(5, 60)) * math.pi / 180.0;
      final baseStart = Offset(28, size.height - 32);
      final run = math.min(size.width - 70, 260.0);
      final rise = math.min(size.height - 85, run * math.tan(theta));
      final topPoint = Offset(baseStart.dx, baseStart.dy - rise);
      final rightPoint = Offset(baseStart.dx + run, baseStart.dy);

      final ramp = Path()
        ..moveTo(topPoint.dx, topPoint.dy)
        ..lineTo(rightPoint.dx, rightPoint.dy)
        ..lineTo(baseStart.dx, baseStart.dy)
        ..close();
      canvas.drawPath(
        ramp,
        Paint()..color = colorScheme.secondaryContainer,
      );

      final t = 0.2 + 0.55 * phase;
      final blockCenter = Offset(
        topPoint.dx + (rightPoint.dx - topPoint.dx) * t,
        topPoint.dy + (rightPoint.dy - topPoint.dy) * t,
      );

      canvas.save();
      canvas.translate(blockCenter.dx, blockCenter.dy);
      canvas.rotate(theta);
      const boxSize = 28.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: boxSize, height: boxSize),
          const Radius.circular(4),
        ),
        Paint()..color = colorScheme.primary,
      );
      canvas.restore();

      for (final arrow in spec.arrows) {
        final len = (arrow.magnitude * 1.4).clamp(32.0, 92.0);
        _drawArrow(
          canvas,
          blockCenter,
          arrow.angleRad,
          len,
          _colorForKind(arrow.kind),
          arrow.label,
        );
      }
      return;
    }

    final center = Offset(size.width * 0.22, size.height * 0.5);
    final animatedX = center.dx + phase * (size.width * 0.45);
    final animatedY = spec.topic == VisualTopic.oscillation
        ? center.dy + math.sin(phase * 2 * math.pi) * 48
        : spec.topic == VisualTopic.projectile
            ? size.height * 0.72 -
                math.sin(phase * math.pi) * (size.height * 0.48)
            : center.dy;
    final pos = Offset(animatedX, animatedY);

    canvas.drawCircle(pos, 14, Paint()..color = colorScheme.primary);
    for (final arrow in spec.arrows) {
      final len = (arrow.magnitude * 1.1).clamp(36.0, 96.0);
      _drawArrow(
        canvas,
        pos,
        arrow.angleRad,
        len,
        _colorForKind(arrow.kind),
        arrow.label,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ProblemSimulationPainter oldDelegate) {
    return oldDelegate.spec != spec ||
        oldDelegate.phase != phase ||
        oldDelegate.colorScheme != colorScheme;
  }
}
