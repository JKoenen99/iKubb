import 'package:flutter/material.dart';

import '../theme/glass.dart';
import '../theme/native_chrome.dart';
import '../theme/tokens.dart';

/// One button of a [BottomActionBar].
class BottomAction {
  const BottomAction({
    required this.label,
    required this.onPressed,
    this.primary = true,
    this.flex = 1,
    this.icon,
    this.symbol,
    this.color,
    this.onColor,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;

  /// The one tinted action of the screen (HIG: tint sparingly); the others
  /// are monochrome.
  final bool primary;

  /// Share of the row's width.
  final int flex;

  /// Trailing icon, with its SF Symbol.
  final IconData? icon;
  final String? symbol;

  /// Fill and label of a primary action that carries a warning; the brand
  /// pair by default.
  final Color? color;
  final Color? onColor;
}

/// A screen's bottom action row. On iOS the buttons are glass and float
/// separately above the content, with no bar behind them: glass never
/// sits on glass. Elsewhere it is a plain row of Material buttons.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.actions, this.expand = true});

  final List<BottomAction> actions;

  /// False sizes a single button to its label (the wide setup bar).
  final bool expand;

  static const double _height = 56;

  /// Width of a button that does not [expand].
  static const double _compactWidth = 200;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const padding = EdgeInsets.fromLTRB(
      KaatoSpacing.lg,
      KaatoSpacing.sm,
      KaatoSpacing.lg,
      KaatoSpacing.lg,
    );
    if (NativeChrome.isAvailable) {
      // Grows with Dynamic Type; the labels are single-line.
      final height =
          _height -
          KaatoSpacing.xl +
          MediaQuery.textScalerOf(context).scale(KaatoSpacing.xl);
      return Padding(
        padding: padding - const EdgeInsets.all(NativeButtons.bleed),
        child: SizedBox(
          height: height + 2 * NativeButtons.bleed,
          width: expand ? null : _compactWidth + 2 * NativeButtons.bleed,
          child: NativeButtons(
            onAction: (id) => actions[int.parse(id)].onPressed?.call(),
            buttons: [
              for (final (i, action) in actions.indexed)
                {
                  'id': '$i',
                  'title': action.label,
                  'label': action.label,
                  'symbol': action.symbol,
                  'enabled': action.onPressed != null,
                  'primary': action.primary,
                  'flex': action.flex,
                  'tint': (action.color ?? scheme.primaryContainer).toARGB32(),
                  'onTint': (action.onColor ?? scheme.onPrimaryContainer)
                      .toARGB32(),
                },
            ],
          ),
        ),
      );
    }
    final cupertino = LiquidGlass.isCupertino(context);
    return Padding(
      padding: cupertino ? padding : padding.copyWith(top: 0),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (final (i, action) in actions.indexed) ...[
            if (i > 0) const SizedBox(width: KaatoSpacing.md),
            if (expand)
              Expanded(
                flex: action.flex,
                child: _MaterialAction(action, glass: cupertino),
              )
            else
              _MaterialAction(action, glass: cupertino),
          ],
        ],
      ),
    );
  }
}

class _MaterialAction extends StatelessWidget {
  const _MaterialAction(this.action, {required this.glass});

  final BottomAction action;
  final bool glass;

  @override
  Widget build(BuildContext context) {
    final label = Text(action.label);
    if (!action.primary) {
      if (!glass) {
        return FilledButton.tonal(onPressed: action.onPressed, child: label);
      }
      return KaatoGlass(
        child: FilledButton.tonal(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            foregroundColor: Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: action.onPressed,
          child: label,
        ),
      );
    }
    final style = action.color == null
        ? null
        : FilledButton.styleFrom(
            backgroundColor: action.color,
            foregroundColor: action.onColor,
          );
    if (action.icon case final icon?) {
      return FilledButton.icon(
        style: style,
        onPressed: action.onPressed,
        iconAlignment: IconAlignment.end,
        icon: Icon(icon, size: KaatoIconSize.md),
        label: label,
      );
    }
    return FilledButton(
      style: style,
      onPressed: action.onPressed,
      child: label,
    );
  }
}
