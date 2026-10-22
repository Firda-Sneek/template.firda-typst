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
echo "Gebruik: #import \"@local/$name:$version\": *"
