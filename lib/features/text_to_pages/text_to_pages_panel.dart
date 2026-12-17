import 'package:flutter/material.dart';
import 'package:azie_avc/core/persistence/workspace_store.dart';

class TextToPagesPanel extends StatefulWidget {
  const TextToPagesPanel({super.key, required this.store, this.moduleKey = 'text_to_pages'});
  final WorkspaceStore store;
  final String moduleKey;
  @override State<TextToPagesPanel> createState() => _TextToPagesPanelState();
}

class _TextToPagesPanelState extends State<TextToPagesPanel> {
  final TextEditingController _ctrl = TextEditingController();
  int _page = 0; double _scale = 1.0; bool _diagrams = true; bool _loading = true;
  List<String> _pages = const [];

  @override void initState() { super.initState(); _load(); }
  @override void dispose() { _ctrl.dispose(); super.dispose(); }

  Future<void> _load() async {
    final ws = await widget.store.loadWorkspace();
    final raw = ws['modules']; final mod = raw is Map ? raw[widget.moduleKey] : null;
    if (mod is Map && mounted) {
      final txt = (mod['sourceText'] as String?) ?? '';
      final sc = ((mod['fontScale'] as num?) ?? 1.0).toDouble();
      final diag = (mod['includeDiagrams'] as bool?) ?? true;
      final saved = (mod['pages'] as List?)?.map((e) => e.toString()).toList() ?? const <String>[];
      final pgs = saved.isNotEmpty ? saved : _paginate(txt, sc);
      final idx = ((mod['currentPage'] as int?) ?? 0).clamp(0, pgs.isEmpty ? 0 : pgs.length - 1);
      setState(() { _ctrl.text = txt; _scale = sc; _diagrams = diag; _pages = pgs; _page = idx; _loading = false; });
    } else if (mounted) { setState(() => _loading = false); }
  }

  List<String> _paginate(String raw, double sc) {
    final s = raw.trim(); if (s.isEmpty) return const [];
    final cap = (420 / sc.clamp(0.7, 1.8)).round().clamp(160, 700);
    final out = <String>[];
    for (var i = 0; i < s.length; i += cap) {
      final end = (i + cap < s.length) ? i + cap : s.length;
      out.add(s.substring(i, end).trim());
    }
    return out;
  }

  Future<void> _save({int? nextPage}) async {
    final pgs = _paginate(_ctrl.text, _scale);
    final idx = (nextPage ?? _page).clamp(0, pgs.isEmpty ? 0 : pgs.length - 1);
    setState(() { _pages = pgs; _page = idx; });
    await widget.store.updateModuleState(widget.moduleKey, Map<String, dynamic>.from({'sourceText': _ctrl.text, 'currentPage': _page, 'fontScale': _scale, 'includeDiagrams': _diagrams, 'pages': _pages}));
  }

  @override Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final body = _pages.isNotEmpty && _page < _pages.length ? _pages[_page] : 'No pages yet.';
    final hasDiag = _diagrams && (body.toLowerCase().contains('diagram') || body.toLowerCase().contains('free-body'));
    return ListView(padding: const EdgeInsets.all(16), children: [
      TextField(controller: _ctrl, maxLines: 4, decoration: const InputDecoration(labelText: 'Source Text', border: OutlineInputBorder()), onChanged: (_) => _save()),
      Slider(value: _scale.clamp(0.8, 1.5), min: 0.8, max: 1.5, onChanged: (v) => setState(() => _scale = v), onChangeEnd: (_) => _save()),
      SwitchListTile(title: const Text('Diagram Callouts'), value: _diagrams, onChanged: (v) { setState(() => _diagrams = v); _save(); }),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(_pages.isEmpty ? 'Page 0/0' : 'Page ${_page + 1}/${_pages.length}'),
        Row(children: [
          IconButton(icon: const Icon(Icons.chevron_left), onPressed: _page > 0 ? () => _save(nextPage: _page - 1) : null),
          IconButton(icon: const Icon(Icons.chevron_right), onPressed: _page + 1 < _pages.length ? () => _save(nextPage: _page + 1) : null),
        ]),
      ]),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (hasDiag) const Padding(padding: EdgeInsets.only(bottom: 8), child: Chip(label: Text('Diagram Callout'))),
        Text(body, style: TextStyle(fontSize: 15 * _scale)),
      ]))),
    ]);
  }
}
