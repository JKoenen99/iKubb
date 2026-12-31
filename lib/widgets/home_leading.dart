import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import 'chrome_action.dart';

/// App bar leading fallback so no screen is ever a dead end: when the
/// navigator has history the default back button appears; otherwise a
/// home button takes over (screens are often reached via `go`, which
/// replaces the stack).
ChromeAction? homeLeading(BuildContext context) {
  if (Navigator.of(context).canPop()) return null; // default back button
  return ChromeAction(
    label: AppLocalizations.of(context)!.homeLabel,
    icon: Icons.home_outlined,
    symbol: 'house',
    onPressed: () => context.go('/'),
  );
}
