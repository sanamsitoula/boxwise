import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../data/models/room.dart';
import '../../providers/app_state.dart';
import '../../widgets/buttons.dart';
import '../../widgets/empty_state.dart';

/// Camera-first "Add a box" flow (strategy §6 flow 2 & 3): snap the open box,
/// get on-device content suggestions, edit/confirm, save. One tap to camera.
class AddBoxScreen extends StatefulWidget {
  const AddBoxScreen({super.key, this.roomId});

  final String? roomId;

  @override
  State<AddBoxScreen> createState() => _AddBoxScreenState();
}

class _AddBoxScreenState extends State<AddBoxScreen> {
  late String _roomId;
  final List<String> _photoPaths = [];
  final List<String> _contents = [];
  final Set<String> _notes = {};
  final _addContentController = TextEditingController();
  bool _isRecognizing = false;
  bool _saving = false;
  List<String> _suggestions = const [];

  @override
  void initState() {
    super.initState();
    final rooms = context.read<AppState>().rooms;
    _roomId = widget.roomId ?? (rooms.isNotEmpty ? rooms.first.id : '');
  }

  @override
  void dispose() {
    _addContentController.dispose();
    super.dispose();
  }

  Future<void> _capture(ImageSource source) async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (xfile == null) return;
    if (!mounted) return;
    final path = await context.read<AppState>().savePickedImage(xfile);
    final firstCapture = _photoPaths.isEmpty;
    setState(() => _photoPaths.add(path));
    if (firstCapture) {
      await _recognize(path);
    }
  }

  Future<void> _recognize(String path) async {
    setState(() => _isRecognizing = true);
    final suggestions = await context.read<AppState>().suggestContents(path);
    if (!mounted) return;
    setState(() {
      _isRecognizing = false;
      _suggestions = suggestions;
      // pre-fill the editable list with suggestions (strategy: always editable)
      for (final s in suggestions) {
        if (!_contents.contains(s)) _contents.add(s);
      }
    });
  }

  void _addContent(String value) {
    final v = value.trim();
    if (v.isEmpty) return;
    setState(() {
      if (!_contents.contains(v)) _contents.add(v);
      _suggestions = _suggestions.where((s) => s != v).toList();
    });
    _addContentController.clear();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_photoPaths.isEmpty && _contents.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least one photo or a contents item.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    final app = context.read<AppState>();
    final rooms = app.rooms;
    final roomId = rooms.any((r) => r.id == _roomId) ? _roomId : rooms.first.id;
    await app.addBox(
      roomId: roomId,
      photoPaths: _photoPaths,
      contents: _contents,
      notes: _notes.toList(),
    );
    if (!mounted) return;
    context.go('/move/rooms/$roomId');
  }

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final rooms = app.rooms;
    if (rooms.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/move'),
          ),
          title: const Text('Add box'),
        ),
        body: EmptyState(
          icon: Icons.meeting_room_outlined,
          title: 'Add a room first',
          message:
              'Boxes live inside rooms. Create a room before packing a box.',
          actionLabel: 'Back to move',
          onAction: () => context.go('/move'),
        ),
      );
    }

    final effectiveRoomId = rooms.any((r) => r.id == _roomId)
        ? _roomId
        : rooms.first.id;
    final selectedRoom = rooms.firstWhere((r) => r.id == effectiveRoomId);
    final number = context.read<AppState>().nextBoxNumber(effectiveRoomId);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => _onExit(),
        ),
        title: const Text('Add box'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _BoxNumberHeader(room: selectedRoom, number: number),
          const SizedBox(height: 16),
          _RoomSelector(
            rooms: rooms,
            value: selectedRoom,
            onChanged: (r) => setState(() => _roomId = r.id),
          ),
          const SizedBox(height: 16),
          _PhotoGrid(
            photoPaths: _photoPaths,
            isRecognizing: _isRecognizing,
            onCamera: () => _capture(ImageSource.camera),
            onGallery: () => _capture(ImageSource.gallery),
            onRemove: (p) => setState(() => _photoPaths.remove(p)),
            onRescan: _photoPaths.isEmpty
                ? null
                : () => _recognize(_photoPaths.last),
          ),
          const SizedBox(height: 20),
          _ContentsEditor(
            contents: _contents,
            suggestions: _suggestions,
            isRecognizing: _isRecognizing,
            controller: _addContentController,
            onAdd: _addContent,
            onRemove: (c) => setState(() => _contents.remove(c)),
          ),
          const SizedBox(height: 20),
          _NotesEditor(
            notes: _notes,
            onToggle: (n) => setState(
              () => _notes.contains(n) ? _notes.remove(n) : _notes.add(n),
            ),
          ),
          const SizedBox(height: 28),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: PrimaryButton(
            icon: Icons.check,
            label: 'Save box',
            isLoading: _saving,
            isExpanded: true,
            onPressed: _save,
          ),
        ),
      ),
    );
  }

  Future<void> _onExit() async {
    // clean up any captured photos if the user cancels
    final app = context.read<AppState>();
    for (final p in _photoPaths) {
      await app.deletePhotoFile(p);
    }
    if (mounted) context.go('/move');
  }
}

class _BoxNumberHeader extends StatelessWidget {
  const _BoxNumberHeader({required this.room, required this.number});
  final Room room;
  final int number;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(room.icon, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'This will be',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                  ),
                ),
                Text(
                  'Box $number',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.inventory_2, color: scheme.primary, size: 32),
        ],
      ),
    );
  }
}

class _RoomSelector extends StatelessWidget {
  const _RoomSelector({
    required this.rooms,
    required this.value,
    required this.onChanged,
  });
  final List<Room> rooms;
  final Room value;
  final ValueChanged<Room> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<Room>(
      initialValue: value,
      decoration: const InputDecoration(
        labelText: 'Room',
        prefixIcon: Icon(Icons.meeting_room_outlined),
      ),
      items: rooms
          .map(
            (r) => DropdownMenuItem(
              value: r,
              child: Row(
                children: [
                  Icon(r.icon, size: 20),
                  const SizedBox(width: 8),
                  Text(r.name),
                ],
              ),
            ),
          )
          .toList(),
      onChanged: (r) => r == null ? null : onChanged(r),
    );
  }
}

class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid({
    required this.photoPaths,
    required this.isRecognizing,
    required this.onCamera,
    required this.onGallery,
    required this.onRemove,
    required this.onRescan,
  });

  final List<String> photoPaths;
  final bool isRecognizing;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final ValueChanged<String> onRemove;
  final VoidCallback? onRescan;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Photos',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            if (isRecognizing)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Recognizing…',
                    style: TextStyle(fontSize: 12, color: scheme.primary),
                  ),
                ],
              )
            else if (onRescan != null)
              TertiaryButton(
                icon: Icons.auto_fix_high,
                label: 'Re-scan',
                size: BoxWiseButtonSize.compact,
                onPressed: onRescan,
              ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1,
          children: [
            ...photoPaths.map(
              (p) => _PhotoTile(path: p, onRemove: () => onRemove(p)),
            ),
            _AddPhotoTile(onCamera: onCamera, onGallery: onGallery),
          ],
        ),
      ],
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.path, required this.onRemove});
  final String path;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            File(path),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, _, _) => Container(
              color: BrandColors.hairline,
              alignment: Alignment.center,
              child: const Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({required this.onCamera, required this.onGallery});
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PressScale(
      child: Material(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onCamera,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.camera_alt_outlined, color: scheme.primary),
                const SizedBox(height: 4),
                Text(
                  'Take photo',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
                TertiaryButton(
                  icon: Icons.photo_outlined,
                  label: 'gallery',
                  size: BoxWiseButtonSize.compact,
                  onPressed: onGallery,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContentsEditor extends StatelessWidget {
  const _ContentsEditor({
    required this.contents,
    required this.suggestions,
    required this.isRecognizing,
    required this.controller,
    required this.onAdd,
    required this.onRemove,
  });

  final List<String> contents;
  final List<String> suggestions;
  final bool isRecognizing;
  final TextEditingController controller;
  final ValueChanged<String> onAdd;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final remaining = suggestions.where((s) => !contents.contains(s)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contents',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'Snap a photo and we\'ll suggest what\'s inside — edit freely.',
          style: TextStyle(
            fontSize: 12,
            color: scheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 10),
        if (contents.isEmpty && !isRecognizing)
          Text(
            'Nothing added yet.',
            style: TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: scheme.onSurface.withValues(alpha: 0.5),
            ),
          )
        else
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: contents
                .map(
                  (c) => Chip(
                    label: Text(c),
                    onDeleted: () => onRemove(c),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                )
                .toList(),
          ),
        if (remaining.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            'Suggested',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: scheme.primary,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: remaining
                .map(
                  (s) => ActionChip(
                    avatar: const Icon(Icons.auto_awesome, size: 14),
                    label: Text(s),
                    onPressed: () => onAdd(s),
                  ),
                )
                .toList(),
          ),
        ],
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            isDense: true,
            hintText: 'Add an item and press enter',
            prefixIcon: const Icon(Icons.add, size: 20),
            suffixIcon: ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (_, value, _) => value.text.trim().isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      icon: const Icon(Icons.check),
                      onPressed: () => onAdd(controller.text),
                    ),
            ),
          ),
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onSubmitted: onAdd,
        ),
      ],
    );
  }
}

class _NotesEditor extends StatelessWidget {
  const _NotesEditor({required this.notes, required this.onToggle});
  final Set<String> notes;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Labels',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: BoxNotePresets.defaults.map((n) {
            final selected = notes.contains(n);
            return FilterChip(
              label: Text(n),
              selected: selected,
              onSelected: (_) => onToggle(n),
            );
          }).toList(),
        ),
      ],
    );
  }
}
