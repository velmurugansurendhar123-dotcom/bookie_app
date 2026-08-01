import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';

/// Frosted panel for surfaces that float over the map.
/// Only use where there is real content behind it — over a flat background
/// the blur reads as murk. Solid cards are used elsewhere.
class BkGlass extends StatelessWidget {
  const BkGlass({
    super.key,
    required this.child,
    this.radius = BkRadius.panel,
    this.padding = const EdgeInsets.all(BkSpace.lg),
    this.blur = 20,
  });

  final Widget child;
  final double radius;
  final EdgeInsets padding;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: c.glassTint,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: c.glassLine, width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Solid card. The default surface for anything not over the map.
class BkCard extends StatelessWidget {
  const BkCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(BkSpace.lg),
    this.radius = BkRadius.card,
    this.selected = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    final card = AnimatedContainer(
      duration: BkMotion.base,
      curve: BkMotion.curve,
      padding: padding,
      decoration: BoxDecoration(
        color: selected ? c.primarySoft : c.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: selected ? c.primary : c.line,
          width: selected ? 1.5 : 1,
        ),
        boxShadow: selected ? BkShadow.lifted(c) : BkShadow.card(c),
      ),
      child: child,
    );
    return onTap == null ? card : BkPressable(onTap: onTap!, child: card);
  }
}

/// Wraps any child with press-scale + haptics. This is what makes taps
/// feel physical rather than flat.
class BkPressable extends StatefulWidget {
  const BkPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.scale = 0.97,
    this.haptic = true,
  });

  final Widget child;
  final VoidCallback onTap;
  final double scale;
  final bool haptic;

  @override
  State<BkPressable> createState() => _BkPressableState();
}

class _BkPressableState extends State<BkPressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    // Respect the OS "reduce motion" setting.
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return GestureDetector(
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: () {
        if (widget.haptic) HapticFeedback.lightImpact();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: (_down && !reduce) ? widget.scale : 1.0,
        duration: BkMotion.fast,
        curve: BkMotion.curve,
        child: widget.child,
      ),
    );
  }
}

/// Primary action button. Morphs in place between idle and busy states
/// rather than swapping to a separate spinner.
class BkButton extends StatelessWidget {
  const BkButton({
    super.key,
    required this.label,
    required this.onTap,
    this.busy = false,
    this.variant = BkButtonVariant.primary,
    this.icon,
  });

  final String label;
  final VoidCallback? onTap;
  final bool busy;
  final BkButtonVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    final isPrimary = variant == BkButtonVariant.primary;
    final bg = isPrimary ? c.primary : c.card;
    final fg = isPrimary ? Colors.white : c.primaryDeep;

    final content = AnimatedContainer(
      duration: BkMotion.base,
      curve: BkMotion.curve,
      height: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: onTap == null ? c.line : bg,
        borderRadius: BorderRadius.circular(BkRadius.card),
        border: isPrimary ? null : Border.all(color: c.line),
        boxShadow: isPrimary ? BkShadow.card(c) : null,
      ),
      child: busy
          ? SizedBox(
              width: 20, height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation(fg),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: BkSpace.sm),
                ],
                Text(label, style: BkType.button(fg)),
              ],
            ),
    );

    if (onTap == null || busy) return content;
    return BkPressable(
      onTap: () {
        HapticFeedback.mediumImpact();
        onTap!();
      },
      scale: 0.98,
      haptic: false,
      child: content,
    );
  }
}

enum BkButtonVariant { primary, secondary }

/// Small uppercase mode tag: AUTO / METRO / BIKE / CAB.
class BkTag extends StatelessWidget {
  const BkTag({super.key, required this.label, this.color, this.filled = true});

  final String label;
  final Color? color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    final tone = color ?? c.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? tone.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: filled ? null : Border.all(color: c.line),
      ),
      child: Text(label.toUpperCase(), style: BkType.meta(tone)),
    );
  }
}

/// Selectable filter chip used for priorities and preferences.
class BkChip extends StatelessWidget {
  const BkChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return BkPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: BkMotion.base,
        curve: BkMotion.curve,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? c.primary : c.surface,
          borderRadius: BorderRadius.circular(BkRadius.chip),
          border: Border.all(color: selected ? c.primary : c.line),
        ),
        child: Text(
          label,
          style: BkType.small(selected ? Colors.white : c.ink2)
              .copyWith(fontWeight: selected ? FontWeight.w600 : FontWeight.w400),
        ),
      ),
    );
  }
}
