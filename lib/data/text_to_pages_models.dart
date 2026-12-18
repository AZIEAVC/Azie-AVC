enum PageBlockType {
  heading,
  paragraph,
  formula,
  chart,
  freeBodyDiagram,
}

class FreeBodyVector {
  final String label;
  final String amharicLabel;
  final double magnitudeN;
  final double angleDeg;

  const FreeBodyVector({
    required this.label,
    this.amharicLabel = '',
    required this.magnitudeN,
    required this.angleDeg,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'label': label,
        'amharicLabel': amharicLabel,
        'magnitudeN': magnitudeN,
        'angleDeg': angleDeg,
      };

  factory FreeBodyVector.fromJson(Map<String, dynamic> json) => FreeBodyVector(
        label: json['label'] as String? ?? 'F',
        amharicLabel: json['amharicLabel'] as String? ?? '',
        magnitudeN: (json['magnitudeN'] as num?)?.toDouble() ?? 0.0,
        angleDeg: (json['angleDeg'] as num?)?.toDouble() ?? 0.0,
      );
}

class PageBlock {
  final String id;
  final PageBlockType type;
  final String content;
  final List<FreeBodyVector> vectors;
  final Map<String, dynamic> metadata;

  const PageBlock({
    required this.id,
    required this.type,
    required this.content,
    this.vectors = const <FreeBodyVector>[],
    this.metadata = const <String, dynamic>{},
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'type': type.name,
        'content': content,
        'vectors': vectors.map((v) => v.toJson()).toList(),
        'metadata': metadata,
      };

  factory PageBlock.fromJson(Map<String, dynamic> json) {
    final rawType = json['type'] as String? ?? 'paragraph';
    final type = PageBlockType.values.firstWhere(
      (t) => t.name == rawType,
      orElse: () => PageBlockType.paragraph,
    );
    final rawVectors = json['vectors'] as List<dynamic>? ?? const <dynamic>[];
    return PageBlock(
      id: json['id'] as String? ?? '',
      type: type,
      content: json['content'] as String? ?? '',
      vectors: rawVectors
          .whereType()
          .map((m) => FreeBodyVector.fromJson(Map<String, dynamic>.from(m)))
          .toList(),
      metadata: json['metadata'] is Map
          ? Map<String, dynamic>.from(json['metadata'] as Map)
          : const <String, dynamic>{},
    );
  }
}

class TextToPagesDocument {
  final String documentId;
  final String title;
  final String author;
  final List<PageBlock> blocks;

  const TextToPagesDocument({
    required this.documentId,
    required this.title,
    this.author = 'Azanaw Eskeziaw Alemneh',
    this.blocks = const <PageBlock>[],
  });

  Map<String, dynamic> toModulePatch() => <String, dynamic>{
        'documentId': documentId,
        'documentTitle': title,
        'author': author,
        'blocks': blocks.map((b) => b.toJson()).toList(),
      };

  factory TextToPagesDocument.fromModuleMap(Map<String, dynamic> map) {
    final rawBlocks = map['blocks'] as List<dynamic>? ?? const <dynamic>[];
    return TextToPagesDocument(
      documentId: map['documentId'] as String? ?? 'doc-1',
      title: map['documentTitle'] as String? ?? 'Untitled Notes',
      author: map['author'] as String? ?? 'Azanaw Eskeziaw Alemneh',
      blocks: rawBlocks
          .whereType()
          .map((m) => PageBlock.fromJson(Map<String, dynamic>.from(m)))
          .toList(),
    );
  }
}
