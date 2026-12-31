import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scoring_engine/scoring_engine.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/icons.dart';
import '../../theme/palette.dart';
import '../../theme/typography.dart';
import '../../theme/tokens.dart';
import '../../widgets/celebration.dart';
import '../../widgets/share_card.dart';
import '../feedback/feedback_event.dart';
import '../feedback/feedback_prompt.dart';
import '../setup/player.dart' show playerColors;
import 'game_controller.dart';
import 'input_mode.dart';

/// Full-screen, personalized win celebration (SPEC.md §3.3): the winner's
/// name and color star in it, the mascot cheers, confetti falls.
class WinOverlay extends ConsumerWidget {
  const WinOverlay({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final winner = game.winner!;
    final sideColors = ref.watch(sideColorsProvider);
    final winnerIndex = game.sides.indexOf(winner);
    final winnerColor =
        playerColors[(sideColors[winner.id] ?? winnerIndex) %
            playerColors.length];

    return CelebrationScaffold(
      winnerColor: winnerColor,
      banner: CelebrationBanner(
        l10n.winnerBanner(winner.name),
        size: KaatoType.stepHero,
      ),
      details: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final state in game.sideStates)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: KaatoSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      state.side.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KaatoType.statValue.copyWith(
                        color: KaatoPalette.birchLight,
                        fontWeight: state.side == winner
                            ? FontWeight.w800
                            : FontWeight.w500,
                        decoration: state.isEliminated
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                  Text(
                    '${state.score}',
                    style: KaatoType.statValue.copyWith(
                      color: KaatoPalette.birchLight,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      actions: [
        OverlayFilledButton(
          onPressed: () => ref.read(gameControllerProvider.notifier).newGame(),
          child: Text(l10n.rematch),
        ),
        OverlayOutlinedButton(
          onPressed: () => showShareCardDialog(
            context,
            banner: l10n.winnerBanner(winner.name),
            rows: [
              for (final state in game.sideStates)
                ShareRow(
                  state.side.name,
                  '${state.score}',
                  emphasized: state.side == winner,
                  struck: state.isEliminated,
                ),
            ],
            winnerColor: winnerColor,
          ),
          icon: Icon(KaatoIcons.share),
          child: Text(l10n.share),
        ),
        OverlayOutlinedButton(
          onPressed: () => context.go('/setup'),
          child: Text(l10n.newGame),
        ),
      ],
      // The ask comes after the celebration and the actions: the natural
      // end of the visit, with the result still on screen.
      footer: FeedbackPromptCard(
        trigger: FeedbackTrigger.gameEnd,
        title: l10n.feedbackPromptGameTitle,
        onDark: true,
        eventContext: {
          'mode': 'number_kubb',
          'sides': game.sides.length,
          'throws': game.throws.length,
          'target_score': game.rules.targetScore,
          'overshoot_policy': game.rules.overshootPolicy.name,
          'elimination': game.rules.eliminationEnabled,
          'eliminated_sides': game.sideStates
              .where((s) => s.isEliminated)
              .length,
          'input_mode': ref.read(inputModeProvider).name,
        },
      ),
    );
  }
}
