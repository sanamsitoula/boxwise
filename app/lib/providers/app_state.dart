import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

import '../core/constants.dart';
import '../core/utils.dart';
import '../data/models/box.dart';
import '../data/models/box_status.dart';
import '../data/models/move.dart';
import '../data/models/room.dart';
import '../data/repositories/box_repository.dart';
import '../data/repositories/move_repository.dart';
import '../data/repositories/room_repository.dart';
import '../data/storage/hive_setup.dart';
import '../data/storage/photo_store.dart';
import '../services/object_detection_service.dart';
import '../services/search_service.dart';

/// Single source of truth for the active move, its rooms and boxes.
///
/// Consumed by every screen via [Provider]. Persists offline-first through the
/// repositories; search and content-recognition run locally with no network.
class AppState extends ChangeNotifier {
  AppState(this._store) {
    _moveRepo = MoveRepository(_store);
    _roomRepo = RoomRepository(_store);
    _boxRepo = BoxRepository(_store);
    _moves = _moveRepo.getAll();
  }

  final HiveStore _store;
  late final MoveRepository _moveRepo;
  late final RoomRepository _roomRepo;
  late final BoxRepository _boxRepo;
  final PhotoStore _photoStore = PhotoStore();
  final ObjectDetectionService _detection = ObjectDetectionService();
  final SearchService _search = SearchService();

  List<Move> _moves = [];
  List<Move> get moves => List.unmodifiable(_moves);

  String? _selectedMoveId;
  String? get selectedMoveId => _selectedMoveId;

  List<Room> _rooms = [];
  List<Room> get rooms => List.unmodifiable(_rooms);

  List<BoxItem> _boxes = [];
  List<BoxItem> get boxes => List.unmodifiable(_boxes);

  Move? get selectedMove {
    if (_selectedMoveId == null) return null;
    for (final m in _moves) {
      if (m.id == _selectedMoveId) return m;
    }
    return null;
  }

  Map<String, Room> get _roomsById => {for (final r in _rooms) r.id: r};

  // ---- Moves ---------------------------------------------------------------

  Future<void> addMove(String title) async {
    final move = Move(id: BoxWiseUtils.newId('move'), title: title);
    await _moveRepo.upsert(move);
    _moves = _moveRepo.getAll();
    await selectMove(move.id);
  }

  Future<void> selectMove(String id) async {
    _selectedMoveId = id;
    _rooms = _roomRepo.forMove(id);
    _boxes = _boxRepo.forMove(id);
    notifyListeners();
  }

  Future<void> updateMove(Move move) async {
    await _moveRepo.upsert(move);
    _moves = _moveRepo.getAll();
    notifyListeners();
  }

  Future<void> deleteMove(String id) async {
    await _moveRepo.delete(id);
    _moves = _moveRepo.getAll();
    if (_selectedMoveId == id) {
      _selectedMoveId = _moves.isNotEmpty ? _moves.first.id : null;
      _rooms = _selectedMoveId == null
          ? []
          : _roomRepo.forMove(_selectedMoveId!);
      _boxes = _selectedMoveId == null
          ? []
          : _boxRepo.forMove(_selectedMoveId!);
    }
    notifyListeners();
  }

  // ---- Rooms ---------------------------------------------------------------

  Future<void> addRoom(String name, IconData icon) async {
    if (_selectedMoveId == null) return;
    final room = Room(
      id: BoxWiseUtils.newId('room'),
      moveId: _selectedMoveId!,
      name: name,
      iconIndex: RoomIcons.indexOf(icon),
      sortOrder: _rooms.length,
    );
    await _roomRepo.upsert(room);
    _rooms = _roomRepo.forMove(_selectedMoveId!);
    notifyListeners();
  }

  Future<void> deleteRoom(String id) async {
    await _roomRepo.delete(id);
    if (_selectedMoveId != null) {
      _rooms = _roomRepo.forMove(_selectedMoveId!);
      _boxes = _boxRepo.forMove(_selectedMoveId!);
    }
    notifyListeners();
  }

  // ---- Boxes ---------------------------------------------------------------

  int nextBoxNumber(String roomId) {
    if (_selectedMoveId == null) return 1;
    return _boxRepo.nextNumber(_selectedMoveId!, roomId);
  }

  Future<BoxItem> addBox({
    required String roomId,
    required List<String> photoPaths,
    required List<String> contents,
    List<String> notes = const [],
  }) async {
    final number = nextBoxNumber(roomId);
    final box = BoxItem(
      id: BoxWiseUtils.newId('box'),
      moveId: _selectedMoveId!,
      roomId: roomId,
      number: number,
      photoPaths: photoPaths,
      contents: contents,
      notes: notes,
    );
    await _boxRepo.upsert(box);
    _boxes = _boxRepo.forMove(_selectedMoveId!);
    notifyListeners();
    return box;
  }

  Future<void> updateBox(BoxItem box) async {
    await _boxRepo.upsert(box);
    if (_selectedMoveId != null) {
      _boxes = _boxRepo.forMove(_selectedMoveId!);
    }
    notifyListeners();
  }

  Future<void> deleteBox(String id, {bool deletePhotos = true}) async {
    final box = _boxRepo.get(id);
    await _boxRepo.delete(id);
    if (deletePhotos && box != null) {
      for (final path in box.photoPaths) {
        await _photoStore.delete(path);
      }
    }
    if (_selectedMoveId != null) {
      _boxes = _boxRepo.forMove(_selectedMoveId!);
    }
    notifyListeners();
  }

  Future<void> setBoxStatus(BoxItem box, BoxStatus status) async {
    await updateBox(box.copyWith(status: status));
  }

  // ---- Services passthrough ------------------------------------------------

  Future<String> savePickedImage(XFile file) =>
      _photoStore.savePickedImage(file);

  Future<void> deletePhotoFile(String path) => _photoStore.delete(path);

  Future<List<String>> suggestContents(String imagePath) =>
      _detection.suggestContents(imagePath);

  List<SearchResult> search(String query) =>
      _search.search(query, _boxes, roomsById: _roomsById);

  // ---- Derived helpers -----------------------------------------------------

  List<BoxItem> boxesInRoom(String roomId) =>
      _boxes.where((b) => b.roomId == roomId).toList();

  Room? roomOf(BoxItem box) => _roomsById[box.roomId];

  int boxCountForRoom(String roomId) =>
      _boxes.where((b) => b.roomId == roomId).length;

  @override
  void dispose() {
    _detection.dispose();
    super.dispose();
  }
}
