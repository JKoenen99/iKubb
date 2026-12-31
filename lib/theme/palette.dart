import 'dart:ui';

/// Design tokens: "Scandinavian modern, Viking soul".
///
/// Light birchwood neutrals for surfaces, deep forest greens for primary
/// actions and brand, a four-tone wood ramp (sanded oak → bark) for
/// accents, off-black ink for text. See SPEC.md §4 and
/// docs/WOOD_PALETTE.md.
abstract final class KaatoPalette {
  // Birchwood neutrals (light surfaces)
  static const birchLight = Color(0xFFF5EFE6);
  static const birch = Color(0xFFE8DCC8);

  // Forest greens (brand / primary)
  static const forest = Color(0xFF2F4A3C);
  static const forestDeep = Color(0xFF1E332A);
  static const pine = Color(0xFF4A6B58);
  static const sage = Color(0xFF86AA93); // dark-theme primary (AA as text)

  // Wood ramp: four tones with fixed roles, tuned as one material under one
  // light (hue 27–37°, saturation rising as the wood darkens, like real
  // oak and walnut). Each tone is placed where it passes WCAG AA for the
  // job it does (see test/palette_test.dart):
  //   oakLight  sanded oak   accent on dark surfaces (8.7:1 on charcoal as
  //                          text), the dark-theme primary, highlights.
  //   oak       honey oak    light-theme accent fills (ink on oak 5.7:1),
  //                          standing pins, player color 1.
  //   walnut    walnut       accent on light surfaces (8.4:1 on birch), the
  //                          Team A identity, fallen pins, linework.
  //   bark      bark         deepest wood: outlines, knots, pin edges.
  static const oakLight = Color(0xFFDDB67A);
  static const oak = Color(0xFFC68F43);
  static const walnut = Color(0xFF5F3D25);
  static const bark = Color(0xFF3B2616);

  /// The wood accent that reads on the current theme's surfaces: walnut
  /// on birch, sanded oak on charcoal. Use for wooden icons, dots and
  /// strokes that sit directly on a surface.
  static Color woodAccent(Brightness brightness) =>
      brightness == Brightness.dark ? oakLight : walnut;

  /// Grain color for [WoodGrainBackground] on brand surfaces.
  static Color woodGrain(Brightness brightness) =>
      brightness == Brightness.dark ? oakLight : walnut;

  /// Text or glyph color on a colored fill (avatars, pills, chips): ink on
  /// light fills such as oak and amber, birch on dark ones. Threshold at
  /// the luminance where both candidates pass AA against the fill.
  static Color on(Color fill) =>
      fill.computeLuminance() > 0.26 ? ink : birchLight;

  // Text
  static const ink = Color(0xFF22201B);

  // Signals. berry passes AA as text on birch surfaces; berryLight is its
  // counterpart for dark surfaces (scoreboard, dark cards).
  static const amber = Color(0xFFD9A441); // overshoot warning
  static const berry = Color(0xFF9E4136); // elimination / danger (light)
  static const berryLight = Color(0xFFE39C8F); // danger on dark surfaces

  /// Danger color with AA contrast on the current theme's surfaces.
  static Color danger(Brightness brightness) =>
      brightness == Brightness.dark ? berryLight : berry;

  // Input and control borders ("lines"): warm neutrals mixed from ink and
  // birch, at 3:1 against the card they sit on (WCAG 1.4.11 for the
  // boundary of a text field or segmented control). The soft variants are
  // dividers and disabled borders, decorative by design.
  static const lineLight = Color(0xFF7F796E);
  static const lineDark = Color(0xFF858880);
  static const lineSoftLight = Color(0xFFCFC6B6);
  static const lineSoftDark = Color(0xFF3C443D);

  /// Resting border of an input on the current theme's cards.
  static Color line(Brightness brightness) =>
      brightness == Brightness.dark ? lineDark : lineLight;

  // Dark theme (night-forest greens on charcoal-wood)
  static const charcoalWood = Color(0xFF181C18);
  static const nightSurface = Color(0xFF232A24);

  // Night fills: the dark theme keeps light labels on its filled controls
  // (the HIG and Airbnb dark conventions), so fills are night greens that
  // carry birch text at AA, while sanded oak stays the accent for text,
  // strokes and focus. pineNight: primary fills (3.2:1 against charcoal);
  // mossNight: tonal fills.
  static const pineNight = Color(0xFF4F7260);
  static const mossNight = Color(0xFF3A5244);

  /// The raised tile of a segmented control in the dark theme: lifted
  /// above the track (birch at 10%), birch labels at 5.4:1.
  static const segmentTileDark = Color(0xFF5A645B);

  // Player-identity hues (paired with oak/berry/amber above). Deliberately
  // exclude the brand surface greens so an identity color never disappears
  // against the active card or the scoreboard field.
  static const fjord = Color(0xFF4A6B8A);
  static const plum = Color(0xFF7B4A6E);
  static const copper = Color(0xFFA85420); // deep enough for a birch initial
  static const slate = Color(0xFF546E7A);
  static const indigo = Color(0xFF4E5A9E);

  static const white = Color(0xFFFFFFFF); // eyes only, never a surface

  // Kaato himself, shared with the app icon. The night greens keep hat and
  // coat visible on dark surfaces.
  static const mascotSkin = Color(0xFFF2BE98);
  static const kaatoNose = Color(0xFFDE9A72);
  static const kaatoBeard = Color(0xFFB4541E);
  static const kaatoGreen = Color(0xFF23513D);
  static const kaatoCuff = Color(0xFF3B7A5B);
  static const kaatoGreenNight = Color(0xFF2F6B50);
  static const kaatoCuffNight = Color(0xFF4F9A75);
  static const kaatoShirt = Color(0xFFD9502F);
  static const kaatoTrousers = Color(0xFF8A6A42);
  static const kaatoWood = Color(0xFFD6994F);
  static const kaatoWoodRim = Color(0xFFE6B878);
  static const kaatoPinFace = Color(0xFFFBE6BC);
}
