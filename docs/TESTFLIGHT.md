# Kaato in TestFlight zetten

Met een betaald Apple Developer-account gaat Kaato via TestFlight naar
testers, zonder kabel. Voor snel een branch proberen op je eigen toestel
blijft `tool/ios.sh` handiger ([`IOS_DEVICE_TESTING.md`](IOS_DEVICE_TESTING.md)).

## Eenmalig

1. **Account in Xcode**: Xcode, Settings, Accounts. Bij je Apple ID moet
   een team staan zonder "(Personal Team)" erachter. Staat het er niet,
   log daar dan opnieuw in en controleer op
   [developer.apple.com/account](https://developer.apple.com/account) of
   het lidmaatschap actief is en alle overeenkomsten zijn geaccepteerd.
2. **Team-ID**: staat op dezelfde accountpagina onder *Membership
   details*. Het betaalde team kan een ander ID hebben dan het gratis
   team; in de repo staat nu `FVT752696G`. Wijkt het af, dan wordt
   `DEVELOPMENT_TEAM` in `ios/Runner.xcodeproj/project.pbxproj` aangepast
   en gecommit. Tot die tijd werkt `tool/testflight.sh --team <ID>`.
3. **Bundel-ID**: [Identifiers](https://developer.apple.com/account/resources/identifiers/list),
   plus, App IDs, App, *Explicit*: `nl.jasperkoenen.numberkubb`. Geen
   capabilities nodig. Na de eerste upload ligt dit ID vast voor deze app.
   Het is bewust neutraal: de naam `Kaato` is nog een werknaam en kan
   later veranderen, dit ID niet.
4. **App-record**: [App Store Connect](https://appstoreconnect.apple.com/apps),
   plus, New App. Platform iOS, naam `Kaato`, primaire taal naar keuze,
   bundel-ID `nl.jasperkoenen.numberkubb`, SKU `numberkubb`. De naam moet uniek zijn
   in de App Store en is later nog te wijzigen.

## Een build uploaden

```bash
cd ~/projects/iKubb
git switch main && git pull
tool/testflight.sh
```

Het script controleert Xcode (26 of nieuwer, een eis van Apple) en of
alles gepusht is, bouwt, ondertekent, en vraagt dan pas of het mag
uploaden.

| Commando | Wat het doet |
|---|---|
| `tool/testflight.sh --check` | alleen controleren of je Mac klaar is |
| `tool/testflight.sh --no-upload` | bouwen en ondertekenen, niets versturen |
| `tool/testflight.sh` | bouwen, ondertekenen, vragen, uploaden |

Elk buildnummer kan maar één keer. Verhoog `+BUILD` in `pubspec.yaml`
vóór elke volgende upload.

## Testers

- **Intern**: tot 100 mensen met toegang tot je App Store Connect-account,
  jijzelf inbegrepen. Geen beoordeling door Apple. Begin hier: TestFlight,
  Internal Testing, plus, groep maken, jezelf toevoegen.
- **Extern**: tot 10.000 mensen, per e-mail of openbare link. De eerste
  build gaat eerst langs App Review, met een beschrijving en
  contactgegevens.
- Een build is 90 dagen te testen.

De vraag over exportcompliance komt niet: `ITSAppUsesNonExemptEncryption`
staat al op `false` in `Info.plist`.

De Live Activity zit nog niet in de build; het widget-target moet eerst in
Xcode worden toegevoegd ([`LIVE_ACTIVITY_SETUP.md`](LIVE_ACTIVITY_SETUP.md)).
De app werkt zonder.

## Problemen

- *"No Account for Team"* of *"No profiles"*: stap 1 en 2, het verkeerde
  team of nog niet ingelogd in Xcode.
- *"cannot be registered to your development team"*: het bundel-ID hangt
  nog aan je gratis team. Zo'n ID verloopt vanzelf, meestal binnen een
  week nadat je er voor het laatst mee bouwde. Bouw intussen niet met het
  gratis team en probeer het daarna opnieuw.
- *Geen app gevonden bij het uploaden*: stap 4, het app-record ontbreekt.
- *Buildnummer al gebruikt*: verhoog `+BUILD` in `pubspec.yaml`.
