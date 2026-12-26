import 'package:flutter/material.dart';

/// Fast, 60fps iPhone-inspired frosted glass surface.
/// Uses layered translucent specular gradients + hairline white border instead
/// of heavy per-card BackdropFilter blurs so scrolling stays butter-smooth
/// even on mid-range phones and tablets.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blur; // Kept for API compatibility; not used per-card for 60fps
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? tintColor;
  final Color? borderColor;
  final double opacity;
  final List<BoxShadow>? boxShadow;

  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 22,
    this.blur = 0,
    this.padding,
    this.margin,
    this.tintColor,
    this.borderColor,
    this.opacity = 0.08,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final tint = tintColor ?? Colors.white;
    final radius = BorderRadius.circular(borderRadius);

    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tint.withValues(alpha: (opacity + 0.08).clamp(0.0, 0.35)),
            const Color(0xFF141B29).withValues(alpha: 0.72),
            tint.withValues(alpha: (opacity * 0.6).clamp(0.0, 0.25)),
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
        border: Border.all(
          color: borderColor ?? Colors.white.withValues(alpha: 0.16),
          width: 1,
        ),
        boxShadow: boxShadow ??
            [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
      ),
      child: child,
    );
  }
}
