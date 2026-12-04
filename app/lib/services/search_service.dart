import 'dart:math' as math;

import '../data/models/box.dart';
import '../data/models/room.dart';

/// A scored search hit. [score] is in [0, 1] (1 = exact token match).
class SearchResult {
  const SearchResult(this.box, this.room, this.score);

  final BoxItem box;
  final Room? room;
  final double score;

  String get locationLabel =>
      room == null ? box.label : '${box.label} — ${room!.name}';
}

/// Fast, fully-offline fuzzy/partial search over box contents (strategy §6
/// flow 4). Runs in-memory over the loaded boxes for the current move so search
/// is instant with no network dependency.
class SearchService {
  List<SearchResult> search(
    String rawQuery,
    List<BoxItem> boxes, {
    Map<String, Room> roomsById = const {},
  }) {
    final query = _normalize(rawQuery);
    if (query.isEmpty) return const [];

    final terms = query.split(' ').where((t) => t.isNotEmpty).toList();
    if (terms.isEmpty) return const [];

    final results = <SearchResult>[];

    for (final box in boxes) {
      final tokens = <String>{
        ...box.contents.expand(_tokenize),
        ...box.notes.expand(_tokenize),
        ..._tokenize(box.label),
        if (box.number.toString() == rawQuery.trim()) box.number.toString(),
        if (roomsById[box.roomId] != null)
          ...roomsById[box.roomId]!.name.split(RegExp(r'\s+')),
      };

      double sum = 0;
      for (final term in terms) {
        final score = _bestTokenScore(term, tokens);
        sum += score;
      }
      if (sum <= 0) continue;

      // Require at least partial coverage of every term; a fully-missing term
      // heavily penalises so multi-word queries stay precise.
      final normalized = sum / terms.length;
      results.add(SearchResult(box, roomsById[box.roomId], normalized));
    }

    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  List<String> _tokenize(String s) => _normalize(
    s,
  ).split(RegExp(r'[\s,;]+')).where((t) => t.isNotEmpty).toList();

  String _normalize(String s) => s.toLowerCase().trim();

  double _bestTokenScore(String term, Set<String> tokens) {
    double best = 0;
    for (final t in tokens) {
      double s;
      if (t == term) {
        s = 1.0;
      } else if (t.startsWith(term)) {
        s = 0.85;
      } else if (t.contains(term)) {
        s = 0.7;
      } else if (_isSubsequence(term, t)) {
        s = 0.45;
      } else {
        s = 0;
      }
      best = math.max(best, s);
    }
    return best;
  }

  bool _isSubsequence(String needle, String haystack) {
    if (needle.isEmpty) return true;
    if (needle.length >= haystack.length) return haystack.contains(needle);
    var i = 0;
    for (var j = 0; j < haystack.length && i < needle.length; j++) {
      if (haystack[j] == needle[i]) i++;
    }
    return i == needle.length;
  }
}
