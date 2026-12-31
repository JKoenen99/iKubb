# Changelog

Versies volgen `MAJOR.MINOR.PATCH+BUILD` uit `pubspec.yaml`; de regels
staan in `AGENTS.md`. De app toont de versie en
commit onderaan Settings.

## 0.9.0 (14)

- **Eén Kaato in de hele app**: de houthakker is nu overal dezelfde,
  eenvoudige tekening in de stijl van het nieuwe app-icoon. Hij vervangt de
  gedetailleerde tekening op Home en de oude Viking op alle andere plekken:
  welkom, uitleg, winst, reacties tijdens het spel, scorebord, statistieken
  en de deelkaart.
- **Groter in beeld**: op Home is hij wat kleiner dan de oude tekening, op
  alle andere plekken juist groter.
- **Beter zichtbaar in het donker**: zijn muts en jas worden lichter op een
  donkere achtergrond.

## 0.8.0 (13)

- **Nieuwe iconen in de hele app**: alle iconen komen nu uit Phosphor, met
  dezelfde dunne, ronde lijn als op Spelregels. De knoppen in de balken op
  iPhone en iPad blijven de symbolen van Apple.

## 0.7.0 (12)

- **Rustigere spelregels**: de onderwerpen staan op één kaart met dunne
  lijnen ertussen, zoals de lijsten van Apple. Een onderwerp klapt open op
  zijn plek, zonder losse kaarten erin en zonder tweede knop voor details.
- **Actieve huisregels** staan als drie nette regels onder de onderwerpen,
  in plaats van als knoppen bovenaan.
- **Nieuwe iconen op Spelregels** uit Phosphor: dunne, ronde lijnen, met
  een spar voor het veld en een werper voor het gooien.
- **Licenties**: het lettertype en de iconenset staan nu ook in de lijst
  met licenties.

## 0.6.0 (11)

Build 10 is dezelfde glass-versie zonder de nieuwe hoofdafbeelding en is
alleen rechtstreeks vanaf de Mac geïnstalleerd.

- **Echt Liquid Glass van Apple**: de knoppen bovenin, de actieknoppen
  onderin, de menu's, de bevestigingsvragen en de korte sheets zijn nu
  systeemonderdelen van iOS in plaats van nagetekende. Ze breken het licht,
  reageren op je vinger en volgen je instellingen voor transparantie,
  contrast en beweging.
- **Geen glas meer op glas**: Mis en Bevestig zweven los onderin, zonder
  balk eromheen.
- **Vlekken en doorschijnende menu's weg**: glas had een grijze waas, en
  achter menu's liep de tekst van het scherm door.
- **Nieuw spel**: de lijst scrolt onder de startknop door, en die staat nu
  vrij van de thuisbalk.
- **Spelregels tijdens het spel** openen als dekkend vel, beter leesbaar.
- **Startknop tijdens het spel**: na het openen van de regels veranderde het
  huisje in een pijl die niets deed. Dat is opgelost.
- **Statusbalk leesbaar**: de klok was wit op de lichte achtergrond.
- **Winstscherm**: geen donkere band of titel meer bovenin.
- **Nieuwe hoofdafbeelding op Home**: Kaato die de werpstok gooit, zonder
  witte achtergrond, in plaats van Kaato aan de werkbank. Hij vult alle
  ruimte boven de naam en de knoppen, met de gewone marge aan de zijkant;
  op de iPad wordt hij breder dan de knoppen.
- De werkbank-illustratie is uit de app gehaald (hij staat nog in de
  geschiedenis van de repository).

## 0.5.1 (9)

- **Klaar voor TestFlight**: `tool/testflight.sh` bouwt en ondertekent
  Kaato voor de App Store en vraagt daarna of het mag uploaden. De
  eenmalige stappen bij Apple staan in `docs/TESTFLIGHT.md`. Build 8
  hoort bij de branch met de nieuwe Home-illustratie.
- **Nieuwe bundel-ID**: `nl.jasperkoenen.numberkubb`, neutraal zodat de
  naam van de app nog kan veranderen. Op je iPhone en iPad verschijnt
  Kaato als nieuwe app, zonder je oude spelgeschiedenis; de vorige app
  blijft staan tot je hem verwijdert.

## 0.5.0 (7)

- **Nieuwe illustratie op Home**: Kaato aan de werkbank, kegels aan het
  snijden, vervangt de getekende Viking boven het woordmerk. Op kleine
  schermen krimpt hij mee, zodat de knoppen altijd passen. De Viking
  blijft bij de rondleiding, de winst en lege schermen.
- **Nieuwe SVG's uit Illustrator**: zet ze in `assets/character/` en draai
  `dart tool/inline_svg_styles.dart assets/character/<bestand>.svg`.
  Flutter negeert het `<style>`-blok dat Illustrator schrijft en tekent
  anders alles zwart; een test bewaakt dit.

## 0.4.2 (6)

- **Instellingenknop op Home leesbaar in licht thema** (iOS): het
  tandwiel stond donker op de donkere glazen schijf. Knoppen op helder
  glas houden nu in beide thema's een lichte glyph.

## 0.4.1 (5)

- **Werkafspraken op één plek**: `AGENTS.md` beschrijft hoe iedereen aan
  Kaato werkt, mens of agent: wanneer een nieuwe branch, checks vóór een
  push, versies, het designsysteem, teksten en documentatie. Claude,
  Copilot en Gemini lezen het automatisch via hun eigen bestand.
- **Documentatie bijgewerkt**: `docs/README.md` zegt welke documenten
  actueel zijn en welke gedateerde rapporten; de spec beschrijft wat er
  gebouwd is en markeert wat nog gepland staat; geen verwijzingen meer
  naar klassiek kubb of oude componenten in de actuele documenten.
- **Designsystem-pagina**: voorbeelden en "gebruikt in"-notities zonder
  klassiek kubb.
- **Supabase**: de tabelomschrijving van de feedbacktabel zegt nu Kaato
  (alleen metadata; de feedback zelf is ongewijzigd).

## 0.4.0 (4)

De app heet nu **Kaato** (Fins voor het vellen, de omgegooide kegel) en
speelt alleen nog nummerkubb.

- **Nieuwe naam overal**: app-naam op iOS, Android en web, woordmerk,
  tagline in tien talen, deelkaart, Live Activity, code en documentatie.
- **Nieuwe bundel-ID**: `nl.jasperkoenen.kaato` (was `…ikubb`). Op je
  toestel verschijnt Kaato als nieuwe app; de oude iKubb-app kun je
  verwijderen. Spelers en geschiedenis gaan niet mee.
- **Klassiek kubb verwijderd**: spel, regels, rondleiding, scorebord,
  statistieken en de engine-onderdelen. De rondleiding begint direct met
  de regels, New game heeft geen spelkeuze meer, de samenvatting zegt
  "First to 50" in plaats van "Number kubb, first to 50".
- Bewaarde klassieke-kubbwedstrijden uit eerdere builds worden bij het
  laden overgeslagen; nummerkubb-geschiedenis blijft staan.
- 71 ongebruikte teksten uit alle tien talen verwijderd.

## 0.3.0 (3)

- **Segmentknop opnieuw ontworpen**: geen capsule met randen meer, maar
  een verzonken track met een verhoogde tegel die naar de keuze schuift
  (iOS-anatomie). Geldt overal: thema, spelmodus, wedstrijd, beurtklok,
  regels en invoermodus in het spel. Pijltjestoetsen werken.
- **Bijwerken op toestellen**: `tool/ios.sh` installeert over de
  bestaande app heen. Je hoeft de ontwikkelaar niet steeds opnieuw te
  vertrouwen en de gegevens in de app blijven bewaard.

## 0.2.0 (2)

Eerste build met versienummer in de app.

- **Testen op iPhone en iPad**: `tool/ios.sh` werkt alle aangesloten
  toestellen bij met één commando; versie en commit staan onderaan
  Settings en in de web-preview.
- **Dark mode**: gevulde knoppen, het gekozen segment en de actieve
  standenkaart hebben weer lichte labels (nachtgroene vullingen).
- **Inputs**: één recept voor elk invoerelement; de taalkeuze is een
  echt invoerveld met rand.
- **Houtpalet**: vier houttinten met vaste rollen, elk op AA-contrast.
- **New game**: kaartgebaseerd ontwerp, twee kolommen op iPad,
  optionele namen, teamkaarten, steppers voor de huisregels.
- **Liquid Glass** op iOS volgens de Apple HIG.
- **Feedback**: sterren, tags en een korte tekst aan het eind van een
  spel, in Settings en na de rondleiding, opgeslagen in Supabase.
- **Designsystem-pagina** als Storybook: elk token en component met
  props, varianten en toegankelijkheid.
- Review: dependency-updates, security-hardening, QA-fixes en een
  copywriting-ronde in alle tien talen.

## 0.1.0 (1)

*Toen nog iKubb.*

Eerste werkende versie: number kubb (Mölkky-stijl) en klassiek kubb,
rondleiding, regels met illustraties, geschiedenis en statistieken,
deelkaarten, scorebord-modus voor iPad, tien talen, licht en donker
thema. Deze builds tonen nog geen versienummer in de app.
