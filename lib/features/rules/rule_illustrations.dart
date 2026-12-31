import 'package:flutter/material.dart';

import '../../theme/icons.dart';
import '../../theme/palette.dart';
import '../../theme/typography.dart';
import '../game/pin_diagram.dart';
import '../setup/player.dart' show playerColors;

/// One small, text-free illustration per rule card — the visual carries
/// the rule so nobody has to parse prose alone. All code-drawn in the
/// brand palette; shared between the rules panel and the tour.
Widget? ruleIllustration(String ruleId) => switch (ruleId) {
  'formation' => const PinDiagram(selected: {}, onToggle: null, pinSize: 34),
  'pinsStand' => const _ScatteredPins(),
  'turns' => const _AlternatingTurns(),
  'underhand' => const _UnderhandThrow(),
  'onePin' => const _ScoreExample(pins: [7], score: 7),
  'manyPins' => const _ScoreExample(pins: [7, 9, 12], score: 3),
  'leaning' => const _LeaningPin(),
  'overshoot' => const OvershootIllustration(),
  'misses' => const MissDotsIllustration(),
  'exact' => const _ExactTarget(),
  'lastStanding' => const _LastStanding(),
  'teams' => const _TeamClusters(),
  _ => null,
};

/// A single wooden pin, reusing the game's pin look at illustration scale.
class _MiniPin extends StatelessWidget {
  const _MiniPin({
    this.number,
    this.fallen = false,
    this.angle = 0,
    this.size = 34,
  });

  final int? number;
  final bool fallen;
  final double angle;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: fallen ? KaatoPalette.walnut : KaatoPalette.oak,
          shape: BoxShape.circle,
          border: Border.all(
            color: fallen
                ? KaatoPalette.ink.withValues(alpha: 0.55)
                : KaatoPalette.walnut,
            width: 2,
          ),
        ),
        child: number == null
            ? null
            : Center(
                child: Container(
                  width: size * 0.58,
                  height: size * 0.58,
                  decoration: const BoxDecoration(
                    color: KaatoPalette.birchLight,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$number',
                      style: KaatoType.score(
                        size: size * 0.34,
                        color: KaatoPalette.ink,
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _ScoreChip extends StatelessWidget {
  const _ScoreChip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: KaatoPalette.forest,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      text,
      style: KaatoType.score(size: 16, color: KaatoPalette.birchLight),
    ),
  );
}

/// Pins stood back up where they fell: an uneven, drifted formation.
class _ScatteredPins extends StatelessWidget {
  const _ScatteredPins();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      width: 190,
      child: Stack(
        children: const [
          Positioned(left: 6, top: 26, child: _MiniPin(size: 28)),
          Positioned(left: 52, top: 2, child: _MiniPin(size: 28)),
          Positioned(left: 88, top: 36, child: _MiniPin(size: 28)),
          Positioned(left: 128, top: 10, child: _MiniPin(size: 28)),
          Positioned(left: 158, top: 40, child: _MiniPin(size: 28)),
        ],
      ),
    );
  }
}

/// Sides throw in a fixed alternating order.
class _AlternatingTurns extends StatelessWidget {
  const _AlternatingTurns();

  @override
  Widget build(BuildContext context) {
    Widget dot(int colorIndex) => Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: playerColors[colorIndex],
        shape: BoxShape.circle,
        border: Border.all(color: KaatoPalette.birchLight, width: 2),
      ),
    );
    const arrow = _WoodArrow();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        dot(0),
        const SizedBox(width: 6),
        arrow,
        const SizedBox(width: 6),
        dot(1),
        const SizedBox(width: 6),
        arrow,
        const SizedBox(width: 6),
        dot(0),
      ],
    );
  }
}

/// The "then" arrow between illustration steps, in the wood accent that
/// reads on the current surface (walnut on birch, sanded oak on charcoal).
class _WoodArrow extends StatelessWidget {
  const _WoodArrow();

  @override
  Widget build(BuildContext context) => Icon(
    KaatoIcons.forward,
    size: 20,
    color: KaatoPalette.woodAccent(Theme.of(context).brightness),
  );
}

/// The trophy glyph ("this wins"), same wood accent as the arrows.
class _Trophy extends StatelessWidget {
  const _Trophy({this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) => Icon(
    KaatoIcons.trophyFilled,
    size: size,
    color: KaatoPalette.woodAccent(Theme.of(context).brightness),
  );
}

/// The stick flies underhand: a low-to-high arc.
class _UnderhandThrow extends StatelessWidget {
  const _UnderhandThrow();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 150,
    height: 64,
    child: CustomPaint(
      painter: _UnderhandPainter(
        stick: KaatoPalette.woodAccent(Theme.of(context).brightness),
      ),
    ),
  );
}

class _UnderhandPainter extends CustomPainter {
  const _UnderhandPainter({required this.stick});

  final Color stick;

  @override
  void paint(Canvas canvas, Size size) {
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = KaatoPalette.pine;
    final path = Path()
      ..moveTo(8, size.height - 10)
      ..quadraticBezierTo(
        size.width * 0.45,
        -18,
        size.width - 26,
        size.height * 0.42,
      );
    canvas.drawPath(path, arc);
    // Arrow head.
    canvas.drawLine(
      Offset(size.width - 26, size.height * 0.42),
      Offset(size.width - 38, size.height * 0.30),
      arc,
    );
    canvas.drawLine(
      Offset(size.width - 26, size.height * 0.42),
      Offset(size.width - 42, size.height * 0.46),
      arc,
    );
    // The stick, mid-flight.
    final stick = Paint()
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..color = this.stick;
    canvas.save();
    canvas.translate(size.width * 0.42, size.height * 0.28);
    canvas.rotate(-0.5);
    canvas.drawLine(const Offset(-16, 0), const Offset(16, 0), stick);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_UnderhandPainter oldDelegate) =>
      oldDelegate.stick != stick;
}

/// N pins down → the resulting score, side by side.
class _ScoreExample extends StatelessWidget {
  const _ScoreExample({required this.pins, required this.score});

  final List<int> pins;
  final int score;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final pin in pins)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: _MiniPin(number: pin, fallen: true, angle: 0.5),
          ),
        const SizedBox(width: 10),
        const _WoodArrow(),
        const SizedBox(width: 10),
        _ScoreChip('+$score'),
      ],
    );
  }
}

/// A pin resting on another doesn't count.
class _LeaningPin extends StatelessWidget {
  const _LeaningPin();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 64,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          const Positioned(left: 24, bottom: 0, child: _MiniPin()),
          Positioned(left: 46, bottom: 10, child: const _MiniPin(angle: 0.85)),
          Positioned(
            right: 8,
            top: 0,
            child: Icon(
              KaatoIcons.missFilled,
              size: 26,
              color: KaatoPalette.danger(Theme.of(context).brightness),
            ),
          ),
        ],
      ),
    );
  }
}

/// The classic overshoot example: 47 + 8 falls back to 25.
class OvershootIllustration extends StatelessWidget {
  const OvershootIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final style = KaatoType.score(
      size: 28,
      color: Theme.of(context).colorScheme.onSurface,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('47 + 8', style: style),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Icon(KaatoIcons.forward, size: 26, color: KaatoPalette.amber),
        ),
        Text('25', style: style.copyWith(color: KaatoPalette.amber)),
      ],
    );
  }
}

/// Three misses in a row.
class MissDotsIllustration extends StatelessWidget {
  const MissDotsIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(
              KaatoIcons.dotFilled,
              size: 18,
              color: KaatoPalette.danger(Theme.of(context).brightness),
            ),
          ),
      ],
    );
  }
}

/// Exactly the target wins.
class _ExactTarget extends StatelessWidget {
  const _ExactTarget();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '50',
          style: KaatoType.score(
            size: 32,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: 8),
        const _Trophy(),
      ],
    );
  }
}

/// Everyone else eliminated: the last side standing wins.
class _LastStanding extends StatelessWidget {
  const _LastStanding();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 66,
      child: Stack(
        children: [
          Positioned(
            left: 8,
            bottom: 0,
            child: const _MiniPin(fallen: true, angle: 1.1),
          ),
          Positioned(
            left: 44,
            bottom: 2,
            child: const _MiniPin(fallen: true, angle: 0.9),
          ),
          const Positioned(left: 84, bottom: 0, child: _MiniPin()),
          const Positioned(left: 88, top: 0, child: _Trophy(size: 22)),
        ],
      ),
    );
  }
}

/// Two team clusters in identity colors.
class _TeamClusters extends StatelessWidget {
  const _TeamClusters();

  @override
  Widget build(BuildContext context) {
    Widget dot(int colorIndex) => Container(
      width: 22,
      height: 22,
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: playerColors[colorIndex],
        shape: BoxShape.circle,
        border: Border.all(color: KaatoPalette.birchLight, width: 2),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          children: [
            Row(mainAxisSize: MainAxisSize.min, children: [dot(0), dot(0)]),
            dot(0),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'vs',
            style: KaatoType.heading(
              size: 16,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
        Column(
          children: [
            Row(mainAxisSize: MainAxisSize.min, children: [dot(1), dot(1)]),
            dot(1),
          ],
        ),
      ],
    );
  }
}
