# AGENTS.md

Korte instructie voor AI-codeeragents in deze repository.

Typst-library `@local/firda-template`: huisstijl voor documenten van Firda Sneek. Entrypoint: `lib.typ`. Versie: `version` in `typst.toml`.

## Commando's

Installeer tools met `mise install`. Gebruik daarna de bestaande mise-tasks:

| Task | Wat het doet |
| --- | --- |
| `mise run install` | Downloadt Work Sans en installeert deze repo als `@local/firda-template:<versie>` |
| `mise run compile` | Compileert `voorbeeld.typ` en `voorbeelden/*.typ` naar `out/` als PDF/UA-1 |
| `mise run watch` | Typst watch op `voorbeeld.typ` |
| `mise run preview` | Eerste pagina's van `voorbeeld.typ` als PNG in `out/` |

PDF's zijn PDF/UA-1. Fonts lopen via de mise-vars (`--font-path` naar `assets/fonts` en `fonts/`).

Nieuwe hulpscripts: Python met PEP 723, `uv run --script`, en `python` + `uv` als mise-tools. Geen nieuwe `.sh`- of `.ps1`-bestanden. De bestaande `scripts/install.sh` en `scripts/install.ps1` zijn legacy; niet in dezelfde PR omzetten.

## Structuur

- `lib.typ`, `template.typ`, `typst.toml`: het package.
- `voorbeeld.typ`, `voorbeelden/`, `sjablonen/`: voorbeelden en YAML-sjablonen (o.a. lesbeschrijving).
- `assets/fonts`: Work Sans (meegeleverd). `fonts/`: eigen Larken, gitignored.
- `docs/`: documentatie in Typst/Markdown over de huisstijl.
- `scripts/`: installatie van het local package.
- `out/`: gegenereerde PDF's en previews, niet committen.

## Conventies

- Documentatie in Typst.
- Versie staat in `typst.toml`. Een push naar `main` publiceert die versie als er nog geen release voor is (workflow `Release`). Het asset gaat aan een draft en de release wordt daarna pas gepubliceerd. De workflow pusht niet naar `main`. Verhoog de versie in een pull request. Een tagnaam van een immutable release kan niet opnieuw gebruikt worden; `v0.4.0` en `v0.4.1` hebben geen bruikbaar asset.
- Larken is een commercieel font: nooit committen. Alleen gebruiken als `mise run install` het vond (marker `fonts/.larken`) of met `FIRDA_LARKEN=1` / `FIRDA_FONT_PATH`.
- Zonder Larken: koppen in Libertinus Serif, tekst in Work Sans, geen font-warnings forceren.
- Repo-namen volgen `prefix.kebab-case`.

## Niet aanraken

- Gegenereerde output in `out/`.
- `fonts/` (Larken) en andere gitignored fontbestanden.
- Vendor- of package-installaties buiten de repo (Typst data-dir), tenzij een task dat bewust doet.
- Echte leerlinggegevens: nooit in voorbeelden, testdata of screenshots. Alleen fictieve gegevens.
- Nooit naar Eduarte schrijven.
- Geen wachtwoorden, tokens of codes in de chat of in de repo.
- Geen tags of releases maken.
- Niets openbaar maken zonder expliciete ok van Sven (deze repo is privé).

## Pull requests

- Branch vanaf `main`.
- Commits: `Refs #n` (nooit `Closes` of `Fixes`), en altijd `Signed-off-by` (`git commit -s`).
- GitHub-werk van Grok Bot loopt via het account **Imbotz**, zodat Sven als controleur kan goedkeuren.
- Review en merge door Sven of een docent. Nooit zelf mergen.
