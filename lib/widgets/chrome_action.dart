import 'package:flutter/material.dart';

import '../theme/glass.dart';
import '../theme/native_chrome.dart';
import '../theme/tokens.dart';

/// One button in the chrome of a screen, described once and drawn by the
/// platform: a UIKit glass button with an SF Symbol on iOS, a Material
/// button with [icon] elsewhere.
class ChromeAction {
  const ChromeAction({
    required this.label,
    required this.icon,
    required this.symbol,
    required this.onPressed,
    this.menu = const [],
    this.showLabel = false,
    this.button,
  });

  /// The visible text with [showLabel], else the accessibility label and
  /// tooltip.
  final String label;
  final IconData icon;

  /// SF Symbol name of [icon].
  final String symbol;

  /// Null disables the button. Unused with a [menu].
  final VoidCallback? onPressed;

  /// Makes this a button that opens a menu.
  final List<ChromeMenuItem> menu;

  /// Text instead of the icon, for actions no symbol says well ("Skip").
  final bool showLabel;

  /// Replaces the Material button, for the framework's own back button.
  final Widget? button;

  Map<String, Object?> toNative(String id) => {
    'id': id,
    'label': label,
    'symbol': symbol,
    if (showLabel) 'title': label,
    'enabled': onPressed != null || menu.isNotEmpty,
    if (menu.isNotEmpty)
      'menu': [
        for (final (i, item) in menu.indexed)
          {
            'id': '$id/$i',
            'label': item.label,
            'symbol': item.symbol,
            'destructive': item.isDestructive,
          },
      ],
  };

  /// Runs what UIKit reported as tapped: this button, or `/n` in its menu.
  void handle(String id) {
    final slash = id.indexOf('/');
    if (slash < 0) return onPressed?.call();
    menu[int.parse(id.substring(slash + 1))].onSelected();
  }

  Widget toMaterial(BuildContext context) {
    if (button case final button?) return button;
    if (menu.isNotEmpty) {
      return PopupMenuButton<ChromeMenuItem>(
        icon: Icon(icon),
        tooltip: label,
        onSelected: (item) => item.onSelected(),
        itemBuilder: (context) => [
          for (final item in menu)
            PopupMenuItem(
              value: item,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(item.icon),
                title: Text(item.label),
              ),
            ),
        ],
      );
    }
    if (showLabel) return TextButton(onPressed: onPressed, child: Text(label));
    return IconButton(tooltip: label, onPressed: onPressed, icon: Icon(icon));
  }
}

/// A row in the menu of a [ChromeAction].
class ChromeMenuItem {
  const ChromeMenuItem({
    required this.label,
    required this.icon,
    required this.symbol,
    required this.onSelected,
    this.isDestructive = false,
  });

  final String label;
  final IconData icon;
  final String symbol;
  final VoidCallback onSelected;
  final bool isDestructive;
}

/// A single button floating over the content (Home settings, scoreboard
/// close): a round glass button on iOS, a plain icon button elsewhere.
class FloatingChromeButton extends StatelessWidget {
  const FloatingChromeButton(this.action, {super.key});

  final ChromeAction action;

  @override
  Widget build(BuildContext context) {
    if (NativeChrome.isAvailable) {
      return Padding(
        // With the bleed this is the 16 pt margin of a navigation bar, so
        // the button lines up with the ones on other screens.
        padding: const EdgeInsets.symmetric(horizontal: KaatoSpacing.sm),
        child: SizedBox.square(
          dimension: kMinInteractiveDimension + 2 * NativeButtons.bleed,
          child: NativeButtons(
            buttons: [action.toNative('button')],
            onAction: action.handle,
          ),
        ),
      );
    }
    final button = action.toMaterial(context);
    return LiquidGlass.isCupertino(context)
        ? Padding(
            padding: const EdgeInsets.all(KaatoSpacing.sm),
            child: GlassGroup(children: [button]),
          )
        : Padding(
            padding: const EdgeInsets.all(KaatoSpacing.sm),
            child: button,
          );
  }
}
