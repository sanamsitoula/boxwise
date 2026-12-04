import '../models/box.dart';
import '../models/room.dart';
import '../storage/hive_setup.dart';

class RoomRepository {
  RoomRepository(this._store);
  final HiveStore _store;

  List<Room> forMove(String moveId) {
    final rooms = _store.rooms.values
        .map((m) => Room.fromMap(m))
        .where((r) => r.moveId == moveId)
        .toList();
    rooms.sort(
      (a, b) => a.sortOrder.compareTo(b.sortOrder) == 0
          ? a.name.compareTo(b.name)
          : a.sortOrder.compareTo(b.sortOrder),
    );
    return rooms;
  }

  Future<void> upsert(Room room) => _store.rooms.put(room.id, room.toMap());

  Future<void> delete(String id) async {
    // cascade: delete boxes in this room
    final boxIds = _store.boxes.values
        .map((m) => BoxItem.fromMap(m))
        .where((b) => b.roomId == id)
        .map((b) => b.id)
        .toList();
    for (final boxId in boxIds) {
      await _store.boxes.delete(boxId);
    }
    await _store.rooms.delete(id);
  }
}
