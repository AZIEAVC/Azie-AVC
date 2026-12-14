enum WritingStyleMode {
  original,
  studyBullets,
  academicFormal,
  stepByStepLab,
  slideSynopsis,
}

class ContentEnrichments {
  static String transformWritingStyle(String source, WritingStyleMode mode) {
    final clean = source.trim();
    if (clean.isEmpty || mode == WritingStyleMode.original) return source;

    final sentences = clean
        .split(RegExp(r'(?<=[.!?])\s+|\n+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    switch (mode) {
      case WritingStyleMode.original:
        return source;
      case WritingStyleMode.studyBullets:
        return sentences.map((s) => '• $s').join('\n');
      case WritingStyleMode.academicFormal:
        return 'Academic Summary:\n\n${sentences.join(' ')}';
      case WritingStyleMode.stepByStepLab:
        return [
          for (int i = 0; i < sentences.length; i++) 'Step ${i + 1}: ${sentences[i]}',
        ].join('\n');
      case WritingStyleMode.slideSynopsis:
        return sentences.take(5).map((s) => '- $s').join('\n');
    }
  }
}
