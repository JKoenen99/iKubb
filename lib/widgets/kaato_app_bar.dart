import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/glass.dart';
import '../theme/native_chrome.dart';
import '../theme/tokens.dart';
import 'chrome_action.dart';

/// The one app bar. On an iPhone or iPad its buttons are a real
/// `UINavigationBar`, which draws and groups them in Liquid Glass; the
/// title stays in Flutter for the brand font, on a soft scroll edge that
/// keeps it legible over what scrolls beneath. Elsewhere it is a plain
/// Material [AppBar] with the same parts.
///
/// Pair it with `extendBodyBehindAppBar: LiquidGlass.isCupertino(context)`
/// on the Scaffold so content really does flow under the bar.
class KaatoAppBar extends StatelessWidget implements PreferredSizeWidget {
  const KaatoAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
  });

  final Widget? title;

  /// Null gives the back button when there is somewhere to go back to.
  final ChromeAction? leading;
  final List<ChromeAction> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  /// Width the native bar uses per button, and around a group.
  static const double _buttonWidth = 48;
  static const double _groupMargin = KaatoSpacing.xl;

  ChromeAction? _leading(BuildContext context) {
    if (leading != null) return leading;
    if (!Navigator.of(context).canPop()) return null;
    return ChromeAction(
      label: MaterialLocalizations.of(context).backButtonTooltip,
      icon: Icons.arrow_back_ios_new,
      symbol: 'chevron.backward',
      onPressed: () => Navigator.of(context).maybePop(),
      button: const BackButton(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lead = _leading(context);
    if (NativeChrome.isAvailable) return _native(context, lead);

    final buttons = [for (final a in actions) a.toMaterial(context)];
    if (!LiquidGlass.isCupertino(context)) {
      return AppBar(
        title: title,
        leading: lead?.toMaterial(context),
        actions: buttons,
      );
    }
    return AppBar(
      title: title,
      flexibleSpace: const ScrollEdge(),
      leadingWidth: lead == null ? null : kToolbarHeight + KaatoSpacing.sm,
      leading: lead == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(left: KaatoSpacing.sm),
              child: Center(
                child: GlassGroup(children: [lead.toMaterial(context)]),
              ),
            ),
      actions: buttons.isEmpty
          ? const []
          : [
              Padding(
                padding: const EdgeInsets.only(right: KaatoSpacing.sm),
                child: Center(child: GlassGroup(children: buttons)),
              ),
            ],
    );
  }

  Widget _native(BuildContext context, ChromeAction? lead) {
    // Centered between equal margins, so it never runs under a button.
    final widest = math.max(lead == null ? 0 : 1, actions.length);
    return AppBar(
      automaticallyImplyLeading: false,
      flexibleSpace: Stack(
        fit: StackFit.expand,
        children: [
          const ScrollEdge(),
          SafeArea(
            bottom: false,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (title case final title?)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: widest * _buttonWidth + _groupMargin,
                    ),
                    child: Center(
                      child: Semantics(
                        header: true,
                        // The same ceiling AppBar puts on its title.
                        child: MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.34,
                          child: DefaultTextStyle(
                            style: Theme.of(context)
                                .appBarTheme
                                .titleTextStyle!,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            child: title,
                          ),
                        ),
                      ),
                    ),
                  ),
                NativeChromeView(
                  kind: 'bar',
                  params: {
                    'leading': [?lead?.toNative('leading')],
                    'trailing': [
                      for (final (i, a) in actions.indexed) a.toNative('$i'),
                    ],
                  },
                  onAction: (id) => id == 'leading'
                      ? lead?.handle(id)
                      : actions[int.parse(id.split('/').first)].handle(id),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The scroll edge of iOS 26: the page color fades in towards the edge of
/// the display, so chrome keeps its contrast over what scrolls beneath.
class ScrollEdge extends StatelessWidget {
  const ScrollEdge({super.key, this.bottom = false});

  /// Under a bottom bar instead of a top one.
  final bool bottom;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: bottom ? Alignment.bottomCenter : Alignment.topCenter,
            end: bottom ? Alignment.topCenter : Alignment.bottomCenter,
            colors: [
              surface.withValues(alpha: KaatoAlpha.scrim),
              surface.withValues(alpha: 0),
            ],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}
