import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/icons.dart';
import '../../theme/palette.dart';
import '../../theme/tokens.dart';
import '../settings/haptics.dart';

/// Five tappable stars (HIG: ≥44pt targets, each with a VoiceOver label
/// "n of 5 stars", selected state on the chosen one). Amber stars echo the
/// win confetti; the idle outline keeps shape as the second channel.
class StarRating extends ConsumerWidget {
  const StarRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = KaatoIconSize.display,
    this.idleColor,
  });

  /// 0 = nothing picked yet.
  final int value;
  final ValueChanged<int> onChanged;
  final double size;
  final Color? idleColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final idle =
        idleColor ??
        Theme.of(context).colorScheme.onSurface
            .withValues(alpha: KaatoAlpha.dotIdle);
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var star = 1; star <= 5; star++)
          Semantics(
            selected: star == value,
            child: IconButton(
              tooltip: l10n.feedbackStarsSemantics(star),
              iconSize: size,
              constraints: const BoxConstraints(
                minWidth: KaatoTap.min,
                minHeight: KaatoTap.min,
              ),
              onPressed: () {
                Haptics.selection(ref);
                onChanged(star);
              },
              icon: Icon(
                star <= value ? KaatoIcons.starFilled : KaatoIcons.star,
                color: star <= value ? KaatoPalette.amber : idle,
              ),
            ),
          ),
      ],
    );
  }
}
