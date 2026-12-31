import 'package:flutter/widgets.dart';

/// Icons for content, from Phosphor Icons (regular weight, MIT): thin, even
/// strokes with round ends that sit well next to Baloo 2, and a set that
/// has the outdoors in it. Chrome on iOS keeps SF Symbols
/// (docs/LIQUID_GLASS.md).
///
/// Named by what they mean in Kaato. To add one, look up the codepoint in
/// the `style.css` of `@phosphor-icons/web`.
abstract final class KaatoIcons {
  static const _family = 'Phosphor';

  /// tree-evergreen: the field.
  static const evergreen = IconData(0xe6dc, fontFamily: _family);

  /// person-simple-throw
  static const throwing = IconData(0xe732, fontFamily: _family);

  /// hash: points.
  static const hash = IconData(0xe2a2, fontFamily: _family);

  /// arrow-u-up-left: dropping back after an overshoot.
  static const fallBack = IconData(0xe08a, fontFamily: _family);

  /// x-circle
  static const miss = IconData(0xe4f8, fontFamily: _family);

  static const trophy = IconData(0xe67e, fontFamily: _family);

  /// users-three
  static const teams = IconData(0xe68e, fontFamily: _family);

  /// caret-right
  static const disclosure = IconData(0xe13a, fontFamily: _family);

  /// magnifying-glass
  static const search = IconData(0xe30c, fontFamily: _family);

  /// x
  static const close = IconData(0xe4f6, fontFamily: _family);
}
