import 'box_status.dart';

/// A single numbered box within a room (strategy §6 core data model).
///
/// Named [BoxItem] to avoid clashing with Flutter's render [Box] concepts.
class BoxItem {
  BoxItem({
    required this.id,
    required this.moveId,
    required this.roomId,
    required this.number,
    List<String>? photoPaths,
    List<String>? contents,
    this.status = BoxStatus.packed,
    List<String>? notes,
    DateTime? createdAt,
  }) : photoPaths = photoPaths ?? const [],
       contents = contents ?? const [],
       notes = notes ?? const [],
       createdAt = createdAt ?? DateTime.now();

  final String id;
  final String moveId;
  final String roomId;
  final int number;

  /// Relative-to-app or absolute file paths to one or more photos.
  final List<String> photoPaths;

  /// Auto-suggested then user-edited list of contents ("coffee machine", ...).
  final List<String> contents;

  final BoxStatus status;

  /// Optional flags: "Fragile", "Open first", "Heavy", ...
  final List<String> notes;

  final DateTime createdAt;

  /// "Box 7" — the room name is appended by the UI to form "Box 7 - Kitchen".
  String get label => 'Box $number';

  String get contentsPreview =>
      contents.isEmpty ? 'No contents listed' : contents.take(3).join(', ');

  bool hasNote(String note) => notes.contains(note);

  Map<String, dynamic> toMap() => {
    'id': id,
    'moveId': moveId,
    'roomId': roomId,
    'number': number,
    'photoPaths': photoPaths,
    'contents': contents,
    'status': status.toMap(),
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
  };

  factory BoxItem.fromMap(Map<dynamic, dynamic> map) => BoxItem(
    id: map['id'] as String,
    moveId: map['moveId'] as String,
    roomId: map['roomId'] as String,
    number: (map['number'] as num).toInt(),
    photoPaths: (map['photoPaths'] as List?)?.cast<String>() ?? const [],
    contents: (map['contents'] as List?)?.cast<String>() ?? const [],
    status: BoxStatus.fromMap(map['status'] as String?),
    notes: (map['notes'] as List?)?.cast<String>() ?? const [],
    createdAt: map['createdAt'] != null
        ? DateTime.parse(map['createdAt'] as String)
        : DateTime.now(),
  );

  BoxItem copyWith({
    List<String>? photoPaths,
    List<String>? contents,
    BoxStatus? status,
    List<String>? notes,
  }) => BoxItem(
    id: id,
    moveId: moveId,
    roomId: roomId,
    number: number,
    photoPaths: photoPaths ?? this.photoPaths,
    contents: contents ?? this.contents,
    status: status ?? this.status,
    notes: notes ?? this.notes,
    createdAt: createdAt,
  );
}
