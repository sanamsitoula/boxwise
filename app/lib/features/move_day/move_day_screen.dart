import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/models/box.dart';
import '../../data/models/box_status.dart';
import '../../providers/app_state.dart';
import '../../widgets/buttons.dart';
import '../../widgets/empty_state.dart';

/// Move-day mode (strategy §6 flow 6): a simplified view for the day of the
/// move itself — track every box by room as it's loaded and unloaded, with a
/// progress indicator per room.
class MoveDayScreen extends StatelessWidget {
  const MoveDayScreen({super.key});

  BoxStatus _next(BoxStatus s) {
    switch (s) {
      case BoxStatus.packed:
        return BoxStatus.inTransit;
      case BoxStatus.inTransit:
        return BoxStatus.unpacked;
      case BoxStatus.unpacked:
        return BoxStatus.packed;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/move'),
        ),
        title: const Text('Move-day mode'),
      ),
      body: Consumer<AppState>(
        builder: (context, app, _) {
          if (app.boxes.isEmpty) {
            return EmptyState(
              icon: Icons.local_shipping_outlined,
              title: 'Nothing to track yet',
              message:
                  'Add some boxes first, then come back on moving day to '
                  'check them off as they\'re loaded and unloaded.',
            );
          }

          final total = app.boxes.length;
          final loaded = app.boxes
              .where((b) => b.status != BoxStatus.packed)
              .length;
          final delivered = app.boxes
              .where((b) => b.status == BoxStatus.unpacked)
              .length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              _OverallProgress(
                total: total,
                loaded: loaded,
                delivered: delivered,
              ),
              const SizedBox(height: 16),
              ...app.rooms.map((room) {
                final boxes = app.boxesInRoom(room.id);
                if (boxes.isEmpty) return const SizedBox.shrink();
                return _RoomSection(
                  name: room.name,
                  icon: room.icon,
                  boxes: boxes,
                  onCycle: (b) => app.setBoxStatus(b, _next(b.status)),
                  onOpen: (b) => context.go('/move/box/${b.id}'),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _OverallProgress extends StatelessWidget {
  const _OverallProgress({
    required this.total,
    required this.loaded,
    required this.delivered,
  });

  final int total;
  final int loaded;
  final int delivered;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final deliveredFrac = total == 0 ? 0.0 : delivered / total;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_shipping, color: scheme.primary),
              const SizedBox(width: 8),
              Text(
                'Overall progress',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const Spacer(),
              Text(
                '$delivered / $total unpacked',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: deliveredFrac,
              minHeight: 10,
              backgroundColor: scheme.surfaceContainerHighest,
              color: scheme.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$loaded / $total loaded onto the truck',
            style: TextStyle(
              fontSize: 12,
              color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomSection extends StatelessWidget {
  const _RoomSection({
    required this.name,
    required this.icon,
    required this.boxes,
    required this.onCycle,
    required this.onOpen,
  });

  final String name;
  final IconData icon;
  final List<BoxItem> boxes;
  final ValueChanged<BoxItem> onCycle;
  final ValueChanged<BoxItem> onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final delivered = boxes.where((b) => b.status == BoxStatus.unpacked).length;
    final frac = boxes.isEmpty ? 0.0 : delivered / boxes.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 6),
          child: Row(
            children: [
              Icon(icon, size: 18, color: scheme.onSurface),
              const SizedBox(width: 6),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: frac,
                    minHeight: 6,
                    backgroundColor: scheme.surfaceContainerHigh,
                    color: BoxStatus.unpacked.color,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$delivered/${boxes.length}',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
        ...boxes.map(
          (b) => _MoveDayBoxRow(
            box: b,
            onCycle: () => onCycle(b),
            onOpen: () => onOpen(b),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _MoveDayBoxRow extends StatelessWidget {
  const _MoveDayBoxRow({
    required this.box,
    required this.onCycle,
    required this.onOpen,
  });

  final BoxItem box;
  final VoidCallback onCycle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: PressScale(
        child: Material(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onOpen,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: scheme.outline),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          box.label,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        if (box.contents.isNotEmpty)
                          Text(
                            box.contentsPreview,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: scheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _CycleButton(status: box.status, onTap: onCycle),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CycleButton extends StatelessWidget {
  const _CycleButton({required this.status, required this.onTap});
  final BoxStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: status.color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: status.color.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(status.icon, size: 14, color: status.color),
              const SizedBox(width: 4),
              Text(
                status.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: status.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
