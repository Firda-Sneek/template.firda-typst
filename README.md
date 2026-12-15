# firda-template

Typst-package met de Firda-huisstijl voor documenten van de opleiding Software Developer.
Package: `@local/firda-template:0.3.2` (versie staat in `typst.toml`).
Huisstijlregels en hoe de template ze toepast: [`docs/huisstijl.md`](docs/huisstijl.md).

Auteur: Sven Imholz · Licentie: MIT (zie [Licenties](#licenties))

## Aan de slag

Vereist: [mise](https://mise.jdx.dev) en git. mise installeert de juiste Typst-versie (zie `mise.toml`).

```sh
mise install        # installeert typst (versie uit mise.toml)
mise run install    # downloadt Work Sans en installeert deze repo als @local/firda-template:<versie>
mise run compile    # voorbeeld.typ + voorbeelden/*.typ -> out/*.pdf (PDF/UA-1)
mise run watch      # typst watch op voorbeeld.typ (mise run watch --open opent de PDF)
mise run preview    # eerste pagina's van voorbeeld.typ als PNG in out/
```

Eerste keer in deze map? Dan vraagt mise om de config te vertrouwen (`mise trust`).

### Fonts

- **Work Sans** (OFL) staat in `assets/fonts/`. `mise run install` downloadt ontbrekende bestanden en controleert de checksums.
- **Larken** heeft een licentie per gebruiker en wordt nooit gecommit. Zet je eigen Larken in `fonts/` (gitignored) of zet `FIRDA_FONT_PATH`, en draai daarna `mise run install`.
- **Geen font-warnings:** Typst waarschuwt bij elke fontnaam die het niet vindt (`unknown font family: larken`). Daarom gebruikt de template Larken en de Office-vervangers alleen als je ze aanzet:

  | Font | Aan met | mise-tasks doen dat automatisch als |
  |---|---|---|
  | Larken | `--input firda-larken=true` of `larken: true` | `mise run install` Larken vond in `fonts/` of `FIRDA_FONT_PATH` (marker `fonts/.larken`), of `FIRDA_LARKEN=1` (Larken als systeemfont) |
  | Constantia, Segoe UI | `--input firda-systeemfonts=true` of `system-fonts: true` | je op Windows werkt, of `FIRDA_SYSTEEMFONTS=1` |

  Zonder iets aan te zetten: koppen in Libertinus Serif (zit in Typst), tekst in Work Sans, en geen warnings. Larken later toegevoegd? Draai `mise run install` opnieuw.
- Een Typst-package kan zelf geen fonts registreren. Daarom geven de mise-tasks `--font-path` mee. Zonder mise: `typst compile --font-path assets/fonts --font-path fonts [--input firda-larken=true] ...`.

## Gebruik in een andere repo (mise en releases)

Een repo die `@local/firda-template` gebruikt, haalt een vastgezette release op met mise. Dat is de werkwijze voor privé-afhankelijkheden: altijd een releaseversie, nooit een lokale clone, junction of symlink, of `main`. Zie [Werkwijze privé-afhankelijkheden](https://github.com/Firda-Sneek/.github/pull/2) (Firda-Sneek/.github, PR #2). Na de merge van die PR verwijst deze link naar het samengevoegde document.

Eenmalig per pc: `gh auth login` met een account dat de privé-repo's van Firda-Sneek mag lezen. mise gebruikt die login.

In de `mise.toml` van de consumer:

```toml
[tools]
typst = "0.15.1"
"github:fornwall/rust-script" = "0.36.0"
"github:Firda-Sneek/template.firda-typst" = { version = "0.3.2", asset_pattern = "firda-template-typst-*.tar.gz" }

[hooks]
postinstall = "rust-script scripts/vendor-releases.rs"

[env]
TYPST_PACKAGE_PATH = "{{config_root}}/vendor/typst"
```

- **Exacte versie:** zet de versie volledig neer, zoals `0.3.2`. Niet `latest`, geen prefix zoals `0.3` en geen bereik.
- **`asset_pattern`:** kiest het asset `firda-template-typst-<versie>.tar.gz`.
- **Postinstall-hook:** het rust-script `scripts/vendor-releases.rs` in de consumer kopieert `local/` uit de installatiemap van mise naar `vendor/typst/local/`. `vendor/` staat niet in git (`/vendor/` in `.gitignore`).
- **`TYPST_PACKAGE_PATH`:** wijst naar `vendor/typst`, zodat Typst `@local/firda-template:0.3.2` vindt.
- `mise install` haalt de release op en draait de hook.

Een versie bijwerken: pas de versie in `mise.toml` aan, draai `mise install` en pas de import aan.

Het asset heeft deze indeling:

```text
firda-template-typst-<versie>.tar.gz
  firda-template-typst-<versie>/
    local/firda-template/<versie>/   typst.toml, lib.typ, template.typ, lesbeschrijving.typ,
                                     README.md, CHANGELOG.md, LICENSE, assets/ (logo, Work Sans, OFL)
```

mise haalt de bovenste map eraf. Bij het asset staat `firda-template-typst-<versie>.tar.gz.sha256`. Work Sans (OFL) zit in het asset; Larken nooit. De workflow [`.github/workflows/release-asset.yml`](.github/workflows/release-asset.yml) bouwt het asset, zie [Nieuwe versie](#nieuwe-versie).

Dit werkt pas als een release het nieuwe asset heeft. Release v0.3.2 heeft nu alleen `firda-template-0.3.2.tar.gz`, met de package-bestanden in de hoofdmap.

### Verouderd: install-scripts

`scripts/install.sh`, `scripts/install.ps1` en `tasks.install` zijn **verouderd**. Ze blijven staan tot alle consumers op mise met releases zijn overgestapt en Sven akkoord is met verwijderen.

`mise run install` leest `name` en `version` uit `typst.toml` en maakt een link van
`{data-dir}/typst/packages/local/firda-template/<versie>` naar deze repo. Wijzigingen in de template zijn daardoor direct zichtbaar in andere projecten.

| OS | `{data-dir}` | Link |
|---|---|---|
| Linux | `$XDG_DATA_HOME` of `~/.local/share` | symlink |
| macOS | `~/Library/Application Support` | symlink |
| Windows | `%APPDATA%` | directory junction (geen admin/Developer Mode nodig) |

- Is `TYPST_PACKAGE_PATH` gezet, dan wordt die map gebruikt.
- `FIRDA_INSTALL_MODE=copy mise run install` maakt een kopie in plaats van een link.
- Staat er op de doelplek al een gewone map (bijvoorbeeld een handmatige kopie of clone), dan stopt het script. Die map verplaats of verwijder je zelf.
- **Meerdere versies:** een link volgt de huidige checkout. Een oudere link (bijv. `0.1.0`) die naar deze repo wijst werkt na een versiebump niet meer: Typst geeft `package manifest contains mismatched version`. Het script waarschuwt hiervoor. Heb je de oude versie nog nodig, installeer die dan als kopie vanaf de tag: `git checkout v0.1.0 && FIRDA_INSTALL_MODE=copy mise run install && git checkout main` (verwijder eerst de oude link). Kopieën van verschillende versies staan gewoon naast elkaar.
- Scripts: `scripts/install.sh` (Linux/macOS, ook Git Bash) en `scripts/install.ps1` (Windows).
- Voor werk aan de template zelf blijven `mise run install` en de compile-tasks bruikbaar; de voorbeelden importeren de template via een pad in de repo.

## Gebruik

```typst
#import "@local/firda-template:0.3.2" as template

#show: template.firda-document.with(
  title: "Mijn document",
  subtitle: "Ondertitel",  // op de cover in het gele balkje
  authors: ("Sven Imholz",),
  date: none,          // vandaag; of datetime(year: 2026, month: 10, day: 22)
  cover: true,         // titelpagina met diagonaal vlak en groot logo
  cover-balkje: [Typst-tooling Firda], // balkjetekst als er geen subtitle is; positie: cover-balkje-dy (92%)
  // het balkje blijft in het donkere vlak, cover-balkje-marge (3cm) van de snijlijn
  // en cover-balkje-onderrand (1.65cm) van de onderrand
)

= Inleiding
#template.firda-intro[Korte intro.]
#template.firda-quote[Leren doe je samen]
#template.firda-balkje[Inschrijven kan tot 1 november]
```

| Functie | Wat |
|---|---|
| `firda-template` | Basis-show-regel: fonts, kleuren, koppen, tabellen, logo. Parameters: `font-size` (11pt), `lang` ("nl"), `heading-numbering` ("1."), `pagebreak-h1` (true), `title-size`, `heading1-size`, `subheading-color`, `paper` ("a4"), `date`, `paginanummer-driehoek` (true), `paginanummer-breedte` (1.7cm) |
| `firda-document` | Titelpagina (optioneel cover; `subtitle` staat dan in het gele balkje), auteurs, datum, inhoudsopgave |
| `firda-briefing` | Opdrachtbriefing voor studenten met tabel `gegevens: (Leerlevel: "3", ...)` |
| `firda-docentblad` | Docentblad, op elke pagina gemarkeerd als alleen voor docenten |
| `firda-lesbeschrijving(data)` | Lesbeschrijvingsformulier (PDG, NHL Stenden) uit een YAML-dictionary, zie [Lesbeschrijving](#lesbeschrijving) |
| `firda-intro`, `firda-subtitel`, `firda-quote`, `firda-getal` | Typografische elementen |
| `firda-diagonaal-vlak`, `firda-diagonale-lijn`, `firda-balkje` | Opmaakelementen (60°, zie docs) |

Zie `voorbeeld.typ` en `voorbeelden/` voor alle elementen.
**Deprecated:** `firda_template`, `firda_document`, `firda_logo` en `firda_logo_met_driehoek` werken nog als alias, maar gebruik de kebab-case namen.

## HTML-export

Dezelfde bron werkt ook als webpagina (Typst 0.15.1 of nieuwer):

```sh
typst compile --features html --format html document.typ
```

In HTML laat de template alle print-opmaak weg: geen pagina, cover, driehoeken, `v()` of margenummers. De titel wordt `<h1>`, de subtitel `<p class="firda-subtitel">`, koppen worden `<h2>` t/m `<h6>` en grids `<div class="firda-grid">`. Je hoeft in je documenten niets aan te passen. Het kopnummer staat in `<span class="firda-nr">`, met dezelfde nummers als in de PDF. Voor de opmaak gebruik je de webstijl uit `template.firda-css`; die hangt het nummer in de marge, net als in de PDF. Gebruik daarbij géén `<main data-nummering>`, anders krijg je dubbele nummers. Kaders maak je met `firda-callout`:

```typ
#template.firda-callout(soort: "tip")[Sla je werk vaak op.]
```

Soorten: `info`, `tip`, `waarschuwing`, `opdracht`, `docent`. In de PDF is dat een kader met een gekleurde lijn links; in HTML een `<aside data-type="tip">`. Een lesbeschrijving is alleen voor PDF bedoeld. De PDF-uitvoer verandert hierdoor niet.

## Lesbeschrijving

`firda-lesbeschrijving(data)` (module `lesbeschrijving.typ`) maakt het lesbeschrijvingsformulier van de PDG (NHL Stenden) in de huisstijl, gevuld uit YAML:

```typst
#import "@local/firda-template:0.3.2": firda-lesbeschrijving
#firda-lesbeschrijving(yaml("/lessen/2026-11-03-pdo-en-sqlite.yaml"))
```

- **Cover** met titel en in het gele balkje `Lesbeschrijving · <klas> · <datum>`.
- **Blad 1 "Lesbeschrijvingsformulier":** lesgegevens (naam, datum, klas/groep, vak/module, lesnummer, duur, lokaal, mentor/werkplekbegeleider), de kopregel Betekenissen | Beginsituatie | Doel en activiteit(en) met de hulptekst van het formulier, en de vakken Betekenis, Beginsituatie, Doel, Persoonlijk leerdoel, Gebruikte bronnen (boeken, naslagwerken, methoden). Namen en volgorde zoals het origineel.
- **Blad 2 "Ontwerp":** tabel Tijd | Ontwerp van de activiteit | Didactische werkvormen en leerlingactiviteiten | Organisatie en middelen, met de fasen Inleiding, Kern en Afsluiting. Per fase een lijst stappen (`tijd`, `activiteit`, `werkvorm`, `organisatie`). De tabel breekt over pagina's met herhaalde kop. Tijden als `10 min` of `09:00–09:10` geven een totaal per fase en per les.
- **Differentiatie per stap** (optioneel): onder de activiteit, zonder extra kolom. Leeg of weg = niets.

  ```yaml
  ontwerp:
    kern:
      - tijd: 40 min
        activiteit: "Hands-on: eigen formulier opslaan en tonen."
        werkvorm: Zelfstandig of in tweetallen.
        organisatie: Laptops, starter-repo.
        differentiatie:            # of gewoon tekst: differentiatie: "..."
          basis: Eigen formulier opslaan en alle rijen tonen.
          ondersteuning: Starter met een ingevulde CREATE TABLE.
          uitdaging: UPDATE/DELETE toevoegen of sorteren met ORDER BY.
  ```
- **Verplicht:** `titel` en `datum`; ontbreekt er een, dan een panic met de veldnaam. Onbekende velden (typfouten) geven ook een panic.
- **Leeg = invulbaar:** een leeg veld wordt een vak met schrijflijnen; een leeg YAML-bestand geeft een printbaar leeg formulier (de vakken van blad 1 vullen samen precies de pagina).
- **Instellingen** (in YAML of als argument): `doelgroep` (standaard `"studenten"`, vervangt "kinderen" in de hulptekst), `toon-hulptekst` (standaard `true`: het formulier is voorgeschreven en de hulptekst helpt bij invullen en beoordelen), `ontwerp-liggend` (standaard `false`: staand zoals het formulier; vier kolommen passen goed), `subtitel`.
- Sjabloon met uitleg per veld: [`sjablonen/lesbeschrijving.yaml`](sjablonen/lesbeschrijving.yaml); voorbeeld: [`voorbeelden/lesbeschrijving.yaml`](voorbeelden/lesbeschrijving.yaml) (PDO + SQLite). `mise run compile` maakt beide als PDF.
- **Automatisch genereren, nieuwe les maken:** in de repo [lesvoorbereidingen](https://github.com/Firda-Sneek/curriculum.lesvoorbereidingen) (intern, privé) (`mise run nieuwe-les`, `les`, `lessen`, `lessen-watch`, ook op Windows). Typst leest YAML alleen binnen `--root`, dus de lessen staan in die repo en een kleine wrapper `les.typ` leest `--input bestand=...`.

## Gebruikt door

| Repo | Versie |
|---|---|
| [jaarplanning](https://github.com/Firda-Sneek/curriculum.jaarplanning) (intern, privé) | `0.3.1` |
| [projectopdrachtgenerator](https://github.com/Firda-Sneek/tool.projectopdrachtgenerator) (intern, privé) | `0.3.1` |
| [projectdocumentatie](https://github.com/Firda-Sneek/curriculum.projectdocumentatie) (intern, privé) | `0.3.1` |
| [lesvoorbereidingen](https://github.com/Firda-Sneek/curriculum.lesvoorbereidingen) (intern, privé) | `0.3.1` |

## Nieuwe versie

1. Verhoog `version` in `typst.toml` en schuif de tekst onder `## Unreleased` in [`CHANGELOG.md`](CHANGELOG.md) naar die versie.
2. Merge de pull request naar `main`. De workflow [Release](.github/workflows/release.yml) maakt tag `v<versie>` en de GitHub-release op die merge-commit, en start daarna [Release-asset](.github/workflows/release-asset.yml). Die bouwt `firda-template-typst-<versie>.tar.gz` en de SHA-256 en hangt ze aan de release.
3. Werk de imports in de consumers bij (`@local/firda-template:<versie>`) en de tabel hierboven.

De workflow wijzigt `main` niet. `main` verlangt een pull request, en een release die de workflow met `GITHUB_TOKEN` aanmaakt start `Release-asset` niet vanzelf; daarom start Release die workflow zelf.

Releases zijn immutable. De tag blijft aan één commit vast, de assets kunnen niet vervangen worden, en een tagnaam blijft geblokkeerd nadat de release is verwijderd. Versie 0.4.0 is zo'n naam: de release wees naar de commit waarin `typst.toml` nog `0.3.2` zei. De eerstvolgende publiceerbare versie is 0.4.1.

Blijft de versie gelijk, dan krijgt het asset dezelfde naam als het asset van de vorige release. De workflow overschrijft een bestaand asset niet en faalt dan.

Moet een asset opnieuw aan een release worden gehangen, bijvoorbeeld na een mislukte run? Verwijder dan eerst met de hand het bestaande `firda-template-typst-<versie>.tar.gz` en het `.sha256`-bestand van die release, en start daarna `Release-asset` opnieuw via workflow_dispatch.

`mise run install` in een consumer waarschuwt als de geïmporteerde versie niet overeenkomt met de versie in deze repo.

## Hoort bij

Project [Typst-tooling Firda](https://github.com/Firda-Sneek/docent.planning/issues/5) (intern, privé; library):

- [jaarplanning](https://github.com/Firda-Sneek/curriculum.jaarplanning) (intern, privé): consumer
- [projectopdrachtgenerator](https://github.com/Firda-Sneek/tool.projectopdrachtgenerator) (intern, privé): consumer
- [projectdocumentatie](https://github.com/Firda-Sneek/curriculum.projectdocumentatie) (intern, privé): consumer (handleidingen projectdocumentatie; ook package voor de bijlagen van projectopdrachtgenerator)
- [lesvoorbereidingen](https://github.com/Firda-Sneek/curriculum.lesvoorbereidingen) (intern, privé): consumer (lesbeschrijvingen uit YAML)

## Licenties

- Code in deze repo: **MIT**, © 2026 Sven Imholz. Zie [`LICENSE`](LICENSE). De package vermeldt hetzelfde (`license = "MIT"` in `typst.toml`).
- Work Sans: SIL Open Font License 1.1 (`assets/fonts/OFL.txt`).
- Firda-logo: eigendom van Firda, niet onder MIT (`assets/Firda_Logo_Groen_RGB.svg`).
