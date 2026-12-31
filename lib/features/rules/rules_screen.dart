import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/home_leading.dart';
import 'rules_view.dart';
import '../../theme/glass.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../widgets/chrome_action.dart';
import '../../widgets/kaato_app_bar.dart';

/// Full-screen rules reference — the target of the onboarding
/// "Teach me the game" fork and the Home rules button. In-game, the same
/// content opens as a slide-over panel via [showRulesPanel].
class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      extendBodyBehindAppBar: LiquidGlass.isCupertino(context),
      appBar: KaatoAppBar(
        title: Text(l10n.rules),
        leading: homeLeading(context),
        actions: [
          // Replay the "Teach me the game" tour any time (SPEC.md §3.1).
          ChromeAction(
            label: l10n.teachMe,
            icon: KaatoIcons.learn,
            symbol: 'graduationcap',
            onPressed: () => context.push('/tour'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: KaatoLayout.maxPanel),
            child: const RulesView(),
          ),
        ),
      ),
    );
  }
}
