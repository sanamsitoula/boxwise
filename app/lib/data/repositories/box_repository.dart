import 'dart:math' as math;

import '../models/box.dart';
import '../storage/hive_setup.dart';

class BoxRepository {
  BoxRepository(this._store);
  final HiveStore _store;

  List<BoxItem> forMove(String moveId) {
    final boxes = _store.boxes.values
        .map((m) => BoxItem.fromMap(m))
        .where((b) => b.moveId == moveId)
        .toList();
    boxes.sort((a, b) => a.number.compareTo(b.number));
    return boxes;
  }

  List<BoxItem> forRoom(String roomId) {
    final boxes = _store.boxes.values
        .map((m) => BoxItem.fromMap(m))
        .where((b) => b.roomId == roomId)
        .toList();
    boxes.sort((a, b) => a.number.compareTo(b.number));
    return boxes;
  }

  BoxItem? get(String id) {
    final raw = _store.boxes.get(id);
    return raw == null ? null : BoxItem.fromMap(raw);
  }

  /// Auto-generates the next box number for a room (strategy §6 flow 2).
  int nextNumber(String moveId, String roomId) {
    final inRoom = forRoom(roomId);
    if (inRoom.isEmpty) return 1;
    return inRoom.map((b) => b.number).fold<int>(0, math.max) + 1;
  }

  Future<void> upsert(BoxItem box) => _store.boxes.put(box.id, box.toMap());

  Future<void> delete(String id) => _store.boxes.delete(id);
}
