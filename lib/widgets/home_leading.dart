import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../theme/icons.dart';
import 'chrome_action.dart';

/// Whether there is a screen beneath this one. Asks the route and not the
/// navigator, which also counts a sheet or dialog on top of the screen.
bool canGoBack(BuildContext context) =>
    ModalRoute.of(context)?.impliesAppBarDismissal ?? false;

/// App bar leading fallback so no screen is ever a dead end: when the
/// navigator has history the default back button appears; otherwise a
/// home button takes over (screens are often reached via `go`, which
/// replaces the stack).
ChromeAction? homeLeading(BuildContext context) {
  if (canGoBack(context)) return null; // default back button
  return ChromeAction(
    label: AppLocalizations.of(context)!.homeLabel,
    icon: KaatoIcons.home,
    symbol: 'house',
    onPressed: () => context.go('/'),
  );
}
