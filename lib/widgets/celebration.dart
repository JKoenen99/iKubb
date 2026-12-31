import 'package:flutter/material.dart';

import '../theme/palette.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'confetti.dart';
import 'kaato_mascot.dart';
import 'wood_grain.dart';

/// Buttons that sit on the dark celebration scrim — birch on forest.
class OverlayFilledButton extends StatelessWidget {
  const OverlayFilledButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
  });

  final VoidCallback onPressed;
  final Widget child;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      backgroundColor: KaatoPalette.birchLight,
      foregroundColor: KaatoPalette.forestDeep,
    );
    return icon == null
        ? FilledButton(style: style, onPressed: onPressed, child: child)
        : FilledButton.icon(
            style: style,
            onPressed: onPressed,
            icon: icon,
            label: child,
          );
  }
}

class OverlayOutlinedButton extends StatelessWidget {
  const OverlayOutlinedButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
  });

  final VoidCallback onPressed;
  final Widget child;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      foregroundColor: KaatoPalette.birchLight,
      side: const BorderSide(color: KaatoPalette.birchLight),
    );
    return icon == null
        ? OutlinedButton(style: style, onPressed: onPressed, child: child)
        : OutlinedButton.icon(
            style: style,
            onPressed: onPressed,
            icon: icon,
            label: child,
          );
  }
}

/// The one end-of-game overlay chrome, in two intensities:
/// [celebrate] true — winner-tinted scrim, wood grain, cheering mascot,
/// confetti (match/game won); false — plain scrim, no fanfare (between
/// games of a best-of match).
///
/// Per SPEC.md §3.7 nothing ever blocks input: every action is live from
/// the first frame, the entry motion is decoration on top of final state.
class CelebrationScaffold extends StatelessWidget {
  const CelebrationScaffold({
    super.key,
    required this.banner,
    required this.actions,
    this.winnerColor,
    this.scoreLine,
    this.details,
    this.footer,
    this.celebrate = true,
  });

  final Widget banner;
  final List<Widget> actions;

  /// The winner's identity color, tinting the scrim on full celebrations.
  final Color? winnerColor;
  final Widget? scoreLine;

  /// Optional block between the banner and the actions (standings rows).
  final Widget? details;

  /// Optional block under the actions (the feedback ask): last in reading
  /// order, so it never competes with Rematch/Share.
  final Widget? footer;
  final bool celebrate;

  @override
  Widget build(BuildContext context) {
    final scrim = celebrate && winnerColor != null
        ? Color.alphaBlend(
            winnerColor!.withValues(alpha: KaatoAlpha.activeTint),
            KaatoPalette.forestDeep,
          )
        : KaatoPalette.forestDeep.withValues(alpha: KaatoAlpha.scrim);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (celebrate) ...[
          const KaatoMascot(
            pose: MascotPose.cheer,
            size: 208,
            surface: Brightness.dark,
          ),
          const SizedBox(height: KaatoSpacing.md),
        ],
        Semantics(liveRegion: true, child: banner),
        if (scoreLine != null) ...[
          const SizedBox(height: KaatoSpacing.sm),
          scoreLine!,
        ],
        if (details != null) ...[
          const SizedBox(height: KaatoSpacing.xl),
          details!,
        ],
        const SizedBox(height: KaatoSpacing.xl),
        for (final (i, action) in actions.indexed) ...[
          if (i > 0) const SizedBox(height: KaatoSpacing.md),
          action,
        ],
        if (footer != null) ...[
          const SizedBox(height: KaatoSpacing.xl),
          footer!,
        ],
      ],
    );
    // The overlay covers the live game: BlockSemantics keeps VoiceOver from
    // reaching the hidden pins and buttons, and the banner is a live
    // region so the result is announced the moment it appears.
    return BlockSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: scrim),
          if (celebrate)
            const WoodGrainBackground(
              color: KaatoPalette.birchLight,
              opacity: KaatoAlpha.grain,
            ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: KaatoLayout.maxOverlay,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(KaatoSpacing.xl),
                  child: celebrate
                      ? TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.9, end: 1),
                          duration: KaatoMotion.resolve(
                            context,
                            KaatoMotion.gentle,
                          ),
                          curve: KaatoMotion.emphasized,
                          builder: (context, scale, child) =>
                              Transform.scale(scale: scale, child: child),
                          child: content,
                        )
                      : content,
                ),
              ),
            ),
          ),
          if (celebrate) const ConfettiBurst(),
        ],
      ),
    );
  }
}

/// Banner text styled for the celebration scrim.
class CelebrationBanner extends StatelessWidget {
  const CelebrationBanner(this.text, {super.key, this.size});

  final String text;
  final double? size;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.displayLarge?.copyWith(
        fontSize: size ?? KaatoType.stepScoreLg,
        color: KaatoPalette.birchLight,
      ),
    );
  }
}
