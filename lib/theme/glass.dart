import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'native_chrome.dart';
import 'palette.dart';
import 'tokens.dart';

/// Liquid Glass (Apple HIG) for the *navigation and controls layer* only:
/// bars, floating buttons and half sheets, never content, never glass on
/// glass.
///
/// On an iPhone or iPad the material is Apple's own, drawn by UIKit (see
/// `native_chrome.dart`). [KaatoGlass] and what is built on it are the
/// approximation Flutter draws where UIKit is not there but the iOS idiom
/// is: the design-system preview, widget tests, macOS. Android and web get
/// plain Material from the same widgets.
abstract final class LiquidGlass {
  /// Whether the drawn glass blurs. Off under Increase Contrast, where the
  /// chrome falls back to opaque surfaces with a visible border; the native
  /// chrome follows the system's settings by itself.
  static bool isEnabled(BuildContext context) =>
      isCupertino(context) && !MediaQuery.highContrastOf(context);

  /// Whether the app runs in the Cupertino idiom at all: floating chrome,
  /// capsule buttons, content that scrolls beneath the bars.
  static bool isCupertino(BuildContext context) {
    final platform = Theme.of(context).platform;
    return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
  }
}

/// One drawn glass surface: blur, tint, specular rim, soft shadow,
/// superellipse corners.
class KaatoGlass extends StatelessWidget {
  const KaatoGlass({
    super.key,
    required this.child,
    this.radius = KaatoRadius.capsule,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;

  /// Corner radius; [KaatoRadius.capsule] for pills.
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final enabled = LiquidGlass.isEnabled(context);

    // Strong enough that onSurface text stays AA over any backdrop.
    final tint = scheme.surface.withValues(
      alpha: enabled ? KaatoAlpha.glassTint : 1,
    );
    final rim = (dark ? KaatoPalette.birchLight : KaatoPalette.ink).withValues(
      alpha: enabled ? KaatoAlpha.glassRim : KaatoAlpha.glassRimOpaque,
    );
    final shape = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: rim, width: KaatoBorder.hairline),
    );

    Widget surface = DecoratedBox(
      decoration: ShapeDecoration(
        // A ShapeDecoration takes a color or a gradient, never both: the
        // sheen gradient already starts from the tint.
        color: enabled ? null : tint,
        shape: shape,
        gradient: enabled
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.alphaBlend(
                    KaatoPalette.birchLight.withValues(
                      alpha: KaatoAlpha.glassSheen,
                    ),
                    tint,
                  ),
                  tint,
                ],
                stops: const [0, 0.35],
              )
            : null,
      ),
      child: Padding(padding: padding, child: child),
    );
    if (enabled) {
      surface = ClipRSuperellipse(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: KaatoMotion.glassBlur,
            sigmaY: KaatoMotion.glassBlur,
          ),
          child: surface,
        ),
      );
    }
    // Outside the clip, and only around the shape: a shadow painted under
    // translucent glass would show through it as a gray smudge.
    return CustomPaint(
      painter: _GlassShadowPainter(
        shape: shape,
        color: KaatoPalette.ink.withValues(
          alpha: enabled ? KaatoAlpha.glassShadow : KaatoAlpha.glassShadow / 2,
        ),
      ),
      child: surface,
    );
  }
}

class _GlassShadowPainter extends CustomPainter {
  const _GlassShadowPainter({required this.shape, required this.color});

  final ShapeBorder shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = shape.getOuterPath(Offset.zero & size);
    const blur = KaatoSpacing.xl;
    canvas
      ..save()
      ..clipPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect((Offset.zero & size).inflate(blur * 2)),
          path,
        ),
      )
      ..drawPath(
        path.shift(const Offset(0, KaatoSpacing.sm)),
        Paint()
          ..color = color
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            Shadow.convertRadiusToSigma(blur),
          ),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_GlassShadowPainter old) =>
      old.shape != shape || old.color != color;
}

/// Drawn bar buttons sharing one glass capsule (HIG: related controls
/// share a container).
class GlassGroup extends StatelessWidget {
  const GlassGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => KaatoGlass(
    padding: const EdgeInsets.symmetric(horizontal: KaatoSpacing.xxs),
    child: Row(mainAxisSize: MainAxisSize.min, children: children),
  );
}

/// Body of a modal bottom sheet. On iOS a short sheet is the inset half
/// sheet of iOS 26: glass, off the display edges, with content peeking
/// through around it. A [tall] sheet for reading is attached to the edges
/// and opaque, as the system makes a sheet near full height. Elsewhere the
/// child is returned as-is for the Material sheet.
Widget glassSheet(BuildContext context, Widget child, {bool tall = false}) {
  if (!LiquidGlass.isCupertino(context)) return child;
  final scheme = Theme.of(context).colorScheme;
  final body = Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Grabber (HIG: resizable sheets show one; it also works with
      // VoiceOver through the sheet's own drag semantics).
      Padding(
        padding: const EdgeInsets.symmetric(vertical: KaatoSpacing.sm),
        child: Container(
          width: 36,
          height: 5,
          decoration: BoxDecoration(
            color: scheme.onSurface.withValues(alpha: KaatoAlpha.dotIdle),
            borderRadius: BorderRadius.circular(KaatoRadius.capsule),
          ),
        ),
      ),
      Flexible(child: child),
    ],
  );
  if (tall) {
    return Material(
      color: scheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedSuperellipseBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(KaatoRadius.sheet),
        ),
      ),
      child: body,
    );
  }
  return Padding(
    padding: const EdgeInsets.fromLTRB(
      KaatoSpacing.sm,
      0,
      KaatoSpacing.sm,
      KaatoSpacing.sm,
    ),
    child: NativeChrome.isAvailable
        ? Stack(
            children: [
              const Positioned.fill(
                child: NativeChromeView(
                  kind: 'surface',
                  params: {'radius': KaatoRadius.sheet},
                ),
              ),
              ClipRSuperellipse(
                borderRadius: BorderRadius.circular(KaatoRadius.sheet),
                child: body,
              ),
            ],
          )
        : KaatoGlass(radius: KaatoRadius.sheet, child: body),
  );
}
