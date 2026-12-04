import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../data/models/room.dart';
import '../../providers/app_state.dart';
import '../../widgets/buttons.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';

/// Dashboard for the selected move (strategy §6 flows 1, 5): search entry,
/// quick actions, and a photo-album style grid of rooms.
class MoveDetailScreen extends StatelessWidget {
  const MoveDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        leading: IconButton(
          tooltip: 'Moves',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        title: Consumer<AppState>(
          builder: (context, app, _) => Text(app.selectedMove?.title ?? 'Move'),
        ),
        actions: [
          IconButton(
            tooltip: 'Search',
            onPressed: () => context.go('/move/search'),
            icon: const Icon(Icons.search),
          ),
          PopupMenuButton<String>(
            onSelected: (v) => _onMenu(context, v),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'rename', child: Text('Rename move')),
              const PopupMenuItem(value: 'delete', child: Text('Delete move')),
            ],
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, app, _) {
          return CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              SliverToBoxAdapter(
                child: _SearchEntry(onTap: () => context.go('/move/search')),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.local_shipping_outlined,
                          title: 'Move-day mode',
                          subtitle: 'Track loading & unloading',
                          onTap: () => context.go('/move/move-day'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.checklist,
                          title: 'Checklist',
                          subtitle: 'Pre-move tasks',
                          onTap: () => context.go('/move/checklist'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Rooms',
                  subtitle:
                      '${app.rooms.length} room${app.rooms.length == 1 ? '' : 's'} · '
                      '${app.boxes.length} box${app.boxes.length == 1 ? '' : 'es'}',
                  actionLabel: 'Add room',
                  onAction: () => _showAddRoom(context),
                ),
              ),
              if (app.rooms.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.meeting_room_outlined,
                    title: 'Add your first room',
                    message:
                        'Rooms organize your boxes — Kitchen, Bedroom, '
                        'Living Room… Add one to start packing.',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.05,
                        ),
                    delegate: SliverChildBuilderDelegate((context, i) {
                      final room = app.rooms[i];
                      final count = app.boxCountForRoom(room.id);
                      return _RoomCard(
                        room: room,
                        boxCount: count,
                        onTap: () => context.go('/move/rooms/${room.id}'),
                        onLongPress: () => _confirmDeleteRoom(context, room),
                      );
                    }, childCount: app.rooms.length),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: Consumer<AppState>(
        builder: (context, app, _) => app.rooms.isEmpty
            ? const SizedBox.shrink()
            : FloatingActionButton.extended(
                onPressed: () => context.go('/move/add-box'),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Add box'),
              ),
      ),
    );
  }

  void _onMenu(BuildContext context, String value) {
    final app = context.read<AppState>();
    if (value == 'rename') {
      _showRename(context, app.selectedMove?.id, app.selectedMove?.title ?? '');
    } else if (value == 'delete') {
      _confirmDeleteMove(
        context,
        app.selectedMove?.id,
        app.selectedMove?.title ?? 'this move',
      );
    }
  }

  void _showRename(BuildContext context, String? id, String current) {
    if (id == null) return;
    final controller = TextEditingController(text: current);
    var saving = false;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Rename move'),
          content: TextField(
            controller: controller,
            autofocus: true,
            enabled: !saving,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          actions: [
            TertiaryButton(
              label: 'Cancel',
              onPressed: saving ? null : () => Navigator.of(ctx).pop(),
            ),
            PrimaryButton(
              label: 'Save',
              isLoading: saving,
              onPressed: () async {
                final t = controller.text.trim();
                if (t.isEmpty) return;
                setS(() => saving = true);
                final app = context.read<AppState>();
                final move = app.selectedMove;
                if (move != null) {
                  await app.updateMove(move.copyWith(title: t));
                }
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteMove(BuildContext context, String? id, String title) {
    if (id == null) return;
    var deleting = false;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Delete move?'),
          content: Text(
            'This permanently removes "$title" and all its rooms '
            'and boxes.',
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
                if (context.mounted) context.go('/');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteRoom(BuildContext context, Room room) {
    var deleting = false;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Delete room?'),
          content: Text('This removes "${room.name}" and all boxes inside it.'),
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
                await context.read<AppState>().deleteRoom(room.id);
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddRoom(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add a room',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: RoomPresets.defaults.map((p) {
                    return ActionChip(
                      avatar: Icon(p.icon, size: 18),
                      label: Text(p.name),
                      onPressed: () async {
                        Navigator.of(ctx).pop();
                        await context.read<AppState>().addRoom(p.name, p.icon);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const _DividerWithText('or create a custom room'),
                const SizedBox(height: 12),
                _CustomRoomField(
                  onAdd: (name, icon) async {
                    Navigator.of(ctx).pop();
                    await context.read<AppState>().addRoom(name, icon);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CustomRoomField extends StatefulWidget {
  const _CustomRoomField({required this.onAdd});
  final Future<void> Function(String name, IconData icon) onAdd;

  @override
  State<_CustomRoomField> createState() => _CustomRoomFieldState();
}

class _CustomRoomFieldState extends State<_CustomRoomField> {
  final _controller = TextEditingController();
  IconData _icon = Icons.label_outline;
  static const _icons = [
    Icons.label_outline,
    Icons.chair_outlined,
    Icons.weekend_outlined,
    Icons.kitchen,
    Icons.bed_outlined,
    Icons.toys_outlined,
    Icons.yard_outlined,
    Icons.deck_outlined,
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        PopupMenuButton<IconData>(
          tooltip: 'Choose icon',
          icon: Icon(_icon),
          onSelected: (i) => setState(() => _icon = i),
          itemBuilder: (_) => _icons
              .map((i) => PopupMenuItem(value: i, child: Icon(i)))
              .toList(),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: _controller,
            decoration: const InputDecoration(
              hintText: 'Room name',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            textCapitalization: TextCapitalization.words,
          ),
        ),
        const SizedBox(width: 8),
        PrimaryButton(
          label: 'Add',
          size: BoxWiseButtonSize.compact,
          onPressed: () {
            final name = _controller.text.trim();
            if (name.isEmpty) return;
            widget.onAdd(name, _icon);
          },
        ),
      ],
    );
  }
}

class _DividerWithText extends StatelessWidget {
  const _DividerWithText(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

class _SearchEntry extends StatelessWidget {
  const _SearchEntry({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: PressScale(
        child: Material(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: scheme.outline),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search,
                    color: scheme.onSurface.withValues(alpha: 0.5),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Search every box…',
                    style: TextStyle(
                      color: scheme.onSurface.withValues(alpha: 0.5),
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PressScale(
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: scheme.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: scheme.primary),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({
    required this.room,
    required this.boxCount,
    required this.onTap,
    required this.onLongPress,
  });

  final Room room;
  final int boxCount;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PressScale(
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: scheme.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(room.icon, color: scheme.primary, size: 22),
                    ),
                    const Spacer(),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  room.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                Text(
                  '$boxCount box${boxCount == 1 ? '' : 'es'}',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
