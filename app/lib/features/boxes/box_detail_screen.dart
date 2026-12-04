import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_view/photo_view.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../data/models/box.dart';
import '../../data/models/box_status.dart';
import '../../providers/app_state.dart';
import '../../widgets/buttons.dart';
import '../../widgets/numbered_box_icon.dart';

/// Full view of a box: zoomable photos, contents, status and notes
/// (strategy §6 flow 5; multiple photos + pinch-to-zoom).
class BoxDetailScreen extends StatefulWidget {
  const BoxDetailScreen({super.key, required this.boxId});

  final String boxId;

  @override
  State<BoxDetailScreen> createState() => _BoxDetailScreenState();
}

class _BoxDetailScreenState extends State<BoxDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, app, _) {
        final box = app.boxes.firstWhere(
          (b) => b.id == widget.boxId,
          orElse: () =>
              BoxItem(id: widget.boxId, moveId: '', roomId: '', number: 0),
        );
        final room = app.roomOf(box);
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go('/move'),
            ),
            title: Text(
              room == null ? box.label : '${box.label} — ${room.name}',
            ),
            actions: [
              IconButton(
                tooltip: 'Delete box',
                onPressed: () => _confirmDelete(context, box),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _PhotoCarousel(paths: box.photoPaths, number: box.number),
              const SizedBox(height: 16),
              _StatusRow(
                status: box.status,
                onChanged: (s) => app.setBoxStatus(box, s),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Contents',
                onEdit: () => _editContents(context, box),
                child: box.contents.isEmpty
                    ? Text(
                        'No contents listed yet.',
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      )
                    : Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: box.contents
                            .map((c) => Chip(label: Text(c)))
                            .toList(),
                      ),
              ),
              const SizedBox(height: 12),
              _SectionCard(
                title: 'Labels',
                onEdit: () => _editNotes(context, box),
                child: box.notes.isEmpty
                    ? Text(
                        'No labels.',
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      )
                    : Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: box.notes
                            .map(
                              (n) => Chip(
                                avatar: const Icon(
                                  Icons.label_outline,
                                  size: 16,
                                ),
                                label: Text(n),
                              ),
                            )
                            .toList(),
                      ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  'Added ${BoxWiseUtils.formatDate(box.createdAt)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, BoxItem box) {
    var deleting = false;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Delete box?'),
          content: Text('This permanently removes ${box.label}.'),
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
                await context.read<AppState>().deleteBox(box.id);
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (context.mounted) context.go('/move');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _editContents(BuildContext context, BoxItem box) {
    final items = [...box.contents];
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setS) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  MediaQuery.of(ctx).viewInsets.bottom + 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Edit contents',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: items
                          .map(
                            (c) => Chip(
                              label: Text(c),
                              onDeleted: () => setS(() => items.remove(c)),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'Add item',
                        prefixIcon: const Icon(Icons.add, size: 20),
                      ),
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (v) {
                        final t = v.trim();
                        if (t.isEmpty) return;
                        setS(() {
                          if (!items.contains(t)) items.add(t);
                        });
                        controller.clear();
                      },
                    ),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: 'Save',
                      onPressed: () async {
                        Navigator.of(ctx).pop();
                        await context.read<AppState>().updateBox(
                          box.copyWith(contents: items),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _editNotes(BuildContext context, BoxItem box) {
    final selected = {...box.notes};
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setS) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Labels',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: BoxNotePresets.defaults.map((n) {
                        final on = selected.contains(n);
                        return FilterChip(
                          label: Text(n),
                          selected: on,
                          onSelected: (_) => setS(
                            () => on ? selected.remove(n) : selected.add(n),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: 'Save',
                      onPressed: () async {
                        Navigator.of(ctx).pop();
                        await context.read<AppState>().updateBox(
                          box.copyWith(notes: selected.toList()),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _PhotoCarousel extends StatefulWidget {
  const _PhotoCarousel({required this.paths, required this.number});
  final List<String> paths;
  final int number;

  @override
  State<_PhotoCarousel> createState() => _PhotoCarouselState();
}

class _PhotoCarouselState extends State<_PhotoCarousel> {
  int _page = 0;
  final _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.paths.isEmpty) {
      return Container(
        height: 260,
        decoration: BoxDecoration(
          color: const Color(0xFFEFE9DC),
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: NumberedBoxMotif(number: widget.number, size: 80),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 320,
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: widget.paths.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) => PhotoView(
                imageProvider: FileImage(File(widget.paths[i])),
                backgroundDecoration: const BoxDecoration(
                  color: Color(0xFFEFE9DC),
                ),
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 3,
                loadingBuilder: (_, _) =>
                    const Center(child: CircularProgressIndicator()),
                errorBuilder: (_, _, _) =>
                    const Center(child: Icon(Icons.broken_image, size: 40)),
              ),
            ),
            if (widget.paths.length > 1)
              Positioned(
                bottom: 10,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.paths.length,
                    (i) => Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _page
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.status, required this.onChanged});
  final BoxStatus status;
  final ValueChanged<BoxStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Row(
            children: BoxStatus.values
                .map(
                  (s) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _StatusPill(
                        status: s,
                        selected: s == status,
                        onTap: () => onChanged(s),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final BoxStatus status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      child: Material(
        color: selected ? status.color : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected
                    ? status.color
                    : Theme.of(context).colorScheme.outline,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  status.icon,
                  size: 18,
                  color: selected ? Colors.white : status.color,
                ),
                const SizedBox(height: 4),
                Text(
                  status.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : status.color,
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    required this.onEdit,
  });

  final String title;
  final Widget child;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              TertiaryButton(
                label: 'Edit',
                size: BoxWiseButtonSize.compact,
                onPressed: onEdit,
              ),
            ],
          ),
          child,
        ],
      ),
    );
  }
}
