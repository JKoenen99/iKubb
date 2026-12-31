import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scoring_engine/scoring_engine.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/palette.dart';
import '../../theme/typography.dart';
import '../../widgets/adaptive_choice.dart';
import '../../widgets/rolling_number.dart';
import '../../widgets/dot_row.dart';
import '../../widgets/home_leading.dart';
import '../../widgets/keep_awake.dart';
import '../../widgets/side_card.dart';
import '../rules/rules_content.dart';
import '../rules/rules_view.dart';
import '../setup/player.dart' show playerColors;
import 'game_controller.dart';
import 'input_mode.dart';
import 'mascot_reaction.dart';
import 'number_pad.dart';
import 'pin_diagram.dart';
import 'win_overlay.dart';
import '../../theme/glass.dart';
import '../../theme/icons.dart';
import '../../theme/kaato_theme.dart';
import '../../theme/tokens.dart';
import '../../widgets/bottom_action_bar.dart';
import '../../widgets/chrome_action.dart';
import '../../widgets/kaato_app_bar.dart';
import '../../widgets/confirm_dialog.dart';
import '../settings/haptics.dart';

/// The scoring tool: pin-tap input, "needs exactly X" helper, overshoot
/// warning, miss-streak dots, undo, and a personalized win banner.
///
/// This is the walking skeleton of SPEC.md §3.3 — number-pad mode, throw
/// editing, and the Rive win celebration hang off this screen later.
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  final Set<int> _selected = {};

  // Mascot reactions (SPEC.md §3.7): occasional, varied, never blocking.
  ReactionKind? _reaction;
  int _reactionSeq = 0;
  int _lastCheerThrow = -100;

  /// Derives a reaction from the newest throw. Oops moments (overshoot,
  /// elimination) always show — they're rare. Cheers are frequency-capped
  /// so they stay delightful.
  void _maybeReact(Game? previous, Game next) {
    if (previous == null ||
        next.throws.length != previous.throws.length + 1 ||
        next.records.isEmpty) {
      return; // undo, edit, or new game — never react to those.
    }
    final record = next.records.last;
    ReactionKind? kind;
    switch (record.outcome) {
      case ThrowOutcome.overshoot || ThrowOutcome.eliminated:
        kind = ReactionKind.oops;
      case ThrowOutcome.scored:
        final escapedElimination =
            next.rules.eliminationEnabled &&
            previous.sideStates[record.sideIndex].missStreak ==
                next.rules.missLimit - 1;
        final bigThrow =
            record.thrown.score >= 10 &&
            next.throws.length - _lastCheerThrow >= 5;
        if (escapedElimination || bigThrow) kind = ReactionKind.cheer;
      case ThrowOutcome.win || ThrowOutcome.miss:
        break; // the win has its own celebration; misses stay quiet.
    }
    if (kind == null) return;
    if (kind == ReactionKind.cheer) _lastCheerThrow = next.throws.length;
    setState(() {
      _reaction = kind;
      _reactionSeq++;
    });
  }

  void _confirm() {
    ref.read(gameControllerProvider.notifier).confirmPins(_selected);
    setState(_selected.clear);
    _afterThrow();
  }

  void _padScore(int score) {
    ref.read(gameControllerProvider.notifier).confirmScore(score);
    _afterThrow();
  }

  void _afterThrow() {
    _hapticAfterThrow();
    _announceLastThrow();
  }

  /// Tells assistive tech what the throw did — the score cards change
  /// silently otherwise. Only on platforms that support announcements
  /// (iOS/web); Android deprecates them in favor of live regions, and the
  /// win banner already is one.
  void _announceLastThrow() {
    if (!MediaQuery.supportsAnnounceOf(context)) return;
    final game = ref.read(gameControllerProvider);
    if (game.records.isEmpty || game.winner != null) return;
    final record = game.records.last;
    final name = game.sides[record.sideIndex].name;
    final l10n = AppLocalizations.of(context)!;
    final message = switch (record.outcome) {
      ThrowOutcome.scored => l10n.scoredAnnouncement(
        name,
        record.thrown.score,
        record.scoreAfter,
      ),
      ThrowOutcome.miss => l10n.missAnnouncement(name),
      ThrowOutcome.overshoot => l10n.overshootAnnouncement(
        name,
        record.scoreAfter,
      ),
      ThrowOutcome.eliminated => l10n.eliminatedAnnouncement(name),
      ThrowOutcome.win => null,
    };
    if (message == null) return;
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    ).ignore();
  }

  /// New game discards a running game — confirm first (HIG/Material:
  /// destructive actions need consent). Finished or empty games reset
  /// silently.
  Future<void> _confirmNewGame() async {
    final game = ref.read(gameControllerProvider);
    if (game.throws.isNotEmpty && game.winner == null) {
      final l10n = AppLocalizations.of(context)!;
      final confirmed = await confirmAdaptive(
        context,
        title: l10n.newGameConfirmTitle,
        body: l10n.newGameConfirmBody,
        confirmLabel: l10n.newGame,
        isDestructive: true,
      );
      if (!confirmed) return;
    }
    ref.read(gameControllerProvider.notifier).newGame();
  }

  void _hapticAfterThrow() {
    final game = ref.read(gameControllerProvider);
    if (game.winner != null) {
      Haptics.heavy(ref);
    } else if (game.records.isNotEmpty &&
        (game.records.last.outcome == ThrowOutcome.overshoot ||
            game.records.last.outcome == ThrowOutcome.eliminated)) {
      // A bad outcome should feel different from a routine score.
      Haptics.medium(ref);
    } else {
      Haptics.light(ref);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(gameControllerProvider, _maybeReact);
    final game = ref.watch(gameControllerProvider);
    final inputMode = ref.watch(inputModeProvider);
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    // On iOS the win overlay runs beneath the bar. The bar stays, since
    // undo is the way back from a mistaken winning throw, but it takes the
    // look of the overlay, which is dark in both themes.
    final overWin = game.winner != null && LiquidGlass.isCupertino(context);

    return KeepAwake(
      child: Scaffold(
        extendBodyBehindAppBar: LiquidGlass.isCupertino(context),
        // Three visible actions only (audit #4): rules and undo stay, the
        // rest lives in an overflow menu with labeled rows.
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Theme(
            data: overWin
                ? KaatoTheme.dark.copyWith(platform: Theme.of(context).platform)
                : Theme.of(context),
            child: KaatoAppBar(
              // The title names the screen, not the app (HIG).
              title: overWin ? null : Text(l10n.modeNumber),
              scrollEdge: !overWin,
              leading: homeLeading(context),
              actions: [
                ChromeAction(
                  label: l10n.rules,
                  icon: KaatoIcons.help,
                  symbol: 'questionmark',
                  onPressed: () => showRulesPanel(context),
                ),
                ChromeAction(
                  label: l10n.undo,
                  icon: KaatoIcons.undo,
                  symbol: 'arrow.uturn.backward',
                  onPressed: game.throws.isEmpty
                      ? null
                      : () {
                          Haptics.light(ref);
                          ref.read(gameControllerProvider.notifier).undo();
                        },
                ),
                ChromeAction(
                  label: MaterialLocalizations.of(context).showMenuTooltip,
                  icon: KaatoIcons.more,
                  symbol: 'ellipsis',
                  onPressed: null,
                  menu: [
                    ChromeMenuItem(
                      label: l10n.scoreboardMode,
                      icon: KaatoIcons.scoreboard,
                      symbol: 'rectangle.split.2x1',
                      onSelected: () => context.push('/scoreboard'),
                    ),
                    ChromeMenuItem(
                      label: l10n.stats,
                      icon: KaatoIcons.stats,
                      symbol: 'chart.bar',
                      onSelected: () => context.push('/stats'),
                    ),
                    ChromeMenuItem(
                      label: l10n.newGame,
                      icon: KaatoIcons.restart,
                      symbol: 'arrow.counterclockwise',
                      onSelected: _confirmNewGame,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              // iPad/wide and phone landscape: standings beside the input
              // area (SPEC.md §3.4), so the pin diagram keeps its height
              // and every pin stays a ≥44pt target; tall/narrow: standings
              // above it.
              child: LayoutBuilder(
                builder: (context, constraints) =>
                    constraints.maxWidth >= 840 ||
                        constraints.maxWidth > constraints.maxHeight
                    ? Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: SingleChildScrollView(
                              child: _Standings(game: game, vertical: true),
                            ),
                          ),
                          Expanded(flex: 3, child: _inputArea(game, inputMode)),
                        ],
                      )
                    : Column(
                        children: [
                          _Standings(game: game),
                          Expanded(child: _inputArea(game, inputMode)),
                        ],
                      ),
              ),
            ),
            if (_reaction != null && game.winner == null)
              Positioned(
                right: 16,
                bottom: 96,
                child: MascotReaction(
                  key: ValueKey(_reactionSeq),
                  kind: _reaction!,
                  onDone: () => setState(() => _reaction = null),
                ),
              ),
            if (game.winner != null) WinOverlay(game: game),
          ],
        ),
        backgroundColor: scheme.surface,
      ),
    );
  }

  /// The labeled mode switch lives with the input it changes (audit #4).
  Widget _modeSwitch(InputMode inputMode) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: KaatoSpacing.xs),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: KaatoLayout.maxColumn),
          child: AdaptiveChoice<InputMode>(
            options: [
              ChoiceOption(
                value: InputMode.pins,
                icon: KaatoIcons.tap,
                label: l10n.tapPins,
              ),
              ChoiceOption(
                value: InputMode.pad,
                icon: KaatoIcons.board,
                label: l10n.numberPad,
              ),
            ],
            selected: inputMode,
            onSelected: (_) => ref.read(inputModeProvider.notifier).toggle(),
          ),
        ),
      ),
    );
  }

  Widget _inputArea(Game game, InputMode inputMode) {
    final l10n = AppLocalizations.of(context)!;
    final current = game.currentSideIndex;

    if (inputMode == InputMode.pad) {
      return Column(
        children: [
          _modeSwitch(inputMode),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(KaatoSpacing.lg),
                child: NumberPad(
                  pointsNeeded: current == null
                      ? 0
                      : game.pointsNeeded(current),
                  overshootPenalty:
                      game.rules.overshootPolicy != OvershootPolicy.none,
                  onScore: game.winner != null ? (_) {} : _padScore,
                ),
              ),
            ),
          ),
        ],
      );
    }

    final throwScore = Throw.pins(_selected).score;
    final wouldBust =
        current != null &&
        throwScore > game.pointsNeeded(current) &&
        game.rules.overshootPolicy != OvershootPolicy.none;

    return Column(
      children: [
        _modeSwitch(inputMode),
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: PinDiagram(
                selected: _selected,
                onToggle: game.winner != null
                    ? null
                    : (pin) {
                        Haptics.selection(ref);
                        setState(() {
                          _selected.contains(pin)
                              ? _selected.remove(pin)
                              : _selected.add(pin);
                        });
                      },
              ),
            ),
          ),
        ),
        BottomActionBar(
          actions: [
            BottomAction(
              label: l10n.miss,
              primary: false,
              onPressed: game.winner != null || _selected.isNotEmpty
                  ? null
                  : _confirm,
            ),
            BottomAction(
              label: wouldBust
                  ? l10n.overshootWarning(game.rules.overshootResult()!)
                  : l10n.confirmThrowCount(throwScore),
              flex: 2,
              color: wouldBust ? KaatoPalette.amber : null,
              onColor: wouldBust ? KaatoPalette.ink : null,
              onPressed: game.winner != null || _selected.isEmpty
                  ? null
                  : _confirm,
            ),
          ],
        ),
      ],
    );
  }
}

class _Standings extends ConsumerWidget {
  const _Standings({required this.game, this.vertical = false});

  final Game game;

  /// Vertical stacking for the wide (iPad) side-by-side layout.
  final bool vertical;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final sideColors = ref.watch(sideColorsProvider);
    final cards = <Widget>[
      for (var i = 0; i < game.sideStates.length; i++)
        _wrap(
          vertical,
          ActiveSideCard(
            isActive: i == game.currentSideIndex,
            child: _SideCard(
              state: game.sideStates[i],
              isActive: i == game.currentSideIndex,
              needsLine: l10n.needsExactly(game.pointsNeeded(i)),
              missLimit: game.rules.missLimit,
              color:
                  playerColors[(sideColors[game.sides[i].id] ?? i) %
                      playerColors.length],
            ),
          ),
        ),
    ];
    if (vertical) {
      return Padding(
        padding: const EdgeInsets.all(KaatoSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final card in cards)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: KaatoSpacing.xs),
                child: card,
              ),
          ],
        ),
      );
    }
    // Up to three sides share one strip; more wrap into rows of ≤3 so a
    // card never drops below a readable width (number kubb allows up to
    // eight sides).
    final perRow = cards.length <= maxPerRow
        ? cards.length
        : (cards.length / (cards.length / maxPerRow).ceil()).ceil();
    return Padding(
      padding: const EdgeInsets.all(KaatoSpacing.lg),
      child: Column(
        children: [
          for (var start = 0; start < cards.length; start += perRow)
            Row(
              children: [
                for (var i = start; i < start + perRow; i++)
                  i < cards.length ? Expanded(child: cards[i]) : const Spacer(),
              ],
            ),
        ],
      ),
    );
  }

  static const int maxPerRow = 3;

  /// Stacked vertically the cards size themselves; in a strip the row
  /// builder wraps each one in [Expanded].
  Widget _wrap(bool vertical, Widget child) => child;
}

class _SideCard extends StatelessWidget {
  const _SideCard({
    required this.state,
    required this.isActive,
    required this.needsLine,
    required this.missLimit,
    required this.color,
  });

  final SideState state;
  final bool isActive;
  final String needsLine;
  final int missLimit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onColor = isActive ? scheme.onPrimaryContainer : scheme.onSurface;
    final danger = KaatoPalette.danger(Theme.of(context).brightness);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ColorDotName(color: color, name: state.side.name, textColor: onColor),
        // Scales down in a crowded strip instead of painting past the card.
        Align(
          alignment: Alignment.centerLeft,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: RollingNumber(
              value: state.score,
              style:
                  KaatoType.score(
                    size: KaatoType.stepScoreLg,
                    color: state.isEliminated ? danger : onColor,
                  ).copyWith(
                    decoration: state.isEliminated
                        ? TextDecoration.lineThrough
                        : null,
                  ),
            ),
          ),
        ),
        if (isActive)
          Text(needsLine, style: KaatoType.caption.copyWith(color: onColor)),
        // Miss dots fade in on the first miss (audit #6) and deep-link to
        // their exact rule card (SPEC.md §3.6). The slot is reserved (no
        // layout jump) and tall enough to be a legal tap target.
        SizedBox(
          height: KaatoTap.min,
          child: IgnorePointer(
            ignoring: state.missStreak == 0,
            child: AnimatedOpacity(
              duration: KaatoMotion.resolve(context, KaatoMotion.base),
              opacity: state.missStreak > 0 ? 1 : 0,
              child: InkWell(
                onTap: () =>
                    showRulesPanel(context, categoryId: RuleCategoryIds.misses),
                child: Semantics(
                  button: true,
                  hint: AppLocalizations.of(context)!.opensRuleHint,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: DotRow(
                      count: missLimit,
                      filled: state.missStreak,
                      activeColor: KaatoPalette.berry,
                      idleColor: onColor.withValues(alpha: KaatoAlpha.dotIdle),
                      padding: EdgeInsets.zero,
                      semanticLabel: AppLocalizations.of(context)!
                          .missesSemantics(state.missStreak, missLimit),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
