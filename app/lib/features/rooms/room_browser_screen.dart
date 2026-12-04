import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/models/room.dart';
import '../../providers/app_state.dart';
import '../../widgets/box_card.dart';
import '../../widgets/empty_state.dart';

/// Photo-album view of the numbered boxes in a single room (strategy §6 flow 5).
class RoomBrowserScreen extends StatelessWidget {
  const RoomBrowserScreen({super.key, required this.roomId});

  final String roomId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/move'),
        ),
        title: Consumer<AppState>(
          builder: (context, app, _) {
            final room = app.rooms.firstWhere(
              (r) => r.id == roomId,
              orElse: () =>
                  Room(id: roomId, moveId: '', name: 'Room', iconIndex: 0),
            );
            return Row(
              children: [
                Icon(room.icon, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    room.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          IconButton(
            tooltip: 'Add box here',
            onPressed: () => context.go('/move/add-box?roomId=$roomId'),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, app, _) {
          final boxes = app.boxesInRoom(roomId);
          if (boxes.isEmpty) {
            return EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No boxes yet',
              message:
                  'Tap the camera button to photograph this room\'s '
                  'first box before you seal it.',
              actionLabel: 'Add box',
              onAction: () => context.go('/move/add-box?roomId=$roomId'),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemCount: boxes.length,
            itemBuilder: (context, i) => BoxCard(
              box: boxes[i],
              onTap: () => context.go('/move/box/${boxes[i].id}'),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/move/add-box?roomId=$roomId'),
        icon: const Icon(Icons.camera_alt_outlined),
        label: const Text('Add box'),
      ),
    );
  }
}
