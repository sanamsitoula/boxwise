import 'package:flutter/material.dart';

import '../core/constants.dart';

/// Premium button variants (design system §1).
enum BoxWiseButtonVariant { primary, secondary, tertiary, destructive }

enum BoxWiseButtonSize { standard, compact }

// ---------------------------------------------------------------------------
// Convenience entry points — pick the variant by class name at the call site.
// ---------------------------------------------------------------------------

class PrimaryButton extends BoxWiseButton {
  const PrimaryButton({
    super.key,
    required super.label,
    super.onPressed,
    super.icon,
    super.trailingIcon,
    super.isLoading,
    super.isExpanded,
    super.size,
  }) : super(variant: BoxWiseButtonVariant.primary);
}

class SecondaryButton extends BoxWiseButton {
  const SecondaryButton({
    super.key,
    required super.label,
    super.onPressed,
    super.icon,
    super.trailingIcon,
    super.isLoading,
    super.isExpanded,
    super.size,
  }) : super(variant: BoxWiseButtonVariant.secondary);
}

class TertiaryButton extends BoxWiseButton {
  const TertiaryButton({
    super.key,
    required super.label,
    super.onPressed,
    super.icon,
    super.trailingIcon,
    super.isLoading,
    super.isExpanded,
    super.size,
  }) : super(variant: BoxWiseButtonVariant.tertiary);
}

class DestructiveButton extends BoxWiseButton {
  const DestructiveButton({
    super.key,
    required super.label,
    super.onPressed,
    super.icon,
    super.trailingIcon,
    super.isLoading,
    super.isExpanded,
    super.size,
  }) : super(variant: BoxWiseButtonVariant.destructive);
}

// ---------------------------------------------------------------------------
// Core implementation.
// ---------------------------------------------------------------------------

/// A refined, native-feeling button with a complete state set (design system
/// §6): default, pressed (scale 0.98 + tonal shift + ripple), hover, focus
/// (accessibility ring), disabled (readable, not just opacity), and loading
/// (spinner with no layout jump + tap guard).
class BoxWiseButton extends StatefulWidget {
  const BoxWiseButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.variant = BoxWiseButtonVariant.primary,
    this.size = BoxWiseButtonSize.standard,
    this.isExpanded = false,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final BoxWiseButtonVariant variant;
  final BoxWiseButtonSize size;
  final bool isExpanded;
  final bool isLoading;

  @override
  State<BoxWiseButton> createState() => _BoxWiseButtonState();
}

class _BoxWiseButtonState extends State<BoxWiseButton> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final v = _resolve(widget.variant, scheme, _enabled);
    final isCompact = widget.size == BoxWiseButtonSize.compact;
    final height = isCompact ? ButtonHeights.compact : ButtonHeights.standard;
    final iconSize = isCompact ? 18.0 : 20.0;
    final fontSize = isCompact ? 14.0 : 16.0;
    final hPad = widget.variant == BoxWiseButtonVariant.tertiary
        ? (isCompact ? 10.0 : 12.0)
        : (isCompact ? 16.0 : 22.0);
    final gap = 8.0;

    final Color bg = !_enabled
        ? v.disabledBg
        : (_pressed ? v.pressedBg : (_hovered ? v.hoverBg : v.bg));
    final Color contentColor = !_enabled ? v.disabledContent : v.content;
    final Color focusColor = v.focusBorder;

    final label = Text(
      widget.label,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: contentColor,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    Widget row = Row(
      mainAxisSize: widget.isExpanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: iconSize, color: contentColor),
          SizedBox(width: gap),
        ],
        Flexible(child: label),
        if (widget.trailingIcon != null) ...[
          SizedBox(width: gap),
          Icon(widget.trailingIcon, size: iconSize, color: contentColor),
        ],
      ],
    );

    // Loading overlay: keep the label laid out (invisible) so the button never
    // changes width while a request is in flight (design system §6 loading).
    final content = Stack(
      alignment: Alignment.center,
      fit: widget.isExpanded ? StackFit.expand : StackFit.loose,
      children: [
        Visibility(
          visible: !widget.isLoading,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: row,
        ),
        if (widget.isLoading)
          SizedBox(
            width: iconSize + 2,
            height: iconSize + 2,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(contentColor),
            ),
          ),
      ],
    );

    final BorderRadius radius = BorderRadius.circular(
      widget.variant == BoxWiseButtonVariant.tertiary
          ? ButtonShapes.compact
          : ButtonShapes.standard,
    );

    Widget core = AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Material(
        type: MaterialType.transparency,
        clipBehavior: Clip.antiAlias,
        borderRadius: radius,
        child: InkWell(
          onTap: _enabled ? _handleTap : null,
          onHighlightChanged: (h) => setState(() => _pressed = h),
          onHover: (h) => setState(() => _hovered = h),
          splashColor: v.splash,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            padding: EdgeInsets.symmetric(horizontal: hPad),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: radius,
              border: _resolveBorder(v, focusColor),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: content,
            ),
          ),
        ),
      ),
    );

    core = Focus(
      canRequestFocus: _enabled,
      onFocusChange: (f) => setState(() => _focused = f),
      descendantsAreFocusable: false,
      child: core,
    );

    core = MergeSemantics(
      child: Semantics(button: true, enabled: _enabled, child: core),
    );

    if (widget.isExpanded) {
      core = SizedBox(width: double.infinity, child: core);
    }

    return core;
  }

  BoxBorder? _resolveBorder(_Visual v, Color focusColor) {
    // Tertiary has no container by default; focus ring appears on demand.
    if (widget.variant == BoxWiseButtonVariant.tertiary) {
      return _focused
          ? Border.all(color: focusColor.withValues(alpha: 0.5), width: 1.5)
          : null;
    }
    // Destructive uses a subtle hairline; focus thickens it.
    if (widget.variant == BoxWiseButtonVariant.destructive) {
      return Border.all(
        color: _focused ? focusColor : v.border,
        width: _focused ? 2 : 1,
      );
    }
    // Filled primary/secondary: only show a border as the focus ring.
    if (_focused) {
      return Border.all(color: focusColor.withValues(alpha: 0.6), width: 2);
    }
    return null;
  }

  void _handleTap() {
    // Tap guard: while loading, onPressed is already null (no tap), but this
    // also absorbs stray taps during the 110ms press animation.
    if (widget.isLoading) return;
    widget.onPressed?.call();
  }
}

// ---------------------------------------------------------------------------
// Visual resolution per variant.
// ---------------------------------------------------------------------------

class _Visual {
  const _Visual({
    required this.bg,
    required this.hoverBg,
    required this.pressedBg,
    required this.content,
    required this.splash,
    required this.border,
    required this.focusBorder,
    required this.disabledBg,
    required this.disabledContent,
  });

  final Color bg;
  final Color hoverBg;
  final Color pressedBg;
  final Color content;
  final Color splash;
  final Color border;
  final Color focusBorder;
  final Color disabledBg;
  final Color disabledContent;
}

_Visual _resolve(BoxWiseButtonVariant variant, ColorScheme s, bool enabled) {
  switch (variant) {
    case BoxWiseButtonVariant.primary:
      return _Visual(
        bg: s.primary,
        hoverBg: Color.lerp(s.primary, s.onPrimary, 0.12)!,
        pressedBg: BrandColors.tealDark,
        content: s.onPrimary,
        splash: s.onPrimary.withValues(alpha: 0.16),
        border: s.primary,
        focusBorder: s.primary,
        disabledBg: s.surfaceContainerHigh,
        disabledContent: s.onSurface.withValues(alpha: 0.42),
      );
    case BoxWiseButtonVariant.secondary:
      return _Visual(
        bg: s.primaryContainer,
        hoverBg: Color.lerp(s.primaryContainer, s.primary, 0.16)!,
        pressedBg: Color.lerp(s.primaryContainer, s.primary, 0.3)!,
        content: s.onPrimaryContainer,
        splash: s.primary.withValues(alpha: 0.14),
        border: s.outline,
        focusBorder: s.primary,
        disabledBg: s.surfaceContainerHigh,
        disabledContent: s.onSurface.withValues(alpha: 0.42),
      );
    case BoxWiseButtonVariant.tertiary:
      return _Visual(
        bg: Colors.transparent,
        hoverBg: s.primary.withValues(alpha: 0.06),
        pressedBg: s.primary.withValues(alpha: 0.12),
        content: s.primary,
        splash: s.primary.withValues(alpha: 0.14),
        border: Colors.transparent,
        focusBorder: s.primary,
        disabledBg: Colors.transparent,
        disabledContent: s.onSurface.withValues(alpha: 0.38),
      );
    case BoxWiseButtonVariant.destructive:
      return _Visual(
        bg: BrandColors.dangerTint,
        hoverBg: Color.lerp(BrandColors.dangerTint, BrandColors.danger, 0.14)!,
        pressedBg: Color.lerp(
          BrandColors.dangerTint,
          BrandColors.danger,
          0.26,
        )!,
        content: BrandColors.dangerDark,
        splash: BrandColors.danger.withValues(alpha: 0.14),
        border: BrandColors.danger.withValues(alpha: 0.22),
        focusBorder: BrandColors.danger,
        disabledBg: s.surfaceContainerHigh,
        disabledContent: s.onSurface.withValues(alpha: 0.42),
      );
  }
}

// ---------------------------------------------------------------------------
// PressScale: gives existing custom tappable surfaces (cards, pills, rows) the
// same tactile 0.98 press feel without replacing their InkWell.
// ---------------------------------------------------------------------------

class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.scale = 0.98,
    this.enabled = true,
  });

  final Widget child;
  final double scale;
  final bool enabled;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    // Listener uses raw pointer events and does NOT enter the gesture arena,
    // so it never competes with the child InkWell's tap — it only drives the
    // press-scale feel.
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: widget.enabled ? (_) => _set(true) : null,
      onPointerUp: widget.enabled ? (_) => _set(false) : null,
      onPointerCancel: widget.enabled ? (_) => _set(false) : null,
      child: AnimatedScale(
        scale: _down && widget.enabled ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }

  void _set(bool v) {
    if (mounted) setState(() => _down = v);
  }
}
