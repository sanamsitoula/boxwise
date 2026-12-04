import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';

/// Wraps on-device ML Kit object detection (strategy §6 flow 3) to auto-suggest
/// a box's contents from a photo. Suggestions are ALWAYS editable downstream;
/// if the model is unavailable or fails, an empty list is returned and the user
/// simply types the contents manually — the core loop is never blocked.
class ObjectDetectionService {
  ObjectDetector? _detector;

  ObjectDetector _ensure() {
    return _detector ??= ObjectDetector(
      options: ObjectDetectorOptions(
        classifyObjects: true,
        multipleObjects: true,
        mode: DetectionMode.single,
      ),
    );
  }

  /// Returns a de-duplicated, human-friendly list of suggested contents.
  Future<List<String>> suggestContents(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final objects = await _ensure().processImage(inputImage);
      final labels = <String>{};
      for (final obj in objects) {
        for (final label in obj.labels) {
          if (label.confidence >= 0.5) {
            final text = _humanize(label.text);
            if (text.isNotEmpty) labels.add(text);
          }
        }
      }
      final result = labels.toList()..sort();
      return result;
    } catch (_) {
      // On-device recognition is best-effort. Never block the pack flow.
      return const [];
    }
  }

  String _humanize(String label) {
    var t = label.trim();
    if (t.isEmpty) return t;
    // "Coffee_maker" -> "Coffee maker"
    t = t.replaceAll('_', ' ').replaceAll(RegExp(r'\s+'), ' ');
    return t[0].toUpperCase() + t.substring(1);
  }

  void dispose() {
    _detector?.close();
    _detector = null;
  }
}
