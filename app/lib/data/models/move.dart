import '../../core/utils.dart';

/// A single relocation, the top-level container (strategy §6 core data model).
/// e.g. "Apartment -> New House, July 2026".
class Move {
  Move({required this.id, required this.title, DateTime? createdAt})
    : createdAt = createdAt ?? DateTime.now();

  final String id;
  final String title;
  final DateTime createdAt;

  /// Short subtitle for cards/list tiles.
  String get subtitle => 'Started ${BoxWiseUtils.formatDate(createdAt)}';

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Move.fromMap(Map<dynamic, dynamic> map) => Move(
    id: map['id'] as String,
    title: map['title'] as String,
    createdAt: DateTime.parse(map['createdAt'] as String),
  );

  Move copyWith({String? title}) =>
      Move(id: id, title: title ?? this.title, createdAt: createdAt);
}
