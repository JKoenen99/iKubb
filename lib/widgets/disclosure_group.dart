import 'package:flutter/material.dart';

import '../theme/icons.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';

/// Rows on one quiet card with a hairline between them, like the inset
/// grouped list of iOS.
class GroupedCard extends StatelessWidget {
  const GroupedCard({
    super.key,
    required this.children,
    this.dividerIndent = KaatoSpacing.lg,
  });

  final List<Widget> children;

  /// Where the hairline starts: at the text of the rows, not at the edge.
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(KaatoRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) Divider(height: 1, indent: dividerIndent),
            child,
          ],
        ],
      ),
    );
  }
}

/// A row that opens in place, after SwiftUI's DisclosureGroup: the chevron
/// points at the row when closed and down when open. The parent holds
/// [expanded], so the state survives the row scrolling away.
class DisclosureRow extends StatelessWidget {
  const DisclosureRow({
    super.key,
    required this.icon,
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final bool expanded;
  final VoidCallback onToggle;

  /// Shown below the row while [expanded], aligned with the title.
  final Widget child;

  /// Leading edge of the title; use it as [GroupedCard.dividerIndent].
  static const double textInset =
      KaatoSpacing.lg + KaatoIconSize.lg + KaatoSpacing.md;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final duration = KaatoMotion.resolve(context, KaatoMotion.base);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Semantics(
            button: true,
            expanded: expanded,
            child: InkWell(
              onTap: onToggle,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: kMinInteractiveDimension,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KaatoSpacing.lg,
                    vertical: KaatoSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Icon(icon, size: KaatoIconSize.lg, color: scheme.primary),
                      const SizedBox(width: KaatoSpacing.md),
                      Expanded(
                        child: Text(
                          title,
                          style: KaatoType.emphasis.copyWith(
                            fontSize: KaatoType.stepLabel,
                          ),
                        ),
                      ),
                      const SizedBox(width: KaatoSpacing.md),
                      AnimatedRotation(
                        turns: expanded ? 0.25 : 0,
                        duration: duration,
                        curve: KaatoMotion.standard,
                        child: Icon(
                          KaatoIcons.disclosure,
                          size: KaatoIconSize.sm,
                          color: scheme.onSurface.withValues(
                            alpha: KaatoAlpha.faded,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: duration,
          curve: KaatoMotion.standard,
          alignment: Alignment.topCenter,
          child: expanded
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(
                    textInset,
                    KaatoSpacing.xs,
                    KaatoSpacing.lg,
                    KaatoSpacing.xl,
                  ),
                  child: child,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// A label with its value on the trailing edge, read as one item.
class ValueRow extends StatelessWidget {
  const ValueRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: KaatoSpacing.lg,
          vertical: KaatoSpacing.md,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(label)),
            const SizedBox(width: KaatoSpacing.md),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface
                      .withValues(alpha: KaatoAlpha.faded),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
