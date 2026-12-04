import 'package:hive_flutter/hive_flutter.dart';

/// Opens and holds the three Hive boxes used for offline-first persistence
/// (strategy §6 technical notes). All boxes store plain JSON-like maps so we
/// avoid code-generation while staying fully offline-capable.
class HiveStore {
  late final Box<Map> moves;
  late final Box<Map> rooms;
  late final Box<Map> boxes;

  Future<void> init() async {
    await Hive.initFlutter();
    moves = await Hive.openBox<Map>('moves');
    rooms = await Hive.openBox<Map>('rooms');
    boxes = await Hive.openBox<Map>('boxes');
  }
}
