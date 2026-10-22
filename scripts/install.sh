#!/usr/bin/env sh
# Installeert deze repo als Typst-package @local/firda-template:<versie>.
# Standaard via een symlink (wijzigingen zijn direct zichtbaar), met
# FIRDA_INSTALL_MODE=copy wordt een kopie gemaakt.
# Auteur: Sven Imholz
set -eu

repo_dir=$(cd "$(dirname "$0")/.." && pwd)
cd "$repo_dir"

name=$(sed -n 's/^name *= *"\(.*\)".*/\1/p' typst.toml | head -n 1)
version=$(sed -n 's/^version *= *"\(.*\)".*/\1/p' typst.toml | head -n 1)
if [ -z "$name" ] || [ -z "$version" ]; then
  echo "Kon name/version niet uit typst.toml lezen" >&2
  exit 1
fi

# Typst local package dir: {data-dir}/typst/packages (of $TYPST_PACKAGE_PATH)
if [ -n "${TYPST_PACKAGE_PATH:-}" ]; then
  pkg_root="$TYPST_PACKAGE_PATH"
else
  case "$(uname -s)" in
    Darwin) data_dir="$HOME/Library/Application Support" ;;
    MINGW* | MSYS* | CYGWIN*) data_dir="${APPDATA:?APPDATA is niet gezet}" ;;
    *) data_dir="${XDG_DATA_HOME:-$HOME/.local/share}" ;;
  esac
  pkg_root="$data_dir/typst/packages"
fi

# Work Sans (OFL) downloaden als die nog ontbreekt; Larken nooit.
fonts_dir="$repo_dir/assets/fonts"
ws_url="https://raw.githubusercontent.com/weiweihuanghuang/Work-Sans/v2.010/fonts/static/TTF"
sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1
  else shasum -a 256 "$1" | cut -d' ' -f1; fi
}
while read -r hash file; do
  [ -n "$file" ] || continue
  if [ -f "$fonts_dir/$file" ] && [ "$(sha256 "$fonts_dir/$file")" = "$hash" ]; then continue; fi
  echo "Downloaden: $file"
  if command -v curl >/dev/null 2>&1; then curl -fsSL -o "$fonts_dir/$file.tmp" "$ws_url/$file"
  else wget -q -O "$fonts_dir/$file.tmp" "$ws_url/$file"; fi
  if [ "$(sha256 "$fonts_dir/$file.tmp")" != "$hash" ]; then
    rm -f "$fonts_dir/$file.tmp"
    echo "Checksum klopt niet voor $file" >&2
    exit 1
  fi
  mv "$fonts_dir/$file.tmp" "$fonts_dir/$file"
done < "$fonts_dir/worksans.sha256"
mkdir -p "$repo_dir/fonts"

# Larken gevonden (fonts/ of $FIRDA_FONT_PATH)? Dan marker fonts/.larken, zodat de
# mise-tasks --input firda-larken=true meegeven. Larken later toegevoegd? Draai
# install opnieuw of zet FIRDA_LARKEN=1 (bijv. voor Larken als systeemfont).
larken=""
for d in "$repo_dir/fonts" "${FIRDA_FONT_PATH:-}"; do
  [ -n "$d" ] && [ -d "$d" ] || continue
  if find "$d" -type f \( -iname 'larken*.otf' -o -iname 'larken*.ttf' -o -iname 'larken*.otc' -o -iname 'larken*.ttc' \) 2>/dev/null | grep -q .; then
    larken="$d"
  fi
done
if [ -n "$larken" ]; then
  : > "$repo_dir/fonts/.larken"
  echo "Larken gevonden in $larken; de mise-tasks gebruiken Larken (--input firda-larken=true)"
else
  rm -f "$repo_dir/fonts/.larken"
  echo "Geen Larken gevonden; koppen in Libertinus Serif (Windows: Constantia). Zie docs/huisstijl.md"
fi

dest="$pkg_root/local/$name/$version"
mkdir -p "$(dirname "$dest")"

if [ -L "$dest" ]; then
  rm "$dest" # alleen de oude symlink, niet de inhoud
elif [ -e "$dest" ]; then
  if [ "${FIRDA_INSTALL_MODE:-link}" = "copy" ] && [ -f "$dest/.firda-install-copy" ]; then
    rm -rf "$dest" # eerdere kopie van dit script
  else
    echo "Er staat al een map op $dest (geen symlink)." >&2
    echo "Verwijder of verplaats die map zelf en draai 'mise run install' opnieuw." >&2
    exit 1
  fi
fi

if [ "${FIRDA_INSTALL_MODE:-link}" = "copy" ]; then
  mkdir -p "$dest"
  cp -R typst.toml template.typ assets "$dest/"
  : > "$dest/.firda-install-copy"
  echo "Gekopieerd: $repo_dir -> $dest"
else
  ln -s "$repo_dir" "$dest"
  echo "Symlink: $dest -> $repo_dir"
fi
# Meerdere versies: een oudere link naar deze repo werkt niet meer, want Typst
# controleert de versie in typst.toml ("mismatched version"). Oude versie nodig?
# Installeer die als kopie vanaf de tag.
for other in "$pkg_root/local/$name"/*; do
  [ "$other" = "$dest" ] && continue
  if [ -L "$other" ] && [ "$(cd "$other" 2>/dev/null && pwd -P)" = "$(pwd -P)" ]; then
    echo "Let op: de link voor $(basename "$other") wijst ook naar deze repo (nu $version) en werkt daardoor niet meer." >&2
    echo "  Oude versie nodig? git checkout v$(basename "$other") && FIRDA_INSTALL_MODE=copy mise run install && git checkout -" >&2
    echo "  Niet meer nodig? Verwijder de link: rm \"$other\"" >&2
  fi
done
echo "Fonts: --font-path \"$fonts_dir\" --font-path \"$repo_dir/fonts\""
echo "Gebruik: #import \"@local/$name:$version\": *"
