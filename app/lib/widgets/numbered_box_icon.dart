import 'package:flutter/material.dart';

import '../core/constants.dart';

/// The BoxWise visual motif: a numbered cardboard box with a small magnifier
/// badge ("we remember what's inside"). Reused as the loading icon, empty-state
/// icon and marketing mark (strategy §5).
class NumberedBoxMotif extends StatelessWidget {
  const NumberedBoxMotif({
    super.key,
    this.number,
    this.size = 64,
    this.color,
    this.accent,
    this.showMagnifier = true,
  });

  final int? number;
  final double size;
  final Color? color;
  final Color? accent;
  final bool showMagnifier;

  @override
  Widget build(BuildContext context) {
    final bg = color ?? BrandColors.offWhite;
    final line = accent ?? BrandColors.teal;
    final numColor = BrandColors.teal;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // The box body
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(size * 0.16),
              border: Border.all(color: line, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: line.withValues(alpha: 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // packing tape strip across the top
                Container(
                  width: size * 0.62,
                  height: size * 0.1,
                  margin: EdgeInsets.only(bottom: size * 0.06),
                  decoration: BoxDecoration(
                    color: (accent ?? BrandColors.amber).withValues(
                      alpha: 0.55,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                if (number != null)
                  Text(
                    '#$number',
                    style: TextStyle(
                      fontSize: size * 0.34,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                      color: numColor,
                    ),
                  )
                else
                  Icon(
                    Icons.inventory_2_outlined,
                    size: size * 0.34,
                    color: numColor,
                  ),
              ],
            ),
          ),
          if (showMagnifier)
            Positioned(
              right: -size * 0.08,
              bottom: -size * 0.08,
              child: Container(
                padding: EdgeInsets.all(size * 0.08),
                decoration: BoxDecoration(
                  color: BrandColors.amber,
                  shape: BoxShape.circle,
                  border: Border.all(color: bg, width: 2),
                ),
                child: Icon(
                  Icons.search,
                  size: size * 0.24,
                  color: const Color(0xFF3A2A0A),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
