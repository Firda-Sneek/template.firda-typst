# Firda-huisstijl in de template

Korte samenvatting van de Firda-huisstijl (bron: stijlgids van Firda, onder andere https://firda.mybrand.center/basiselementen/opmaak) en hoe `firda-template` die toepast.
Auteur: Sven Imholz

## Lettertypes

| Font | Waarvoor | In de template |
|---|---|---|
| **Larken**, alleen regular | Titel, hoofdkoppen en tussenkopjes (alle kopniveaus), slogans, quotes, grote cijfers (hoofdstuknummers, inhoudsopgave, infographics). Nooit voor lopende tekst. | `kop-fonts`: Larken (opt-in), Constantia (opt-in), Libertinus Serif |
| **Work Sans** | Al het andere: subtitel, intro, lopende tekst, bijschriften. | `tekst-fonts`: Work Sans, Segoe UI (opt-in), Libertinus Serif |

Toegestane Work Sans-gewichten:

- Light: subtitel
- Light italic: tussenkopjes
- Regular: lopende tekst
- Semibold: intro, tussenkopjes
- Bold: tussenkopjes
- Semibold italic en Bold italic: alleen als het nodig is
- Medium: alleen voor tekst in het gele balkje

Niet toegestaan: Thin, Extra light, Extra bold, Black.

Vervangers in Office: Larken → Constantia, Work Sans → Segoe UI. Zijn die er ook niet, dan gebruikt Typst Libertinus Serif (zit in Typst zelf).

### Fonts aanzetten (geen warnings)

Typst kan niet zien welke fonts er zijn en geeft bij elke onbekende naam in een fontlijst `warning: unknown font family`. De template zet daarom alleen fonts in de lijst die er gegarandeerd zijn (Work Sans uit `assets/fonts`, Libertinus Serif uit Typst) of die je aanzet:

| Font | Input | Parameter (`firda-template`, `firda-document`, ...) | Automatisch in de mise-tasks |
|---|---|---|---|
| Larken | `--input firda-larken=true` | `larken: auto` (leest de input), `true` of `false` | als `mise run install` Larken vond in `fonts/` of `FIRDA_FONT_PATH` (marker `fonts/.larken`), of met `FIRDA_LARKEN=1` |
| Constantia, Segoe UI | `--input firda-systeemfonts=true` | `system-fonts: auto`, `true` of `false` | op Windows, of met `FIRDA_SYSTEEMFONTS=1` |

Zo worden de lijsten:

| Situatie | Koppen | Tekst |
|---|---|---|
| Standaard (Linux/macOS, geen Larken) | Libertinus Serif | Work Sans, Libertinus Serif |
| Windows, geen Larken | Constantia, Libertinus Serif | Work Sans, Segoe UI, Libertinus Serif |
| Met Larken | Larken, (Constantia,) Libertinus Serif | idem |

De mise-tasks van alle repos (template en consumers) berekenen de inputs op dezelfde manier, zowel op Linux/macOS als op Windows.

### Larken: licentie per gebruiker

Larken is een commercieel font van MyFonts. **Iedereen licenseert Larken zelf; Larken-bestanden worden nooit gecommit.** Larken lokaal beschikbaar maken:

1. Koop/download Larken (Regular is genoeg) bij MyFonts.
2. Kies één van deze opties:
   - Zet het `.otf`/`.ttf`-bestand in `fonts/` in de root van de firda-template-repo. Die map is gitignored, en de mise-tasks van alle repos geven hem door via `--font-path`.
   - Zet `FIRDA_FONT_PATH` naar een eigen map. Die wordt extra meegegeven als `--font-path`.
   - Installeer Larken als systeemfont. Typst vindt het dan vanzelf.
3. Draai `mise run install` in firda-template: dat ziet Larken en zet de marker `fonts/.larken`. Bij Larken als systeemfont: zet `FIRDA_LARKEN=1`.
4. Controleer met `typst fonts --font-path fonts | grep -i larken`.

### Work Sans: meegeleverd

Work Sans (SIL Open Font License, `assets/fonts/OFL.txt`) staat in `assets/fonts/`. `mise run install` downloadt ontbrekende bestanden (v2.010, gecontroleerd met `worksans.sha256`).
Een Typst-package kan zelf geen fonts registreren. Daarom geven de mise-tasks `--font-path` mee. In de consumers wijst dat naar `../template.firda-typst/assets/fonts` en `../template.firda-typst/fonts`.

## Kleuren

| Naam | Variabele | Gebruik |
|---|---|---|
| Zowat zwart `#3c3c3c` | `zowatZwart` | Lopende tekst, titel en hoofdkoppen (altijd) |
| Leisteen groen `#3a5757` | `leisteenGroen` | Tussenkopjes (standaard), quotes, intro, vlakken |
| Morgendauw blauw `#95cdea` | `morgendauwBlauw` | Tussenkopjes/quotes, vlakken |
| Kei grijs `#7e9e9b` | `keiGrijs` | Tussenkopjes/quotes, vlakken, lijnen |
| Levendig geel `#ffcd00` | `levendigGeel` | Geel balkje, lijnen. Nooit als tekstkleur |
| Jade grijsgroen `#bccec2` | `jadeGrijsgroen` | Vlakken, tabelkop, logodriehoek, lijnen. Nooit als tekstkleur |

- Lopende tekst is altijd zwart of zowat zwart, nooit gekleurd. Intro: zowat zwart of leisteen groen.
- Tussenkopjes (`subheading-color`) en quotes (`color`) accepteren alleen leisteen groen, morgendauw blauw of kei grijs. Andere kleuren geven een compileerfout.
- **Toegankelijkheid:** alleen leisteen groen haalt het WCAG-contrast voor tekst op wit (7,8:1). Kei grijs (2,9:1) en morgendauw blauw (1,7:1) mogen volgens de huisstijl, maar gebruik ze alleen voor grote tekst of als vlak/decoratie. De template gebruikt kei grijs nergens voor kleine tekst.

## Typografische elementen

| Element | Functie | Regels |
|---|---|---|
| Titel | `#title()` | Larken regular, zowat zwart, `title-size` (standaard 36pt) |
| Hoofdkop | `= Kop` | Larken regular, zowat zwart, `heading1-size` (24pt), groot Larken-hoofdstuknummer (1,6× de kopgrootte) in leisteen groen in de linkermarge, op dezelfde basislijn; de koptekst lijnt uit met de tekstkolom. Pagebreak ervoor (`pagebreak-h1`) |
| Tussenkopje | `== Kop` | Larken regular in `subheading-color`; nummer (1.1, 1.1.1) in de linkermarge. Afwijking van de Firda-huisstijl (die Work Sans voorschrijft), bewuste keuze |
| Link | `#link(...)` | URL-links in `linkBlauw` (`morgendauwBlauw.darken(45%)`, 5,2:1 op wit) met dunne onderstreping; interne links ongewijzigd |
| Inhoudsopgave | `#outline()` | Hoofdstukken met grote Larken-cijfers in een vaste nummerkolom; kopjes zonder nummer lijnen uit met de tekst |
| Intro | `firda-intro[...]` | Work Sans semibold, zowat zwart of leisteen groen |
| Subtitel | `firda-subtitel[...]` | Work Sans light |
| Quote | `firda-quote[...]` | Larken, ca. 1/3 van de titelgrootte (standaard 12pt), leisteen groen/morgendauw blauw/kei grijs; groot “-teken in Larken, ongeveer zo hoog als een 'j' met punt. Een illustratieve quote eindigt zonder punt (? en ! mogen wel); de template past interpunctie niet automatisch aan |
| Groot getal | `firda-getal("24", bijschrift: [...])` | Larken-cijfer voor infographics |

## Opmaakelementen

Alle schuine lijnen lopen onder **+60°** (oplopend naar rechts), afgeleid van de snede tussen de 'r' en de 'd' in het logo. Ze worden nooit gespiegeld. De logodriehoek (0,0), (0,7055w, 0), (0, 1,222w) volgt dezelfde hoek.

### Diagonaal vlak: `firda-diagonaal-vlak(...)`

- Eén of twee diagonalen, van rand tot rand, dus 2 of 3 vlakken. Meer geeft een compileerfout.
- Vlakken: een huisstijlkleur, een afbeelding (`image(...)`, wordt bijgesneden) of `none` (wit, ruimte voor tekst).
- Vlakken niet te klein: elk vlak moet minstens `min-vlak` (standaard 10%) van het totaal zijn.
- De logopositie (linksboven) is het eerste richtpunt. Het witte vlak linksboven is voor titel en tekst.
- `snijlijnen`: waar elke diagonaal de bovenrand snijdt, als percentage van de breedte (boven 100% komt de lijn binnen via de rechterrand).
- Standaard voor de hele pagina (als `page(background: ...)`), of met `width`/`height` voor een kleiner vlak.
- Cover: `firda-document(cover: true, subtitle: [..], cover-fill: leisteenGroen, cover-snijlijn: 110%)`.
  - Het logo staat op de cover groot (`cover-logo-width`, standaard 35% van de paginabreedte voor het woordmerk), met de 60°-driehoek mee geschaald. Op de andere pagina's blijft het logo klein.
  - De titel staat op `cover-title-dy` (standaard 25% van de paginahoogte), tussen de logodriehoek en de diagonaal. De template rekent de inspringing uit de geometrie: het titelblok houdt minstens `cover-title-gap` (standaard 1,25 × de titelgrootte) horizontale afstand tot de 60°-zijde van de driehoek en tot de diagonaal, ook als je `cover-logo-width` verandert.
  - De subtitel staat op de cover in het gele balkje, niet onder de titel. Zonder subtitel komt `cover-balkje` in het balkje; is dat ook leeg, dan vervalt het balkje (een balkje is nooit leeg). Het balkje blijft helemaal in het donkere vlak: de schuine kant loopt evenwijdig aan de snijlijn, op minstens `cover-balkje-marge` (standaard 3 cm horizontaal, loodrecht ca. 2,6 cm) afstand, zodat het groen links van de punt als bewuste witruimte werkt, gemeten aan de bovenkant van het balkje, waar het vlak het smalst is. Een lange subtitel loopt door op meer regels (hoogstens 80% van de tekstbreedte); een hoger balkje schuift omhoog en de breedte wordt opnieuw berekend. De onderkant blijft minstens `cover-balkje-onderrand` (standaard 1,65 cm) van de papierrand, gelijk aan de standaardpositie. Werkt mee met `cover-balkje-dy` en `cover-snijlijn`. Zonder cover staat de subtitel gewoon onder de titel (Work Sans light).
  - Het gele balkje staat op `cover-balkje-dy` (standaard 92% van de paginahoogte, toegestaan 50–95%). De onderkant blijft altijd minstens `cover-balkje-onderrand` (1,65 cm) boven de papierrand.
  - Heel lange woorden in de titel kunnen niet afbreken; controleer dan visueel.

### Diagonale lijn: `firda-diagonale-lijn(...)`

- Een horizontale lijn die +60° gedraaid is, nooit −60°.
- Op wit: jade grijsgroen, leisteen groen, kei grijs, morgendauw blauw of levendig geel. Op een gekleurd vlak (`achtergrond: <kleur>`): alleen levendig geel of wit. Nooit zowat zwart. De functie controleert dit.
- Nooit over tekst: onderbreek de lijn bij tekst, met witruimte boven en onder ter grootte van de x-hoogte van de kop.
- Nooit precies over de rand tussen twee vlakken.
- Plaats hem met `place(...)`. De functie levert alleen de lijn.

### Geel balkje: `firda-balkje(body, side: right, max-width: 80%)`

- `max-width` is een ratio van de tekstbreedte, of een vaste lengte voor de tekst.

- De breedte past zich automatisch aan: tekstbreedte + `inset` (0,6em) aan beide kanten, plus de schuine 60°-zijde aan de binnenkant, plus de doorloop tot de papierrand.
- Is de tekst breder dan `max-width` (relatief aan de tekstbreedte van de pagina), dan loopt hij door op meer regels en wordt het balkje hoger.
- Accent in levendig geel dat altijd een boodschap draagt; `body` is verplicht en mag niet leeg zijn.
- Altijd horizontaal, met precies één schuine zijde van 60°. De andere kant loopt door tot de papierrand.
- Komt binnen vanaf de linker- of rechterrand (`side: left | right`), nooit van boven of onder.
- De hoogte past zich aan de tekst aan. Tekst in Work Sans Medium, zowat zwart (contrast 7,3:1).

### Paginanummer: driehoek rechtsonder

- Op elke pagina behalve de cover staat rechtsonder een driehoek in leisteen groen, tegen de onder- en rechterrand (aflopend). De schuine zijde loopt van linksonder naar rechtsboven onder +60°, net als de andere diagonalen: smal en hoog (hoogte = breedte × √3).
- Het paginanummer (`n`, zonder totaal) staat in wit Work Sans SemiBold in het brede onderste deel, ruim van de schuine zijde. Contrast wit op leisteen groen: 7,8:1.
- Instellen in `firda-template` (en dus ook `firda-document` en `firda-briefing`): `paginanummer-breedte` (standaard 1,7 cm, toegestaan 1–3 cm; de tekstgrootte schaalt mee, 11pt bij 1,7 cm) en `paginanummer-driehoek: false` om hem uit te zetten (dan een gewoon nummer rechtsonder).
- Bij de standaard is de driehoek 2,94 cm hoog en 1,7 cm breed, dus kleiner dan de marges van 3 cm: tekst, tabellen, voetnoten en balkjes raken hem niet. Kies je een grotere breedte of kleinere marges, controleer dat dan.
- Op het docentblad is de driehoek weggelaten; het paginanummer staat in wit Work Sans SemiBold onderaan in de verticale band, horizontaal gecentreerd.
- Decoratief: driehoek en nummer zijn als artifact (paginering) gemarkeerd.

### Lesbeschrijvingsformulier

`firda-lesbeschrijving(data)` volgt het PDG-formulier van NHL Stenden (veldnamen, volgorde en hulptekst ongewijzigd, "kinderen" wordt `doelgroep`, standaard "studenten") in de huisstijl: cover met de subtitel in het gele balkje, Work Sans voor tekst en labels (semibold, leisteen groen), dunne jade grijsgroene lijnen, kopregels in jade grijsgroen en faseregels lichter. Differentiatie per stap staat onder de activiteit met een gele lijn links en labels (Differentiatie, of Basis/Ondersteuning/Uitdaging) in leisteen groen semibold; geen extra kolom. Blad Ontwerp staat standaard staand (`ontwerp-liggend: true` voor liggend). Schrijflijnen in lege vakken zijn PDF-artifacts. Zie de README.

## Formaat en parameters

A4 is het uitgangspunt (`paper: "a4"`, marges 3 cm). Er is geen formeel grid. Tekstgroottes zijn niet vastgelegd; de standaard is:

| Parameter | Standaard |
|---|---|
| `font-size` | 11pt |
| `title-size` | 36pt |
| `heading1-size` | 24pt |
| `heading-numbering` | `"1."` |
| `pagebreak-h1` | `true` |
| `lang` | `"nl"` |
| `paginanummer-driehoek` | `true` |
| `paginanummer-breedte` | `1.7cm` |
| `date` | `auto`; in `firda-document`: `none` = vandaag, of een vaste `datetime(...)` |

## Toegankelijkheid

- Het logo heeft alt-tekst; decoratieve vlakken, lijnen, balkjes en het aanhalingsteken zijn als artifact gemarkeerd.
- Documenten compileren met `--pdf-standard ua-1` (PDF/UA-1). Zet zelf `alt:` op afbeeldingen en figuren.
