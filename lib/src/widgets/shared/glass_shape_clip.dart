import 'package:flutter/widgets.dart';

import '../../../constants/glass_defaults.dart';
import '../../engine/liquid_shape.dart';

/// Clips [child] to [shape], preserving [ClipRRect] forwarding over iOS
/// `PlatformView`s while using [ClipRSuperellipse] for superellipse shapes
/// everywhere else.
///
/// Flutter forwards [ClipRRect] clip bounds (not [ClipRSuperellipse] or
/// [ClipPath]) to the iOS `PlatformView` mutator stack, bounding descendant
/// [BackdropFilter] passes to the control silhouette instead of leaking a
/// rectangular blur halo.
class GlassShapeClip extends StatelessWidget {
  /// Creates a [GlassShapeClip].
  const GlassShapeClip({
    required this.shape,
    required this.child,
    this.platformViewBackdrop = false,
    super.key,
  });

  /// Shape whose boundary clips [child].
  final LiquidShape shape;

  /// Child subtree to clip.
  final Widget child;

  /// Whether [child] composites over an iOS `PlatformView`.
  final bool platformViewBackdrop;

  @override
  Widget build(BuildContext context) {
    final currentShape = shape;

    if (platformViewBackdrop && currentShape is LiquidOval) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(GlassDefaults.capsuleRadius),
        child: child,
      );
    }

    final borderRadius = currentShape.toBorderRadius();
    if (borderRadius != null) {
      if (!platformViewBackdrop && currentShape.isSuperellipse) {
        return ClipRSuperellipse(borderRadius: borderRadius, child: child);
      }
      return ClipRRect(borderRadius: borderRadius, child: child);
    }

    return ClipPath(
      clipper: ShapeBorderClipper(shape: currentShape.toOutlinedBorder()),
      child: child,
    );
  }
}
