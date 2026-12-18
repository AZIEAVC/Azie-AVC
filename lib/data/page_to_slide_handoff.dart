class PageToSlideHandoff {
  const PageToSlideHandoff._();

  static Map<String, dynamic> pageToSlide(
    Map<dynamic, dynamic> page, {
    int slideIndex = 0,
  }) {
    final normalizedPage = page.map(
      (key, value) => MapEntry<String, dynamic>(key.toString(), _cloneValue(value)),
    );

    final rawTitle = normalizedPage['title']?.toString().trim() ?? '';
    final title = rawTitle.isNotEmpty ? rawTitle : 'Slide ${slideIndex + 1}';

    final body = _extractBody(normalizedPage);
    final visualBlock = _extractVisualBlock(normalizedPage);

    return <String, dynamic>{
      'id': normalizedPage['id']?.toString() ?? 'slide_${slideIndex + 1}',
      'order': slideIndex,
      'sourcePageId': normalizedPage['id']?.toString() ?? 'page_${slideIndex + 1}',
      'title': title,
      'body': body,
      'visualBlock': visualBlock,
    };
  }

  static List<Map<String, dynamic> pagesToSlides(List<Map<String, dynamic> pages) {
    return <Map<String, dynamic><Map<String, dynamic>[]
      for (var i = 0; i < pages.length; i++) pageToSlide(pages[i], slideIndex: i),
    ];
  }

  static String _extractBody(Map<String, dynamic> page) {
    for (final key in const <String<Map<String, dynamic><Map<String, dynamic>[]'body', 'content', 'text', 'markdown']) {
      final value = page[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
      if (value is List) {
        final lines = value
            .map((item) => item?.toString().trim() ?? '')
            .where((line) => line.isNotEmpty)
            .toList();
        if (lines.isNotEmpty) {
          return lines.join('\n');
        }
      }
    }
    return '';
  }

  static Map<String, dynamic>? _extractVisualBlock(Map<String, dynamic> page) {
    final existing = page['visualBlock'] ?? page['visual_block'] ?? page['diagram'];
    if (existing is Map) {
      final map = existing.map(
        (key, value) => MapEntry<String, dynamic>(key.toString(), _cloneValue(value)),
      );
      final label = map['label']?.toString().trim() ??
          map['title']?.toString().trim() ??
          'Visual Block';
      final kind = map['kind']?.toString().trim().isNotEmpty == true
          ? map['kind'].toString().trim()
          : 'diagram';
      final formula = map['formula']?.toString().trim() ??
          page['formula']?.toString().trim() ??
          '';

      return <String, dynamic>{
        ...map,
        'kind': kind,
        'label': label,
        'formula': formula,
        'hasVisual': true,
      };
    }

    final visualLabel = page['visualLabel']?.toString().trim() ??
        page['visual_label']?.toString().trim() ??
        '';
    final formula = page['formula']?.toString().trim() ?? '';

    if (visualLabel.isEmpty && formula.isEmpty) {
      return null;
    }

    return <String, dynamic>{
      'kind': visualLabel.isNotEmpty ? 'diagram' : 'formula',
      'label': visualLabel.isNotEmpty ? visualLabel : 'Formula Block',
      'formula': formula,
      'hasVisual': true,
    };
  }

  static dynamic _cloneValue(dynamic value) {
    if (value is Map) {
      return value.map(
        (key, val) => MapEntry<String, dynamic>(key.toString(), _cloneValue(val)),
      );
    }
    if (value is List) {
      return value.map(_cloneValue).toList();
    }
    return value;
  }
}
