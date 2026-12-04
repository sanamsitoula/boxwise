import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/app_state.dart';
import '../../widgets/buttons.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/numbered_box_icon.dart';

/// Home screen: list of moves, or first-run empty state (strategy §6 flow 1).
class MoveListScreen extends StatelessWidget {
  const MoveListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const NumberedBoxMotif(size: 30, showMagnifier: true),
            const SizedBox(width: 10),
            const Text('BoxWise'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'New move',
            onPressed: () => _showCreateDialog(context),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, app, _) {
          final moves = app.moves;
          if (moves.isEmpty) {
            return EmptyState(
              icon: Icons.home_work_outlined,
              title: 'Start your first move',
              message:
                  'Create a move, add rooms, then snap your boxes before you '
                  'seal them. You\'ll always know what\'s inside.',
              actionLabel: 'Start a move',
              onAction: () => _showCreateDialog(context),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: moves.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final move = moves[i];
              return PressScale(
                child: Card(
                  child: ListTile(
                    onTap: () async {
                      await app.selectMove(move.id);
                      if (context.mounted) context.go('/move');
                    },
                    onLongPress: () =>
                        _confirmDelete(context, move.id, move.title),
                    leading: const NumberedBoxMotif(
                      size: 44,
                      showMagnifier: false,
                    ),
                    title: Text(
                      move.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(move.subtitle),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('New move'),
      ),
    );
  }

  void _showCreateDialog(BuildContext context) {
    final controller = TextEditingController();
    var creating = false;
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setS) {
            Future<void> doCreate() async {
              final title = controller.text.trim();
              if (title.isEmpty) return;
              setS(() => creating = true);
              await context.read<AppState>().addMove(title);
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              if (context.mounted) context.go('/move');
            }

            return AlertDialog(
              title: const Text('Start a move'),
              content: TextField(
                controller: controller,
                autofocus: true,
                enabled: !creating,
                decoration: const InputDecoration(
                  hintText: 'e.g. Apartment → New House, July 2026',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => doCreate(),
              ),
              actions: [
                TertiaryButton(
                  label: 'Cancel',
                  onPressed: creating ? null : () => Navigator.of(ctx).pop(),
                ),
                PrimaryButton(
                  label: 'Create',
                  isLoading: creating,
                  onPressed: doCreate,
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, String id, String title) {
    var deleting = false;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Delete move?'),
          content: Text(
            'This permanently removes "$title" and all of its rooms and boxes.',
          ),
          actions: [
            TertiaryButton(
              label: 'Cancel',
              onPressed: deleting ? null : () => Navigator.of(ctx).pop(),
            ),
            DestructiveButton(
              label: 'Delete',
              isLoading: deleting,
              onPressed: () async {
                setS(() => deleting = true);
                await context.read<AppState>().deleteMove(id);
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
