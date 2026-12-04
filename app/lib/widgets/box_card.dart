import 'dart:io';

import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../data/models/box.dart';
import '../data/models/box_status.dart';
import 'numbered_box_icon.dart';

/// Photo-album style card for a box (strategy §6 flow 5: "like a photo album,
/// not a spreadsheet").
class BoxCard extends StatelessWidget {
  const BoxCard({
    super.key,
    required this.box,
    this.roomName,
    this.onTap,
    this.compact = false,
  });

  final BoxItem box;
  final String? roomName;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: scheme.outline),
          ),
          clipBehavior: Clip.antiAlias,
          child: compact ? _compact(context) : _full(context),
        ),
      ),
    );
  }

  Widget _full(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(aspectRatio: 1.2, child: _hero()),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    box.label,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (roomName != null)
                    Expanded(
                      child: Text(
                        roomName!,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurface.withValues(alpha: 0.6),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                box.contentsPreview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: scheme.onSurface.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _StatusChip(status: box.status),
                  ...box.notes.take(2).map((n) => _NoteChip(note: n)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _compact(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 56,
              height: 56,
              child: _hero(fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  roomName == null ? box.label : '${box.label} — $roomName',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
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
          Icon(box.status.icon, color: box.status.color, size: 20),
        ],
      ),
    );
  }

  Widget _hero({BoxFit fit = BoxFit.cover}) {
    if (box.photoPaths.isEmpty) {
      return Container(
        color: const Color(0xFFEFE9DC),
        alignment: Alignment.center,
        child: NumberedBoxMotif(
          number: box.number,
          size: 52,
          showMagnifier: false,
        ),
      );
    }
    return Image.file(
      File(box.photoPaths.first),
      fit: fit,
      errorBuilder: (_, _, _) => Container(
        color: BrandColors.hairline,
        alignment: Alignment.center,
        child: Icon(
          Icons.broken_image_outlined,
          size: 32,
          color: BrandColors.muted,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final BoxStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 12, color: status.color),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteChip extends StatelessWidget {
  const _NoteChip({required this.note});
  final String note;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: BrandColors.amber.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        note,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: BrandColors.amberDark,
        ),
      ),
    );
  }
}
