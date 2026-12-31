import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/palette.dart';
import '../theme/typography.dart';

enum MascotPose { idle, cheer, oops }

/// The two heads still in the running, one per app icon candidate: the tall
/// face of the throwing icon and the wide face of the close-up icon.
/// Temporary: the one that loses is deleted with this switch.
enum KaatoLook { tall, wide }

const kaatoLook = bool.fromEnvironment('KAATO_WIDE')
    ? KaatoLook.wide
    : KaatoLook.tall;

/// Kaato, the woodcutter: one flat, code-drawn character for the whole app
/// and the app icon. Big shapes, no outlines, one shadow tint per shape and
/// no texture, so he still reads at the size of an app icon.
///
/// Poses are state-driven and spring between each other ([MascotPose.cheer]
/// raises the arms and the pin). Deliberately no looping animation: motion
/// only decorates state changes (SPEC.md §3.7).
class KaatoMascot extends StatelessWidget {
  const KaatoMascot({
    super.key,
    this.pose = MascotPose.idle,
    this.size = 120,
    this.surface,
  });

  final MascotPose pose;
  final double size;

  /// Brightness of what he stands on; the theme's when null. Pass it where a
  /// surface ignores the theme (win overlay, share card), so his greens keep
  /// their contrast.
  final Brightness? surface;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 450);
    final greens = _Greens.on(surface ?? Theme.of(context).brightness);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: pose == MascotPose.cheer ? 1.0 : 0.0),
      duration: duration,
      curve: Curves.elasticOut,
      builder: (context, cheer, _) => TweenAnimationBuilder<double>(
        tween: Tween(end: pose == MascotPose.oops ? 1.0 : 0.0),
        duration: duration,
        curve: Curves.easeOut,
        // Center loosens tight constraints (e.g. stretch columns) so the
        // painter's box is always exactly [size]: it must never scale to
        // a forced width and paint outside its bounds.
        builder: (context, oops, _) => Center(
          child: SizedBox.square(
            dimension: size,
            child: CustomPaint(
              painter: _StandingPainter(
                cheer: cheer,
                oops: oops,
                greens: greens,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kaato throwing the pin at you: the hero on Home, the same moment as the
/// app icon. Fills the space its parent gives and keeps its proportions.
/// Text-free and decorative, so it is hidden from semantics.
class ThrowerKaato extends StatelessWidget {
  const ThrowerKaato({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      // He leaves some air above him, so the title below stays the anchor.
      child: FractionallySizedBox(
        heightFactor: 0.8,
        alignment: Alignment.bottomCenter,
        child: AspectRatio(
          aspectRatio: _ThrowerPainter.box.width / _ThrowerPainter.box.height,
          child: CustomPaint(
            painter: _ThrowerPainter(_Greens.on(Theme.of(context).brightness)),
          ),
        ),
      ),
    );
  }
}

/// The two greens of hat and coat; lighter on dark surfaces.
class _Greens {
  const _Greens(this.deep, this.light);

  factory _Greens.on(Brightness brightness) => brightness == Brightness.dark
      ? const _Greens(KaatoPalette.kaatoGreenNight, KaatoPalette.kaatoCuffNight)
      : const _Greens(KaatoPalette.kaatoGreen, KaatoPalette.kaatoCuff);

  final Color deep;
  final Color light;
}

enum _Face { calm, happy, startled }

/// Shared drawing. Everything is in one unit system: the head is centered
/// on (0, 0), about 540 wide, and the feet stand near y = 930.
abstract class _KaatoPainter extends CustomPainter {
  const _KaatoPainter(this.greens);

  final _Greens greens;

  static final Paint _paint = Paint()..isAntiAlias = true;

  static Paint fill(Color color) => _paint
    ..style = PaintingStyle.fill
    ..color = color;

  static Paint stroke(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..color = color;

  /// The one shadow tint, laid over a shape's own color.
  static final Color shade = KaatoPalette.ink.withValues(alpha: 0.18);

  static void shaded(Canvas canvas, Path shape, Color color, Path shadow) {
    canvas
      ..drawPath(shape, fill(color))
      ..save()
      ..clipPath(shape)
      ..drawPath(shadow, fill(shade))
      ..restore();
  }

  static Path rrect(double l, double t, double r, double b, double radius) =>
      Path()..addRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(radius)));

  static Path rect(double l, double t, double r, double b) =>
      Path()..addRect(Rect.fromLTRB(l, t, r, b));

  static void oval(Canvas canvas, Offset c, double rx, double ry, Color color) {
    canvas.drawOval(
      Rect.fromCenter(center: c, width: rx * 2, height: ry * 2),
      fill(color),
    );
  }

  void head(
    Canvas canvas,
    _Face face, {
    Offset gaze = Offset.zero,
    bool wink = false,
  }) {
    if (kaatoLook == KaatoLook.wide) {
      _wideHead(canvas, face, gaze, wink);
      return;
    }
    final beard = Path()
      ..moveTo(-236, -80)
      ..lineTo(-236, 130)
      ..cubicTo(-236, 300, -160, 400, 0, 400)
      ..cubicTo(160, 400, 236, 300, 236, 130)
      ..lineTo(236, -80)
      ..close();
    shaded(
      canvas,
      beard,
      KaatoPalette.kaatoBeard,
      Path()
        ..moveTo(120, -90)
        ..lineTo(260, -90)
        ..lineTo(260, 420)
        ..lineTo(-40, 420)
        ..quadraticBezierTo(130, 300, 120, -90)
        ..close(),
    );

    final skin = Path()
      ..moveTo(-180, -90)
      ..lineTo(-180, 62)
      ..quadraticBezierTo(-180, 152, -112, 152)
      ..quadraticBezierTo(-70, 88, 0, 88)
      ..quadraticBezierTo(70, 88, 112, 152)
      ..quadraticBezierTo(180, 152, 180, 62)
      ..lineTo(180, -90)
      ..close();
    shaded(
      canvas,
      skin,
      KaatoPalette.mascotSkin,
      Path()
        ..moveTo(-200, -100)
        ..lineTo(200, -100)
        ..lineTo(200, -22)
        ..quadraticBezierTo(0, -52, -200, -22)
        ..close(),
    );
    oval(canvas, const Offset(0, 74), 46, 38, KaatoPalette.kaatoNose);

    _eyes(canvas, face, gaze, wink: wink);
    _mouth(canvas, face);

    // Hat: dome, then the turned-up cuff.
    shaded(
      canvas,
      Path()
        ..moveTo(-238, -120)
        ..cubicTo(-238, -310, -130, -412, 0, -412)
        ..cubicTo(130, -412, 238, -310, 238, -120)
        ..close(),
      greens.deep,
      Path()
        ..moveTo(60, -430)
        ..lineTo(260, -430)
        ..lineTo(260, -100)
        ..lineTo(150, -100)
        ..quadraticBezierTo(190, -300, 60, -430)
        ..close(),
    );
    shaded(
      canvas,
      rrect(-268, -200, 268, -64, 58),
      greens.light,
      rect(-280, -96, 280, -50),
    );
  }

  /// The close-up icon's face: wider than tall, the moustache rising to
  /// the nose, the hat a low band.
  void _wideHead(Canvas canvas, _Face face, Offset gaze, bool wink) {
    shaded(
      canvas,
      rect(-300, -110, 300, 150),
      KaatoPalette.mascotSkin,
      rect(-300, -110, 300, -72),
    );
    shaded(
      canvas,
      Path()
        ..moveTo(-300, 106)
        ..quadraticBezierTo(-153, 130, -98, 77)
        ..quadraticBezierTo(-54, 36, 0, 36)
        ..quadraticBezierTo(54, 36, 98, 77)
        ..quadraticBezierTo(153, 130, 300, 106)
        ..lineTo(300, 190)
        ..cubicTo(300, 330, 190, 392, 0, 392)
        ..cubicTo(-190, 392, -300, 330, -300, 190)
        ..close(),
      KaatoPalette.kaatoBeard,
      Path()
        ..moveTo(200, 60)
        ..lineTo(320, 60)
        ..lineTo(320, 400)
        ..lineTo(40, 400)
        ..quadraticBezierTo(210, 330, 200, 60)
        ..close(),
    );
    oval(canvas, const Offset(0, 30), 54, 44, KaatoPalette.kaatoNose);
    _eyes(canvas, face, gaze, spread: 125, height: -34, wink: wink);
    switch (face) {
      case _Face.calm:
        canvas.drawPath(
          Path()
            ..moveTo(-88, 153)
            ..lineTo(88, 153)
            ..quadraticBezierTo(81, 239, 0, 239)
            ..quadraticBezierTo(-81, 239, -88, 153)
            ..close(),
          fill(KaatoPalette.birchLight),
        );
      case _Face.happy:
        final open = Path()
          ..moveTo(-124, 150)
          ..lineTo(124, 150)
          ..quadraticBezierTo(116, 300, 0, 300)
          ..quadraticBezierTo(-116, 300, -124, 150)
          ..close();
        canvas
          ..drawPath(open, fill(KaatoPalette.bark))
          ..save()
          ..clipPath(open)
          ..drawRect(
            const Rect.fromLTRB(-130, 146, 130, 198),
            fill(KaatoPalette.birchLight),
          )
          ..restore();
      case _Face.startled:
        canvas.drawPath(
          Path()
            ..moveTo(-58, 226)
            ..quadraticBezierTo(0, 176, 58, 226),
          stroke(KaatoPalette.birchLight, 28),
        );
    }
    shaded(
      canvas,
      Path()
        ..moveTo(-292, -170)
        ..cubicTo(-292, -330, -170, -396, 0, -396)
        ..cubicTo(170, -396, 292, -330, 292, -170)
        ..close(),
      greens.deep,
      Path()
        ..moveTo(110, -410)
        ..lineTo(320, -410)
        ..lineTo(320, -160)
        ..lineTo(210, -160)
        ..quadraticBezierTo(240, -310, 110, -410)
        ..close(),
    );
    shaded(
      canvas,
      rrect(-324, -246, 324, -100, 60),
      greens.light,
      rect(-340, -136, 340, -90),
    );
  }

  void _eyes(
    Canvas canvas,
    _Face face,
    Offset gaze, {
    double spread = 94,
    double height = 0,
    bool wink = false,
  }) {
    for (final x in [-spread, spread]) {
      if (face == _Face.happy || (wink && x > 0 && face == _Face.calm)) {
        canvas.drawPath(
          Path()
            ..moveTo(x - 42, height + 22)
            ..quadraticBezierTo(x, height - 42, x + 42, height + 22),
          stroke(KaatoPalette.ink, 26),
        );
      } else if (face == _Face.startled) {
        oval(canvas, Offset(x, height), 54, 58, KaatoPalette.white);
        oval(canvas, Offset(x, height + 6) + gaze, 24, 27, KaatoPalette.ink);
      } else {
        final eye = Offset(x, height + 4) + gaze;
        oval(canvas, eye, 27, 36, KaatoPalette.ink);
        oval(canvas, eye + const Offset(9, -12), 8, 10, KaatoPalette.white);
      }
    }
  }

  void _mouth(Canvas canvas, _Face face) {
    switch (face) {
      case _Face.calm:
        canvas.drawPath(
          Path()
            ..moveTo(-84, 196)
            ..lineTo(84, 196)
            ..quadraticBezierTo(78, 282, 0, 282)
            ..quadraticBezierTo(-78, 282, -84, 196)
            ..close(),
          fill(KaatoPalette.birchLight),
        );
      case _Face.happy:
        final open = Path()
          ..moveTo(-122, 184)
          ..lineTo(122, 184)
          ..quadraticBezierTo(116, 344, 0, 344)
          ..quadraticBezierTo(-116, 344, -122, 184)
          ..close();
        canvas
          ..drawPath(open, fill(KaatoPalette.bark))
          ..save()
          ..clipPath(open)
          ..drawRect(
            const Rect.fromLTRB(-130, 180, 130, 236),
            fill(KaatoPalette.birchLight),
          )
          ..restore();
      case _Face.startled:
        canvas.drawPath(
          Path()
            ..moveTo(-60, 250)
            ..quadraticBezierTo(0, 196, 60, 250),
          stroke(KaatoPalette.birchLight, 28),
        );
    }
  }

  /// Coat with a strip of the red shirt; the beard covers the collar.
  void torso(Canvas canvas) {
    final coat = Path()
      ..moveTo(-150, 240)
      ..quadraticBezierTo(-262, 262, -262, 380)
      ..lineTo(-250, 700)
      ..quadraticBezierTo(-250, 740, -210, 740)
      ..lineTo(210, 740)
      ..quadraticBezierTo(250, 740, 250, 700)
      ..lineTo(262, 380)
      ..quadraticBezierTo(262, 262, 150, 240)
      ..close();
    canvas
      ..drawPath(coat, fill(greens.deep))
      ..save()
      ..clipPath(coat)
      ..drawPath(
        Path()
          ..moveTo(-96, 240)
          ..lineTo(96, 240)
          ..lineTo(52, 760)
          ..lineTo(-52, 760)
          ..close(),
        fill(KaatoPalette.kaatoShirt),
      )
      ..drawRect(const Rect.fromLTRB(150, 240, 280, 760), fill(shade))
      ..restore();
  }

  void leg(Canvas canvas, Offset hip, Offset foot, {double toe = 1}) {
    canvas.drawLine(hip, foot, stroke(KaatoPalette.kaatoTrousers, 150));
    canvas.drawPath(
      rrect(
        foot.dx - (toe > 0 ? 84 : 112),
        foot.dy - 24,
        foot.dx + (toe > 0 ? 112 : 84),
        foot.dy + 70,
        42,
      ),
      fill(KaatoPalette.walnut),
    );
  }

  /// A sleeve from [shoulder] to [hand]; the hand itself comes later, so a
  /// pin can go in between.
  void sleeve(Canvas canvas, Offset shoulder, Offset hand) {
    canvas.drawLine(shoulder, hand, stroke(greens.light, 128));
  }

  void hand(Canvas canvas, Offset at) =>
      oval(canvas, at, 70, 70, KaatoPalette.mascotSkin);

  void number(Canvas canvas, String value, Offset center, double size) {
    final text = TextPainter(
      text: TextSpan(
        text: value,
        style: KaatoType.heading(
          size: size,
          color: KaatoPalette.kaatoGreen,
        ).copyWith(height: 1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // Centers the ink, not the line box: Baloo's digits sit well above the
    // middle of their line and a touch left of it (measured from the font).
    text.paint(
      canvas,
      center -
          Offset(text.width / 2 - size * 0.0125, text.height / 2) +
          Offset(0, size * 0.1345),
    );
    text.dispose();
  }

  /// A numbered pin, upright around [center] and turned by [tilt].
  void pin(Canvas canvas, Offset center, double tilt) {
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(tilt);
    shaded(
      canvas,
      Path()
        ..moveTo(-92, -190)
        ..lineTo(-92, 236)
        ..quadraticBezierTo(0, 290, 92, 236)
        ..lineTo(92, -190)
        ..close(),
      KaatoPalette.kaatoWood,
      rect(40, -190, 100, 300),
    );
    pinFace(canvas, const Offset(0, -190), 92);
    number(canvas, '12', const Offset(0, -190), 118);
    canvas.restore();
  }

  /// The sawn end: pale wood inside a ring of bark-side wood.
  static void pinFace(Canvas canvas, Offset center, double radius) {
    oval(canvas, center, radius, radius, KaatoPalette.kaatoWoodRim);
    final inner = radius * 0.89;
    oval(canvas, center, inner, inner, KaatoPalette.kaatoPinFace);
  }
}

class _StandingPainter extends _KaatoPainter {
  const _StandingPainter({
    required this.cheer,
    required this.oops,
    required _Greens greens,
  }) : super(greens);

  /// 0 = idle (arms down), 1 = full cheer (arms and pin raised).
  final double cheer;

  /// 0 = normal, 1 = full wince: startled, slight sag and tilt.
  final double oops;

  /// Height of the figure plus room for the raised pin.
  static const _units = 1420.0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / _units;
    canvas
      ..save()
      ..scale(s)
      ..translate(_units / 2, 450 - 24 * cheer + 20 * oops);
    if (oops > 0) canvas.rotate(0.06 * oops);

    // Hanging arms swing out and up over the shoulders.
    final angle = 0.42 + 2.05 * cheer;
    final reach = Offset(math.sin(angle), math.cos(angle)) * 330;
    const shoulder = Offset(204, 350);
    final right = shoulder + reach;
    final left = Offset(-right.dx, right.dy);

    leg(canvas, const Offset(-104, 700), const Offset(-112, 890), toe: -1);
    leg(canvas, const Offset(104, 700), const Offset(112, 890));
    sleeve(canvas, const Offset(-204, 350), left);
    torso(canvas);
    sleeve(canvas, shoulder, right);
    // The face sits above the sleeves, or raised arms would cross it.
    head(
      canvas,
      cheer > 0.5
          ? _Face.happy
          : oops > 0.5
          ? _Face.startled
          : _Face.calm,
      gaze: oops > 0.5 ? const Offset(16, 12) : Offset.zero,
    );
    pin(
      canvas,
      right + Offset(20, -10 - 70 * cheer),
      0.08 + 0.12 * cheer + 0.4 * oops,
    );
    hand(canvas, left);
    hand(canvas, right);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StandingPainter old) =>
      old.cheer != cheer || old.oops != oops || old.greens.deep != greens.deep;
}

class _ThrowerPainter extends _KaatoPainter {
  const _ThrowerPainter(super.greens);

  static const box = Size(1240, 1500);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / box.width)
      ..translate(500, 440);

    // A long stride, the free arm swinging back.
    leg(canvas, const Offset(-110, 690), const Offset(-250, 900), toe: -1);
    leg(canvas, const Offset(100, 690), const Offset(130, 960));
    const freeHand = Offset(500, 330);
    sleeve(canvas, const Offset(196, 350), freeHand);
    hand(canvas, freeHand + const Offset(48, -4));
    torso(canvas);

    canvas
      ..save()
      ..rotate(-0.1);
    head(
      canvas,
      _Face.calm,
      gaze: const Offset(12, 10),
      wink: kaatoLook == KaatoLook.wide,
    );
    canvas.restore();

    const throwing = Offset(-150, 640);
    sleeve(canvas, const Offset(-206, 360), throwing);

    // The pin flies at you: small far end, big numbered near end.
    const far = Offset(-20, 640);
    const near = Offset(400, 760);
    const farRadius = 84.0;
    const nearRadius = 270.0;
    final along = near - far;
    final spread = math.acos((farRadius - nearRadius) / along.distance);
    Offset edge(Offset c, double r, double side) =>
        c + Offset.fromDirection(along.direction + side * spread, r);
    shaded(
      canvas,
      Path()
        ..addOval(Rect.fromCircle(center: far, radius: farRadius))
        ..addPolygon([
          edge(far, farRadius, -1),
          edge(near, nearRadius, -1),
          edge(near, nearRadius, 1),
          edge(far, farRadius, 1),
        ], true),
      KaatoPalette.kaatoWood,
      // The underside, tapering with the pin.
      Path()..addPolygon([
        edge(far, farRadius, 1),
        edge(near, nearRadius, 1),
        edge(near, nearRadius * 0.5, 1),
        edge(far, farRadius * 0.5, 1),
      ], true),
    );
    _KaatoPainter.pinFace(canvas, near, nearRadius);
    number(canvas, '12', near, 350);
    hand(canvas, throwing + const Offset(28, 30));
    canvas.restore();
  }

  static void shaded(Canvas c, Path a, Color b, Path d) =>
      _KaatoPainter.shaded(c, a, b, d);

  @override
  bool shouldRepaint(_ThrowerPainter old) => old.greens.deep != greens.deep;
}
