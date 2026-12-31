import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Every icon Flutter draws, from Phosphor Icons (regular weight, MIT): thin, even
/// strokes with round ends that sit well next to Baloo 2, and a set that
/// has the outdoors in it. Chrome on iOS keeps SF Symbols
/// (docs/LIQUID_GLASS.md).
///
/// Named by what they mean in Kaato. To add one, look up the codepoint in
/// the `style.css` of `@phosphor-icons/web`.
abstract final class KaatoIcons {
  static const _family = 'Phosphor';
  static const _fill = 'PhosphorFill';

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

  /// house
  static const home = IconData(0xe2c2, fontFamily: _family);

  /// question
  static const help = IconData(0xe3e8, fontFamily: _family);

  /// arrow-counter-clockwise
  static const undo = IconData(0xe038, fontFamily: _family);

  /// gear-six
  static const settings = IconData(0xe272, fontFamily: _family);

  /// graduation-cap
  static const learn = IconData(0xe62c, fontFamily: _family);

  /// caret-left
  static const back = IconData(0xe138, fontFamily: _family);

  /// ranking
  static const scoreboard = IconData(0xed62, fontFamily: _family);

  /// chart-bar
  static const stats = IconData(0xe150, fontFamily: _family);

  /// arrow-clockwise
  static const restart = IconData(0xe036, fontFamily: _family);

  /// hand-tap
  static const tap = IconData(0xec90, fontFamily: _family);

  /// grid-nine
  static const board = IconData(0xec8c, fontFamily: _family);

  /// play
  static const play = IconData(0xe3d0, fontFamily: _family);

  /// skip-forward
  static const skip = IconData(0xe5a6, fontFamily: _family);

  /// circle-half
  static const theme = IconData(0xe18c, fontFamily: _family);

  /// translate
  static const language = IconData(0xe4a2, fontFamily: _family);

  /// vibrate
  static const haptics = IconData(0xe4d8, fontFamily: _family);

  /// eye
  static const keepAwake = IconData(0xe220, fontFamily: _family);

  /// book-open
  static const rules = IconData(0xe0e6, fontFamily: _family);

  /// chat-circle-text
  static const feedback = IconData(0xe16e, fontFamily: _family);

  /// scroll
  static const licenses = IconData(0xeb7a, fontFamily: _family);

  /// palette
  static const palette = IconData(0xe6c8, fontFamily: _family);

  /// shuffle
  static const shuffle = IconData(0xe422, fontFamily: _family);

  /// arrows-down-up
  static const swap = IconData(0xe098, fontFamily: _family);

  /// arrow-right
  static const forward = IconData(0xe06c, fontFamily: _family);

  /// broom
  static const clearAll = IconData(0xec54, fontFamily: _family);

  /// trash
  static const delete = IconData(0xe4a6, fontFamily: _family);

  /// caret-down
  static const expand = IconData(0xe136, fontFamily: _family);

  /// minus
  static const minus = IconData(0xe32a, fontFamily: _family);

  /// plus
  static const add = IconData(0xe3d4, fontFamily: _family);

  /// check
  static const check = IconData(0xe182, fontFamily: _family);

  /// circle
  static const dot = IconData(0xe18a, fontFamily: _family);

  /// flag
  static const flag = IconData(0xe244, fontFamily: _family);

  /// star
  static const star = IconData(0xe46a, fontFamily: _family);

  /// person-arms-spread
  static const accessibility = IconData(0xecfe, fontFamily: _family);

  // Filled, for a state that is on and for small artwork.

  /// star
  static const starFilled = IconData(0xe46a, fontFamily: _fill);

  /// circle
  static const dotFilled = IconData(0xe18a, fontFamily: _fill);

  /// trophy
  static const trophyFilled = IconData(0xe67e, fontFamily: _fill);

  /// x-circle
  static const missFilled = IconData(0xe4f8, fontFamily: _fill);

  // The two glyphs every platform draws its own way.
  static const _moreIos = IconData(0xe1fe, fontFamily: _family);
  static const _moreAndroid = IconData(0xe208, fontFamily: _family);
  static const _shareIos = IconData(0xeaf0, fontFamily: _family);
  static const _shareAndroid = IconData(0xe408, fontFamily: _family);

  static bool get _cupertino =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  /// dots-three, or dots-three-vertical
  static IconData get more => _cupertino ? _moreIos : _moreAndroid;

  /// export, or share-network
  static IconData get share => _cupertino ? _shareIos : _shareAndroid;
}
