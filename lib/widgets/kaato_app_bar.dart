import 'package:flutter/material.dart';

import '../theme/glass.dart';
import '../theme/icons.dart';
import '../theme/native_chrome.dart';
import '../theme/tokens.dart';
import 'chrome_action.dart';
import 'home_leading.dart';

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
    this.scrollEdge = true,
  });

  final Widget? title;

  /// Null gives the back button when there is somewhere to go back to.
  final ChromeAction? leading;
  final List<ChromeAction> actions;

  /// Off over a full-screen overlay, where nothing scrolls beneath.
  final bool scrollEdge;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  /// Room the native bar uses for a group of [count] buttons, with its
  /// margin to the edge of the screen.
  static double _groupWidth(int count) =>
      count == 0 ? 0 : KaatoSpacing.lg + count * 51;

  ChromeAction? _leading(BuildContext context) {
    if (leading != null) return leading;
    if (!canGoBack(context)) return null;
    return ChromeAction(
      label: MaterialLocalizations.of(context).backButtonTooltip,
      icon: KaatoIcons.back,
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
      flexibleSpace: scrollEdge ? const ScrollEdge() : null,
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
    return AppBar(
      automaticallyImplyLeading: false,
      flexibleSpace: Stack(
        fit: StackFit.expand,
        children: [
          if (scrollEdge) const ScrollEdge(),
          SafeArea(
            bottom: false,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (title case final title?)
                  // Centered while that fits, else shifted off the wider
                  // group, as UIKit places its own titles.
                  NavigationToolbar(
                    middleSpacing: KaatoSpacing.sm,
                    leading: SizedBox(width: _groupWidth(lead == null ? 0 : 1)),
                    trailing: SizedBox(width: _groupWidth(actions.length)),
                    middle: Semantics(
                      header: true,
                      // The same ceiling AppBar puts on its title.
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.34,
                        child: DefaultTextStyle(
                          style: Theme.of(context).appBarTheme.titleTextStyle!,
                          maxLines: 1,
                          softWrap: false,
                          child: FittedBox(fit: BoxFit.scaleDown, child: title),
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
              surface.withValues(alpha: KaatoAlpha.scrim),
              surface.withValues(alpha: 0),
            ],
            // Solid behind the title or the summary line, then gone.
            stops: const [0, 0.85, 1],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}
