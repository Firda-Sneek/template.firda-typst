# firda-template

Typst-package met de Firda-huisstijl (kleuren, logo, koppen, tabellen) voor documenten van de opleiding Software Developer.
Package: `@local/firda-template:0.1.0` (versie staat in `typst.toml`).

Auteur: Sven Imholz

## Aan de slag

Vereist: [mise](https://mise.jdx.dev) en git. mise installeert de juiste Typst-versie (zie `mise.toml`).

```sh
mise install        # installeert typst (versie uit mise.toml)
mise run install    # installeert deze repo als @local/firda-template:<versie>
mise run compile    # voorbeeld.typ -> out/voorbeeld.pdf
mise run watch      # typst watch op voorbeeld.typ (mise run watch --open opent de PDF)
```

Eerste keer in deze map? Dan vraagt mise om de config te vertrouwen (`mise trust`).

## Installatie als local package

`mise run install` leest `name` en `version` uit `typst.toml` en maakt een link van
`{data-dir}/typst/packages/local/firda-template/<versie>` naar deze repo. Wijzigingen in de template zijn daardoor direct zichtbaar in andere projecten.

| OS | `{data-dir}` | Link |
|---|---|---|
| Linux | `$XDG_DATA_HOME` of `~/.local/share` | symlink |
| macOS | `~/Library/Application Support` | symlink |
| Windows | `%APPDATA%` | directory junction (geen admin/Developer Mode nodig) |

- Is `TYPST_PACKAGE_PATH` gezet, dan wordt die map gebruikt.
- `FIRDA_INSTALL_MODE=copy mise run install` maakt een kopie in plaats van een link (bijvoorbeeld voor een vaste versie).
- Staat er op de doelplek al een gewone map (bijvoorbeeld een handmatige kopie of clone), dan stopt het script. Die map verplaats of verwijder je zelf.
- Beperking: een link volgt de huidige checkout. Zet je deze repo op een nieuwere versie, dan wijst de oude `<versie>`-link nog steeds naar dezelfde (nieuwe) bestanden. Wil je een oude versie vastzetten, gebruik dan copy-mode vanaf de juiste tag.
- Scripts: `scripts/install.sh` (Linux/macOS, ook Git Bash) en `scripts/install.ps1` (Windows).

## Gebruik

```typst
#import "@local/firda-template:0.1.0" as template

#show: template.firda_template.with(title: "Mijn document", authors: ("Sven Imholz",))

#title()
= Inleiding
```

Zie `voorbeeld.typ` voor koppen, tabellen en de huisstijlkleuren.

## Gebruikt door

| Repo | Versie |
|---|---|
| [jaarplanning](https://github.com/Firda-Sneek/jaarplanning) | `0.1.0` |
| [projectopdrachtgenerator](https://github.com/Firda-Sneek/projectopdrachtgenerator) | `0.1.0` |

## Nieuwe versie

1. Verhoog `version` in `typst.toml`.
2. Tag de release met dezelfde versie, bijvoorbeeld `git tag v0.1.0 && git push --tags`.
3. Werk de imports in de consumers bij (`@local/firda-template:<versie>`) en deze tabel.

`mise run install` in een consumer waarschuwt als de geïmporteerde versie niet overeenkomt met de versie in deze repo.

## Hoort bij

Project [Typst-tooling Firda](https://github.com/Firda-Sneek/planning/issues/5) (library):

- [jaarplanning](https://github.com/Firda-Sneek/jaarplanning): consumer
- [projectopdrachtgenerator](https://github.com/Firda-Sneek/projectopdrachtgenerator): consumer
