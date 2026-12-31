import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scoring_engine/scoring_engine.dart';

import '../../l10n/app_localizations.dart';
import '../game/game_controller.dart';
import 'rule_illustrations.dart';
import 'rules_content.dart';
import '../../theme/glass.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../widgets/disclosure_group.dart';
import '../../widgets/section_header.dart';

/// Opens the rules reference as a slide-over panel — reachable from any
/// screen so nobody leaves a game to settle an argument (SPEC.md §3.6).
/// [categoryId] deep-links to a category, arriving with it expanded.
Future<void> showRulesPanel(BuildContext context, {String? categoryId}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: KaatoLayout.maxPanel),
    // On iOS the glass sheet draws its own grabber.
    showDragHandle: !LiquidGlass.isCupertino(context),
    builder: (context) => glassSheet(
      context,
      DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        minChildSize: 0.4,
        builder: (context, scrollController) => RulesView(
          scrollController: scrollController,
          initialCategoryId: categoryId,
        ),
      ),
      tall: true,
    ),
  );
}

/// The categorized rules reference, laid out like an iOS grouped list: one
/// card of category rows that open in place, and the house rules in play
/// below it. Search flattens the categories into the matching rules.
class RulesView extends ConsumerStatefulWidget {
  const RulesView({super.key, this.scrollController, this.initialCategoryId});

  final ScrollController? scrollController;
  final String? initialCategoryId;

  @override
  ConsumerState<RulesView> createState() => _RulesViewState();
}

class _RulesViewState extends ConsumerState<RulesView> {
  final _searchController = TextEditingController();
  String _query = '';
  late final _expanded = <String>{?widget.initialCategoryId};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    var categories = buildRulesContent(l10n);
    // A deep-linked category leads the list: it arrives expanded AND
    // in view, so the answer is on screen before anyone scrolls.
    if (widget.initialCategoryId case final target?) {
      categories = [
        for (final c in categories)
          if (c.id == target) c,
        for (final c in categories)
          if (c.id != target) c,
      ];
    }
    final query = _query.trim().toLowerCase();

    bool matches(RuleCard c) =>
        c.title.toLowerCase().contains(query) ||
        c.body.toLowerCase().contains(query) ||
        (c.detail?.toLowerCase().contains(query) ?? false);

    final searchResults = query.isEmpty
        ? const <RuleCard>[]
        : [for (final cat in categories) ...cat.cards.where(matches)];

    return ListView(
      controller: widget.scrollController,
      // Full-screen the bar is transparent on iOS: start below it. In the
      // sheet the safe area is already consumed, so this adds nothing.
      padding: EdgeInsets.fromLTRB(
        KaatoSpacing.lg,
        MediaQuery.paddingOf(context).top + KaatoSpacing.sm,
        KaatoSpacing.lg,
        KaatoSpacing.xl,
      ),
      children: [
        TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.rulesSearchHint,
            prefixIcon: const Icon(KaatoIcons.search),
            // A clear affordance, also the way out of "no results".
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: l10n.clearSearch,
                    icon: const Icon(KaatoIcons.close),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  ),
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: KaatoSpacing.lg),
        if (query.isNotEmpty)
          if (searchResults.isEmpty)
            Padding(
              padding: const EdgeInsets.all(KaatoSpacing.xl),
              child: Text(l10n.rulesNoResults, textAlign: TextAlign.center),
            )
          else
            GroupedCard(
              children: [
                for (final card in searchResults)
                  Padding(
                    padding: const EdgeInsets.all(KaatoSpacing.lg),
                    child: _Rule(card: card),
                  ),
              ],
            )
        else ...[
          GroupedCard(
            dividerIndent: DisclosureRow.textInset,
            children: [
              for (final category in categories)
                DisclosureRow(
                  icon: category.icon,
                  title: category.title,
                  expanded: _expanded.contains(category.id),
                  onToggle: () => setState(() {
                    if (!_expanded.remove(category.id)) {
                      _expanded.add(category.id);
                    }
                  }),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, card) in category.cards.indexed) ...[
                        if (i > 0) const SizedBox(height: KaatoSpacing.xl),
                        _Rule(card: card),
                      ],
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: KaatoSpacing.xl),
          SectionHeader(l10n.activeRulesLabel),
          const SizedBox(height: KaatoSpacing.sm),
          _ActiveRules(rules: ref.watch(gameControllerProvider).rules),
        ],
      ],
    );
  }
}

/// The active house rules, label and value per row: the reference always
/// matches the game being played.
class _ActiveRules extends StatelessWidget {
  const _ActiveRules({required this.rules});

  final GameRules rules;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final policy = switch (rules.overshootPolicy) {
      OvershootPolicy.resetToFixed => l10n.policyReset(
        rules.overshootResetValue,
      ),
      OvershootPolicy.resetToHalfTarget =>
        '${l10n.policyHalf} (${rules.overshootResult()})',
      OvershootPolicy.none => l10n.policyNone,
    };
    return GroupedCard(
      children: [
        ValueRow(label: l10n.targetScore, value: '${rules.targetScore}'),
        ValueRow(label: l10n.catOvershoot, value: policy),
        ValueRow(
          label: l10n.eliminationRule,
          value: rules.eliminationEnabled
              ? '${rules.missLimit}'
              : l10n.offLabel,
        ),
      ],
    );
  }
}

/// One rule as plain text on the card it sits on: no box of its own, and
/// the detail in view, because opening the category already asked for it.
class _Rule extends StatelessWidget {
  const _Rule({required this.card});

  final RuleCard card;

  @override
  Widget build(BuildContext context) {
    final quiet = Theme.of(context).colorScheme.onSurface
        .withValues(alpha: KaatoAlpha.faded);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(card.title, style: KaatoType.emphasis),
        const SizedBox(height: KaatoSpacing.xs),
        Text(card.body, style: TextStyle(color: quiet)),
        if (card.detail case final detail?) ...[
          const SizedBox(height: KaatoSpacing.xs),
          Text(detail, style: TextStyle(color: quiet)),
        ],
        // Illustrations are decorative: the title and body carry the rule,
        // so VoiceOver skips the drawn numbers and initials.
        if (ruleIllustration(card.id) case final illustration?)
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(top: KaatoSpacing.lg),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: illustration,
              ),
            ),
          ),
      ],
    );
  }
}
