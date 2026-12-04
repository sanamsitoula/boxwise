import 'package:flutter/material.dart';

/// BoxWise brand palette and shared constants.
/// Visual direction (strategy §5): deep teal/navy anchor, warm amber accent,
/// off-white background, sturdy clean sans-serif, numbered-box motif.

class BrandColors {
  BrandColors._();

  // Anchor tones
  static const Color teal = Color(0xFF114B5F);
  static const Color tealDark = Color(0xFF0A3543);
  static const Color navy = Color(0xFF0A2342);

  // Accent
  static const Color amber = Color(0xFFE8A33D);
  static const Color amberDark = Color(0xFFC9821E);

  // Neutrals
  static const Color offWhite = Color(0xFFFAF6EE);
  static const Color card = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF1F2A33);
  static const Color muted = Color(0xFF6B7785);
  static const Color hairline = Color(0xFFE2DDD2);

  // Semantic — restrained, not aggressive (premium button system §1.4)
  static const Color danger = Color(0xFFB23A2E);
  static const Color dangerDark = Color(0xFF8C2A20);
  static const Color dangerTint = Color(0xFFFBE7E3);
  static const Color success = Color(0xFF3E7C5B);
}

/// Button shape language (premium button system §2). One small, intentional set.
class ButtonShapes {
  ButtonShapes._();
  static const double standard = 14; // standard buttons
  static const double compact = 11; // compact controls
  static const double pill = 999; // stadium — filters/tags/segmented only
  static const double fab = 16; // extended FAB
}

/// Button sizing (premium button system §3). Comfortable mobile dimensions.
class ButtonHeights {
  ButtonHeights._();
  static const double standard = 52;
  static const double compact = 44;
  static const double minTouch = 44;
}

class BoxWiseSpacing {
  BoxWiseSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Closed set of selectable room icons. Rooms store an index into this list so
/// we never reconstruct [IconData] from a runtime code point.
class RoomIcons {
  RoomIcons._();

  static const List<IconData> all = [
    Icons.label_outline,
    Icons.kitchen,
    Icons.bed,
    Icons.weekend,
    Icons.bathtub,
    Icons.desktop_windows,
    Icons.garage,
    Icons.dining,
    Icons.child_care,
    Icons.chair_outlined,
    Icons.bed_outlined,
    Icons.toys_outlined,
    Icons.yard_outlined,
    Icons.deck_outlined,
  ];

  static int indexOf(IconData icon) {
    final i = all.indexOf(icon);
    return i < 0 ? 0 : i;
  }

  static IconData at(int index) =>
      (index >= 0 && index < all.length) ? all[index] : all.first;
}

/// Standard quick-pick room presets offered when creating a room.
class RoomPresets {
  RoomPresets._();
  static const List<({String name, IconData icon})> defaults = [
    (name: 'Kitchen', icon: Icons.kitchen),
    (name: 'Bedroom', icon: Icons.bed),
    (name: 'Living Room', icon: Icons.weekend),
    (name: 'Bathroom', icon: Icons.bathtub),
    (name: 'Office', icon: Icons.desktop_windows),
    (name: 'Garage', icon: Icons.garage),
    (name: 'Dining Room', icon: Icons.dining),
    (name: 'Kids Room', icon: Icons.child_care),
  ];
}

/// Default packing checklist items (strategy §6 flow 7) — secondary feature.
class ChecklistPresets {
  ChecklistPresets._();
  static const List<String> defaults = [
    'Book movers / reserve truck',
    'Order boxes & packing supplies',
    'Notify landlord / submit notice',
    'Set up utilities at new address',
    'Submit change of address (mail redirect)',
    'Update address on bank, IDs, subscriptions',
    'Transfer / set up internet',
    'Pack an "open first" essentials box',
    'Deep clean old place',
    'Return keys',
  ];
}

/// Material notes that can be toggled on a box.
class BoxNotePresets {
  BoxNotePresets._();
  static const List<String> defaults = [
    'Fragile',
    'Open first',
    'Heavy',
    'This side up',
    'Storage',
  ];
}
