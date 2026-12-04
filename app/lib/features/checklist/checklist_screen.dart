import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../providers/app_state.dart';

/// Secondary pre-move checklist (strategy §6 flow 7). Kept deliberately
/// secondary to the box-tracking loop. Persisted per move in a Hive box.
class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  final _items = <_ChecklistItem>[];
  final _controller = TextEditingController();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final moveId = context.read<AppState>().selectedMoveId;
    if (moveId == null) {
      setState(() => _loading = false);
      return;
    }
    final box = await Hive.openBox('checklists');
    final raw = box.get(moveId);
    if (raw is List && raw.isNotEmpty) {
      _items
        ..clear()
        ..addAll(
          raw
              .whereType<Map>()
              .map(_ChecklistItem.fromMap)
              .where((e) => e.text.isNotEmpty),
        );
    } else {
      // first open: seed with default pre-move tasks
      _items
        ..clear()
        ..addAll(
          ChecklistPresets.defaults.map(
            (t) => _ChecklistItem(id: BoxWiseUtils.newId('ck'), text: t),
          ),
        );
      await box.put(moveId, _items.map((e) => e.toMap()).toList());
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _persist() async {
    final moveId = context.read<AppState>().selectedMoveId;
    if (moveId == null) return;
    final box = await Hive.openBox('checklists');
    await box.put(moveId, _items.map((e) => e.toMap()).toList());
  }

  void _toggle(_ChecklistItem item) {
    setState(() => item.done = !item.done);
    _persist();
  }

  void _add() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _items.insert(
        0,
        _ChecklistItem(id: BoxWiseUtils.newId('ck'), text: text),
      );
    });
    _controller.clear();
    _persist();
  }

  void _delete(_ChecklistItem item) {
    setState(() => _items.remove(item));
    _persist();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final done = _items.where((e) => e.done).length;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/move'),
        ),
        title: const Text('Checklist'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.checklist, color: BrandColors.teal),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '$done of ${_items.length} done',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ..._items.map(
                  (item) => _ChecklistTile(
                    item: item,
                    onToggle: () => _toggle(item),
                    onDelete: () => _delete(item),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: 'Add a task…',
              prefixIcon: const Icon(Icons.add),
              suffixIcon: IconButton(
                icon: const Icon(Icons.check_circle_outline),
                onPressed: _add,
              ),
              filled: true,
            ),
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => _add(),
          ),
        ),
      ),
    );
  }
}

class _ChecklistTile extends StatelessWidget {
  const _ChecklistTile({
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  final _ChecklistItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: IconButton(
        icon: Icon(
          item.done ? Icons.check_circle : Icons.radio_button_unchecked,
          color: item.done ? BrandColors.teal : null,
        ),
        onPressed: onToggle,
      ),
      title: Text(
        item.text,
        style: TextStyle(
          decoration: item.done ? TextDecoration.lineThrough : null,
          color: item.done
              ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)
              : null,
        ),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.close, size: 18),
        onPressed: onDelete,
        tooltip: 'Remove',
      ),
      onTap: onToggle,
    );
  }
}

class _ChecklistItem {
  _ChecklistItem({required this.id, required this.text, this.done = false});

  final String id;
  final String text;
  bool done;

  Map<String, dynamic> toMap() => {'id': id, 'text': text, 'done': done};

  static _ChecklistItem fromMap(Map m) => _ChecklistItem(
    id: m['id'] as String? ?? '',
    text: m['text'] as String? ?? '',
    done: m['done'] as bool? ?? false,
  );
}
