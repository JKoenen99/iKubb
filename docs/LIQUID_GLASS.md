# Liquid Glass op iOS

Kaato gebruikt op iPhone en iPad de glascomponenten van Apple zelf. Flutter
heeft geen Liquid Glass en het Flutter-team ontwikkelt het op dit moment niet
([issue 170310](https://github.com/flutter/flutter/issues/170310)). Daarom
zijn de zwevende onderdelen UIKit-componenten die in de Flutter-schermen
staan. Nagelopen op 2026-12-31 tegen de HIG (*Materials*, *Toolbars*,
*Buttons*, *Sheets*, *Menus*) en *Adopting Liquid Glass*.

## Welk onderdeel waar

| Onderdeel in Kaato | Component van Apple | Waar |
|---|---|---|
| Knoppen in `KaatoAppBar` | `UINavigationBar` met `UIBarButtonItem`s; iOS groepeert ze zelf in één glasvorm | elk scherm |
| Menu achter ⋯ en de taalkeuze | `UIMenu` | spel, instellingen |
| `BottomActionBar`: hoofdactie | `UIButton.Configuration.prominentGlass()` | spel, nieuw spel, rondleiding |
| `BottomActionBar`: tweede actie | `UIButton.Configuration.glass()` | spel |
| `FloatingChromeButton` | `UIButton.Configuration.glass()` | Home, scorebord |
| `glassSheet` (kort) | `UIGlassEffect(style: .regular)` | huisregels, feedback |
| `confirmAdaptive` | `UIAlertController` | nieuw spel, geschiedenis wissen |

Op iOS 15 tot en met 18 bestaat Liquid Glass niet; dezelfde componenten
krijgen daar het uiterlijk van die versie.

## Regels uit de HIG

- **Alleen navigatie en bediening.** Kaarten, standen, kegels en regels zijn
  content en krijgen geen glas.
- **Nooit glas op glas.** De actieknoppen onderin zweven los, zonder balk.
- **Altijd *regular*.** *Clear* is voor foto en video; de houtnerf op Home
  is dat niet. Het scorebord is altijd donker en vraagt donker glas.
- **Kleur alleen op de hoofdactie**, rechts. De rest is monochroom.
- **Geen eigen achtergrond achter systeemonderdelen.** De titelbalk heeft
  alleen een scroll-edge: de paginakleur die naar de rand toe dekkend wordt.
  Hij is dekkend achter de titel en de samenvattingsregel van Nieuw spel.
- **Labels op getint glas zijn puur wit of zwart.** Elke andere kleur, ook
  gebroken wit, mengt iOS met de tint; het label valt dan weg.
  `NativeChrome.swift` kiest wit of zwart op basis van `onTint`.
- **Achter een sheet dimt de app zoals iOS** (`kCupertinoModalBarrierColor`);
  de donkerdere Material-dimming maakt het glas grauw.
- **Het winstscherm houdt de balk**, met donker glas en zonder titel:
  ongedaan maken is de weg terug na een verkeerde winnende worp.
- **Hoge sheets zijn dekkend** en zitten vast aan de rand (spelregels);
  korte sheets zweven los en zijn glas.
- **Standaardsymbolen** in knoppen en balken: SF Symbols op iOS, Material
  Icons elders. Iconen in de content van Spelregels komen uit Phosphor
  (`lib/theme/icons.dart`).

## Opbouw

- `ios/Runner/NativeChrome.swift`: de UIKit-kant.
- `lib/theme/native_chrome.dart`: `NativeChromeView` (platform view) en de
  systeemmelding. `NativeChrome.isAvailable` is alleen waar op een echte
  iPhone of iPad.
- `lib/widgets/chrome_action.dart`, `bottom_action_bar.dart`,
  `kaato_app_bar.dart`: één beschrijving per knop, met een Material-icoon en
  een SF Symbol; het platform bepaalt hoe hij getekend wordt.
- `lib/theme/glass.dart`: `KaatoGlass`, de nagetekende versie. Die is er
  alleen voor de designsystem-preview, tests en macOS.

Schermen gebruiken alleen de widgets, nooit `NativeChromeView` zelf.

Titels blijven in Flutter vanwege het merklettertype.

## Toegankelijkheid

UIKit volgt Reduce Transparency, Increase Contrast, Reduce Motion en de
glasvoorkeur van de gebruiker vanzelf. Het thema dat in Kaato is gekozen
wordt meegegeven, want dat kan afwijken van het systeem.

Bekende beperking: verken je met VoiceOver het scherm met je vinger terwijl
er inhoud onder de titelbalk is gescrold, dan kan iOS die inhoud voorlezen in
plaats van de knop erboven. Gewoon tikken werkt; de knoppen staan ook in de
veegvolgorde.

## Bewust niet

- **Schakelaars en de segmentknop** zijn content en worden door Flutter
  getekend. In iOS 26 krijgt een schakelaar glas zolang je hem aanraakt;
  dat heeft Kaato niet.
- **Een pakket van derden.** Het gaat om een handvol componenten; eigen code
  op de publieke API's van Apple is kleiner dan zo'n afhankelijkheid.

## Nog te doen

- App-icoon in lagen maken met Icon Composer en in Xcode toevoegen.
