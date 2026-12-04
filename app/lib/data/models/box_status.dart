import 'package:flutter/material.dart';

/// Lifecycle status of a packed box (strategy §6 core data model).
enum BoxStatus {
  packed,
  inTransit,
  unpacked;

  String get label {
    switch (this) {
      case BoxStatus.packed:
        return 'Packed';
      case BoxStatus.inTransit:
        return 'In transit';
      case BoxStatus.unpacked:
        return 'Unpacked';
    }
  }

  String get verb {
    switch (this) {
      case BoxStatus.packed:
        return 'Mark loaded';
      case BoxStatus.inTransit:
        return 'Mark unloaded';
      case BoxStatus.unpacked:
        return 'Already unpacked';
    }
  }

  IconData get icon {
    switch (this) {
      case BoxStatus.packed:
        return Icons.inventory_2_outlined;
      case BoxStatus.inTransit:
        return Icons.local_shipping_outlined;
      case BoxStatus.unpacked:
        return Icons.unarchive_outlined;
    }
  }

  Color get color {
    switch (this) {
      case BoxStatus.packed:
        return const Color(0xFF114B5F);
      case BoxStatus.inTransit:
        return const Color(0xFFE8A33D);
      case BoxStatus.unpacked:
        return const Color(0xFF3E7C5B);
    }
  }

  /// Order used for move-day progress (packed = not yet loaded, transit = on
  /// the truck, unpacked = done at destination).
  int get stage {
    switch (this) {
      case BoxStatus.packed:
        return 0;
      case BoxStatus.inTransit:
        return 1;
      case BoxStatus.unpacked:
        return 2;
    }
  }

  String toMap() => name;

  static BoxStatus fromMap(String? value) {
    return BoxStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => BoxStatus.packed,
    );
  }
}
