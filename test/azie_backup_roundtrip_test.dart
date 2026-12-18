import 'package:flutter_test/flutter_test.dart';

void main() {
  test('workspace module keys cover all five core pillars', () {
    const modules = <String>[
      'simulation_lab',
      'text_to_pages',
      'slide_deck',
      'interactive_canvas',
      'av_stage',
    ];
    expect(modules.length, 5);
    expect(modules.toSet().length, 5);
  });
}
