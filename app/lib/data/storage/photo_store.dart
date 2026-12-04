import 'dart:io';
import 'dart:math';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Persists captured box photos to the app documents directory so they survive
/// offline and can be re-read instantly without network (strategy §6).
class PhotoStore {
  Future<Directory> _photosDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'box_photos'));
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Saves a picked [XFile] into the app dir and returns its absolute path.
  Future<String> savePickedImage(XFile file) async {
    final dir = await _photosDir();
    final ext = p.extension(file.path).toLowerCase();
    final name =
        '${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(1 << 30)}$ext';
    final dest = p.join(dir.path, name);
    await file.saveTo(dest);
    return dest;
  }

  File file(String path) => File(path);

  Future<void> delete(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // best-effort cleanup; never block the user
    }
  }
}
