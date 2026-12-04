import '../models/box.dart';
import '../models/move.dart';
import '../models/room.dart';
import '../storage/hive_setup.dart';

class MoveRepository {
  MoveRepository(this._store);
  final HiveStore _store;

  List<Move> getAll() {
    final moves = _store.moves.values.map((m) => Move.fromMap(m)).toList();
    moves.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return moves;
  }

  Move? get(String id) {
    final raw = _store.moves.get(id);
    return raw == null ? null : Move.fromMap(raw);
  }

  Future<void> upsert(Move move) => _store.moves.put(move.id, move.toMap());

  Future<void> delete(String id) async {
    // cascade: delete all rooms + boxes belonging to this move
    final roomIds = _store.rooms.values
        .map((m) => Room.fromMap(m))
        .where((r) => r.moveId == id)
        .map((r) => r.id)
        .toList();
    for (final roomId in roomIds) {
      await _store.rooms.delete(roomId);
    }
    final boxIds = _store.boxes.values
        .map((m) => BoxItem.fromMap(m))
        .where((b) => b.moveId == id)
        .map((b) => b.id)
        .toList();
    for (final boxId in boxIds) {
      await _store.boxes.delete(boxId);
    }
    await _store.moves.delete(id);
  }
}
