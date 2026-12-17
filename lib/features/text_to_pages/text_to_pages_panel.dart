import 'package:flutter/material.dart';
import 'package:azie_avc/core/persistence/workspace_store.dart';

class TextToPagesPanel extends StatefulWidget {
  const TextToPagesPanel({super.key, required this.store, this.moduleKey = 'text_to_pages'});
  final WorkspaceStore store;
  final String moduleKey;
  @override State<TextToPagesPanel> createState() => _TextToPagesPanelState();
}

class _TextToPagesPanelState extends State<TextToPagesPanel> {
  final TextEditingController _editorController = TextEditingController();
  int _currentPage = 0;
  double _fontScale = 1.0;
  bool _includeDiagrams = true;
  List<String> _pages = const [];
  bool _loading = true;

  @override void initState() { super.initState(); _loadSavedState(); }

  @override void dispose() { _editorController.dispose(); super.dispose(); }

  Future<void> _loadSavedState() async {
    final workspace = await widget.store.loadWorkspace();
    final rawModules = workspace['modules'];
    final mod = rawModules is Map ? rawModules[widget.moduleKey] : null;
    if (mod is Map && mounted) {
      final text = (mod['sourceText'] as String?) ?? '';
      final scale = ((mod['fontScale'] as num?) ?? 1.0).toDouble();
      final diagrams = (mod['includeDiagrams'] as bool?) ?? true;
      final savedPages = (mod['pages'] as List?)?.map((e) => e.toString()).toList() ?? const <String>[];
      final computedPages = savedPages.isNotEmpty ? savedPages : _paginate(text, scale);
      final idx = ((mod['currentPage'] as int?) ?? 0).clamp(0, computedPages.isEmpty ? 0 : computedPages.length - 1);
      setState(() { _editorController.text = text; _fontScale = scale; _includeDiagrams = diagrams; _pages = computedPages; _currentPage = idx; _loading = false; });
    } else if (mounted) { setState(() => _loading = false); }
  }

  List<String> _paginate(String raw, double scale) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) return const [];
    final maxChars = (420 / scale.clamp(0.7, 1.8)).round().clamp(160, 700);
    final paragraphs = cleaned.split(RegExp(r'\n\s*\n'));
    final out = <String>[];
    final buf = StringBuffer();
    void flush() { final s = buf.toString().trim(); if (s.isNotEmpty) { out.add(s); buf.clear(); } }
    for (final para in paragraphs) {
      final pTrim = para.trim();
      if (pTrim.isEmpty) continue;
      if (pTrim.length > maxChars) {
        flush();
        for (var i = 0; i < pTrim.length; i += maxChars) {
          final end = (i + maxChars < pTrim.length) ? i + maxChars : pTrim.length;
          out.add(pTrim.substring(i, end).trim());
        }
      } else {
        final nextLen = buf.isEmpty ? pTrim.length : buf.length + 2 + pTrim.length;
        if (nextLen > maxChars) flush();
        if (buf.isNotEmpty) buf.write('\n\n');
        buf.write(pTrim);
      }
    }
    flush();
    return out;
  }

  bool _hasDiagramHint(String pageText) {
    final lower = pageText.toLowerCase();
    return lower.contains('[diagram]') || lower.contains('diagram') || lower.contains('free-body') || lower.contains('graph');
  }

  Future<void> _reflowAndPersist({int? targetPage}) async {
    final nextPages = _paginate(_editorController.text, _fontScale);
    final maxIdx = nextPages.isEmpty ? 0 : nextPages.length - 1;
    final nextIdx = (targetPage ?? _currentPage).clamp(0, maxIdx);
    setState(() { _pages = nextPages; _currentPage = nextIdx; });
    final payload = Map<String, dynamic>.from({
      'sourceText': _editorController.text,
      'currentPage': _currentPage,
      'fontScale': _fontScale,
      'includeDiagrams': _includeDiagrams,
      'pages': _pages,
    });
    await widget.store.updateModuleState(widget.moduleKey, payload);
  }

  @override Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final activeText = _pages.isNotEmpty && _currentPage < _pages.length ? _pages[_currentPage] : 'No pages generated yet.';
    final showDiagramBadge = _includeDiagrams && _pages.isNotEmpty && _hasDiagramHint(activeText);
    return ListView(padding: const EdgeInsets.all(16), children: [
      TextField(controller: _editorController, maxLines: 5, decoration: const InputDecoration(labelText: 'Lesson / Study Source Text', border: OutlineInputBorder()), onChanged: (_) => _reflowAndPersist()),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: Text('Font Scale: ${_fontScale.toStringAsFixed(2)}x')),
        Expanded(child: Slider(value: _fontScale.clamp(0.8, 1.5), min: 0.8, max: 1.5, onChanged: (v) => setState(() => _fontScale = v), onChangeEnd: (_) => _reflowAndPersist())),
      ]),
      SwitchListTile(title: const Text('Highlight Diagram & Free-Body Callouts'), value: _includeDiagrams, onChanged: (v) { setState(() => _includeDiagrams = v); _reflowAndPersist(); }),
      const Divider(height: 24),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(_pages.isEmpty ? 'Page 0 of 0' : 'Page ${_currentPage + 1} of ${_pages.length}'),
        Row(children: [
          IconButton(icon: const Icon(Icons.chevron_left), onPressed: _currentPage > 0 ? () => _reflowAndPersist(targetPage: _currentPage - 1) : null),
          IconButton(icon: const Icon(Icons.chevron_right), onPressed: _currentPage + 1 < _pages.length ? () => _reflowAndPersist(targetPage: _currentPage + 1) : null),
        ]),
      ]),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (showDiagramBadge) const Padding(padding: EdgeInsets.only(bottom: 8), child: Chip(label: Text('Diagram / Free-Body Callout'))),
        Text(activeText, style: TextStyle(fontSize: 15 * _fontScale)),
      ]))),
    ]);
  }
}
