import 'dart:math';

/// Small shared helpers (id generation, date formatting) — codegen-free.
class BoxWiseUtils {
  BoxWiseUtils._();

  static String newId([String prefix = 'id']) {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final rnd = Random().nextInt(0xffffff);
    return '${prefix}_${ts.toRadixString(36)}_${rnd.toRadixString(36)}';
  }

  static String formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  static String relativeDay(DateTime d) {
    final now = DateTime.now();
    final diff = DateTime(
      d.year,
      d.month,
      d.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    if (diff > 0 && diff < 7) return 'In $diff days';
    return formatDate(d);
  }
}
