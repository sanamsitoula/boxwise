import 'package:flutter/material.dart';

import '../../core/constants.dart';

/// A room within a move. Each room holds numbered boxes.
class Room {
  Room({
    required this.id,
    required this.moveId,
    required this.name,
    required this.iconIndex,
    this.sortOrder = 0,
  });

  final String id;
  final String moveId;
  final String name;
  final int iconIndex;
  final int sortOrder;

  IconData get icon => RoomIcons.at(iconIndex);

  Map<String, dynamic> toMap() => {
    'id': id,
    'moveId': moveId,
    'name': name,
    'iconIndex': iconIndex,
    'sortOrder': sortOrder,
  };

  factory Room.fromMap(Map<dynamic, dynamic> map) => Room(
    id: map['id'] as String,
    moveId: map['moveId'] as String,
    name: map['name'] as String,
    iconIndex:
        (map['iconIndex'] as num?)?.toInt() ??
        (map['iconCodePoint'] != null ? 0 : 0),
    sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
  );

  Room copyWith({String? name, int? iconIndex, int? sortOrder}) => Room(
    id: id,
    moveId: moveId,
    name: name ?? this.name,
    iconIndex: iconIndex ?? this.iconIndex,
    sortOrder: sortOrder ?? this.sortOrder,
  );
}
