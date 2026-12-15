# Changelog

Versies van `@local/firda-template`. Tag elke versie als `v<versie>`.

## Unreleased

## 0.4.2

- **Asset vóór publicatie:** de workflow bouwt `firda-template-typst-<versie>.tar.gz` en de SHA-256, hangt beide aan een draft en publiceert daarna. `gh release create` met de bestanden doet die drie stappen. Een gepubliceerde immutable release neemt geen bestanden meer aan. `v0.4.0` en `v0.4.1` hebben geen bruikbaar asset; die tagnamen blijven geblokkeerd.

## 0.4.1

- **0.4.0 niet gepubliceerd:** de release `v0.4.0` wees naar de commit waarin `typst.toml` nog `0.3.2` zei, en was immutable. Die tagnaam blijft geblokkeerd.
- **Release zonder asset:** de release is gepubliceerd vóór de upload. `gh release upload` faalde met `Cannot upload assets to an immutable release`. De bestanden kunnen er niet meer aan.
- **Release op main:** een push naar `main` start de workflow `Release` als de versie in `typst.toml` nog geen release heeft. De workflow maakt de tag en de GitHub-release en start daarna `Release-asset` via workflow_dispatch, want een release die de workflow zelf aanmaakt met `GITHUB_TOKEN` start andere workflows niet. De workflow pusht niet naar `main`. Een al gebruikte tagnaam laat de workflow stoppen; verhoog dan `version`.
- **Release-asset voor mise:** nieuwe workflow `Release-asset` (bij een gepubliceerde release, en via workflow_dispatch met een tag) bouwt `firda-template-typst-<versie>.tar.gz` met de indeling `firda-template-typst-<versie>/local/firda-template/<versie>/`, plus een SHA-256-bestand, en hangt beide aan de release. De workflow controleert dat de tag bij de versie in `typst.toml` hoort, dat Work Sans in het asset zit en dat Larken er niet in zit. De inhoud is gelijk aan het eerdere asset `firda-template-<versie>.tar.gz`.
- **Release-asset, controles en reproduceerbaarheid:** de controle op paden buiten de package-map werkt nu echt (vaste tekstvergelijking). Symlinks in het asset worden geweigerd, en een fontbestand met "Larken" in de inhoud ook. Het archief is reproduceerbaar (vaste volgorde, eigenaar en committijd, gzip zonder tijdstempel), zodat opnieuw bouwen dezelfde SHA-256 geeft.
- **README:** gebruik in andere repo's via mise en een vastgezette release (`asset_pattern`, postinstall-hook, `vendor/`, `TYPST_PACKAGE_PATH`). De install-scripts en `tasks.install` zijn als verouderd gemarkeerd; ze blijven staan tot alle consumers zijn overgestapt en Sven akkoord is met verwijderen.

## 0.3.2

- **Docentblad:** de paginanummer-driehoek rechtsonder is weggelaten; het nummer blijft in wit onderaan in de verticale band staan.
- **HTML-export:** `typst compile --features html --format html` geeft nette, semantische HTML. Met `context target() == "html"` slaat de template print-opmaak over (pagina, cover, driehoeken, `v()`, margenummers). De titel wordt `<h1>`, de subtitel `<p class="firda-subtitel">`, koppen worden `<h2>`–`<h6>` met het Typst-nummer in `<span class="firda-nr">` (zelfde nummers als de PDF, ook 1.1 en 1.1.1; template.firda-css hangt het in de marge), en grids worden `<div class="firda-grid">`. Het docentlabel wordt `<aside data-type="docent">`. Nieuw: `firda-callout(soort: ..., label: ...)[...]` (info, tip, waarschuwing, opdracht, docent), in HTML `<aside data-type>`. De PDF blijft pixel-gelijk.
- **Kopnummers in de marge:** het hoofdstuknummer (niveau 1) en de nummers van tussenkopjes (1.1, 1.1.1) hangen in de linkermarge, rechts uitgelijnd tegen de tekstkolom. De koptekst lijnt uit met de lopende tekst.
- **Linkkleur:** links naar URL's staan in `linkBlauw` (`morgendauwBlauw.darken(45%)`, contrast 5,2:1 op wit, WCAG AA) met een dunne onderstreping. Interne links (inhoudsopgave, verwijzingen) houden hun eigen opmaak.
- **Tussenkopjes in Larken:** kopjes van niveau 2 en lager staan nu in Larken regular (net als H1) in plaats van Work Sans semibold. Wijkt bewust af van de Firda-huisstijl.
- **Licentie:** MIT-LICENSE toegevoegd; privé-repos als intern gemarkeerd in de docs.

## 0.3.1

- **Differentiatie per stap** in de Ontwerp-tabel van `firda-lesbeschrijving`: optioneel veld `differentiatie` per stap, als tekst (of lijst) of per niveau (`basis`, `ondersteuning`, `uitdaging`). Staat als afgebakend blokje (gele lijn links, labels in leisteen groen semibold) onder de activiteit in de kolom "Ontwerp van de activiteit"; geen extra kolom, de 4 kolommen van het formulier blijven. Leeg of ontbrekend: niets. Onbekende niveaus geven een duidelijke fout.
- Sjabloon en voorbeeldles (PDO + SQLite) aangevuld.

## 0.3.0

- **Lesbeschrijvingsformulier:** nieuwe functie `firda-lesbeschrijving(data)` in een eigen module (`lesbeschrijving.typ`). Maakt het lesbeschrijvingsformulier van de PDG (NHL Stenden) uit een YAML-dictionary: cover met `Lesbeschrijving · <klas> · <datum>` in het balkje; blad 1 met lesgegevens, de kopregel met hulptekst en de vakken Betekenis t/m Gebruikte bronnen; blad 2 "Ontwerp" met de fasen Inleiding, Kern en Afsluiting (herhaalde tabelkop, totaaltijd per fase en per les). Verplicht: `titel` en `datum` (panic met veldnaam); lege velden worden vakken met schrijflijnen, een leeg YAML-bestand geeft een leeg formulier. Instellingen `doelgroep` ("studenten"), `toon-hulptekst` (true), `ontwerp-liggend` (false), `subtitel`.
- `sjablonen/lesbeschrijving.yaml` (leeg, met uitleg per veld) en voorbeeld `voorbeelden/lesbeschrijving.yaml` (PDO + SQLite). `mise run compile` maakt ook de voorbeeldles en het lege formulier.
- **Entrypoint is nu `lib.typ`** (alles uit `template.typ` plus `firda-lesbeschrijving`); imports via `@local/firda-template:0.3.0` werken zoals voorheen.
- Nieuwe repo [lesvoorbereidingen](https://github.com/Firda-Sneek/curriculum.lesvoorbereidingen) (intern, privé) met de mise-tasks `nieuwe-les`, `les`, `lessen` en `lessen-watch` (bash en PowerShell).

## 0.2.4

- **Meer ruimte rond het cover-balkje:** `cover-balkje-marge` standaard 3 cm horizontaal tot de snijlijn (loodrecht ca. 2,6 cm), was 0,7 cm. Nieuwe parameter `cover-balkje-onderrand` (standaard 1,65 cm, gelijk aan de standaardpositie van een balkje van één regel op 92%): een hoger balkje schuift omhoog in plaats van dichter bij de onderrand te komen (was 1 cm). Een subtitel die niet past breekt over meer regels. Korte subtitels (bv. "Handleiding projectdocumentatie") veranderen niet.

## 0.2.3

- **Cover-balkje binnen het donkere vlak:** de tekstbreedte van het gele balkje op de cover volgt uit de geometrie. De schuine kant loopt evenwijdig aan de snijlijn, op minstens `cover-balkje-marge` (standaard 0,7 cm horizontaal) afstand, gemeten op de bovenkant van het balkje (het smalste punt). Daarnaast geldt hoogstens 80% van de tekstbreedte. Een lange subtitel loopt door op meer regels in plaats van in het witte deel uit te steken. Een hoger balkje schuift omhoog (onderkant minstens 1 cm boven de papierrand); de breedte wordt dan opnieuw berekend. Schaalt mee met `cover-balkje-dy` en `cover-snijlijn`.
- `firda-balkje(max-width: ...)` accepteert naast een ratio ook een vaste lengte.

## 0.2.2

- **Paginanummer in een driehoek rechtsonder:** op elke pagina (behalve de cover) een leisteen groene driehoek tegen de onder- en rechterrand, schuine zijde onder +60° (breedte `paginanummer-breedte`, standaard 1,7 cm; hoogte = breedte × √3 ≈ 2,94 cm). Het nummer staat in wit Work Sans SemiBold (11pt bij 1,7 cm, schaalt mee) als `n` in plaats van `n/N` in de tekst. Uitzetten met `paginanummer-driehoek: false` (dan weer een nummer rechtsonder in de voettekst). De driehoek blijft binnen de marges van 3 cm en is een PDF-artifact.
- **Subtitel in het gele balkje:** op de cover staat `subtitle` in het gele balkje (op `cover-balkje-dy`) in plaats van als regel onder de titel. Zonder subtitel toont het balkje `cover-balkje`; is dat ook leeg, dan is er geen balkje. Zonder cover blijft de subtitel onder de titel staan.
- Docs, README en voorbeeld bijgewerkt.

## 0.2.1

- **Cover:** groot Firda-logo (`cover-logo-width`, standaard 35% van de paginabreedte) met meegeschaalde jade driehoek, nu in de achtergrond zodat niets wordt afgesneden.
- **Cover-balkje lager:** positie via `cover-balkje-dy` (standaard 92%, toegestaan 50–95%); de onderkant blijft minstens 1 cm boven de papierrand.
- **Balkje:** `max-width` (standaard 80%); langere tekst loopt door op meer regels, de breedte past zich aan de tekst aan.
- **Titelruimte:** het titelblok houdt `cover-title-gap` (standaard 1,25 × titelgrootte) horizontale afstand tot de 60°-zijde van de logodriehoek en tot de diagonaal, berekend uit de geometrie (werkt voor elke `cover-logo-width`).
- **Fonts opt-in, geen warnings:** Larken alleen met `--input firda-larken=true` of `larken: true`; Constantia/Segoe UI alleen met `--input firda-systeemfonts=true` of `system-fonts: true`. De mise-tasks geven de inputs automatisch mee (Larken gevonden door `mise run install` of `FIRDA_LARKEN=1`; systeemfonts op Windows of `FIRDA_SYSTEEMFONTS=1`).
- **Hoofdstuknummer naast de kop:** het grote Larken-nummer staat nu naast de koptekst (zelfde basislijn) in plaats van erboven; lange koppen lopen door in de tekstkolom, geen overlap meer. De inhoudsopgave gebruikt een vaste nummerkolom.
- Docs (`docs/huisstijl.md`) en README bijgewerkt; dit changelog toegevoegd.

## 0.2.0

- **Huisstijl:** Firda-kleuren, Larken voor titel/hoofdkoppen/quotes/grote cijfers, Work Sans (OFL, meegeleverd) voor de rest; `docs/huisstijl.md`.
- **Parameters:** `font-size`, `lang`, `heading-numbering`, `pagebreak-h1`, `date`, `subheading-color`, `paper`.
- **Tekstelementen:** `firda-intro`, `firda-subtitel`, `firda-quote`, `firda-getal`.
- **Opmaakelementen (60°):** `firda-diagonaal-vlak`, `firda-diagonale-lijn`, `firda-balkje`.
- **Varianten:** `firda-document` (met cover), `firda-briefing`, `firda-docentblad`.
- **Toegankelijkheid:** alt-tekst bij het logo, decoratie als PDF-artifact, compileren als PDF/UA-1.
- Kebab-case namen; de oude snake_case-namen werken nog als deprecated alias.

## 0.1.0

- Eerste versie: basistemplate met Firda-kleuren en logo.
