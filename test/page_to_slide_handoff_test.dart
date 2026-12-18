import 'package:azie_avc/data/page_to_slide_handoff.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PageToSlideHandoff', () {
    test('preserves title, body, and structured visualBlock metadata', () {
      final page = <String, dynamic>{
        'id': 'page_kinematics_1',
        'title': 'Uniformly Accelerated Motion',
        'body': 'Displacement s = ut + 0.5at^2 for constant acceleration a.',
        'visualBlock': <String, dynamic>{
          'kind': 'free_body_diagram',
          'label': 'Inclined Plane Free-Body Diagram',
          'formula': 'F_net = mg sin(theta) - f',
          'notes': 'Show normal force N perpendicular to incline',
        },
      };

      final slide = PageToSlideHandoff.pageToSlide(page, slideIndex: 0);

      expect(slide['title'], 'Uniformly Accelerated Motion');
      expect(
        slide['body'],
        'Displacement s = ut + 0.5at^2 for constant acceleration a.',
      );
      expect(slide['sourcePageId'], 'page_kinematics_1');
      expect(slide['order'], 0);

      final visualBlock = slide['visualBlock'] as Map<String, dynamic>?;
      expect(visualBlock, isNotNull);
      expect(visualBlock!['kind'], 'free_body_diagram');
      expect(visualBlock['label'], 'Inclined Plane Free-Body Diagram');
      expect(visualBlock['formula'], 'F_net = mg sin(theta) - f');
      expect(visualBlock['notes'], 'Show normal force N perpendicular to incline');
      expect(visualBlock['hasVisual'], isTrue);
    });

    test('synthesizes visualBlock from visualLabel and formula fields', () {
      final page = <String, dynamic>{
        'id': 'page_waves_2',
        'title': 'Standing Waves on a String',
        'content': <String>['Fundamental frequency f1 = v / (2L)', 'Nodes at both ends'],
        'visualLabel': 'Harmonic Mode n=2',
        'formula': 'v = f * lambda',
      };

      final slide = PageToSlideHandoff.pageToSlide(page, slideIndex: 1);

      expect(slide['title'], 'Standing Waves on a String');
      expect(
        slide['body'],
        'Fundamental frequency f1 = v / (2L)\nNodes at both ends',
      );
      expect(
        slide['visualBlock'],
        <String, dynamic>{
          'kind': 'diagram',
          'label': 'Harmonic Mode n=2',
          'formula': 'v = f * lambda',
          'hasVisual': true,
        },
      );
    });

    test('handles pages without visual blocks and converts ordered page lists', () {
      final slides = PageToSlideHandoff.pagesToSlides(<Map<String, dynamic>[]<String, dynamic>{
          'id': 'p1',
          'title': 'Intro',
          'body': 'Overview notes',
        },
        <String, dynamic>{
          'id': 'p2',
          'body': 'Fallback title check',
          'visualBlock': <String, dynamic>{
            'label': 'Circuit Schematic',
          },
        },
      ]);

      expect(slides.length, 2);
      expect(slides[0]['visualBlock'], isNull);
      expect(slides[1]['title'], 'Slide 2');
      expect((slides[1]['visualBlock'] as Map<String, dynamic>)['label'], 'Circuit Schematic');
    });
  });
}
