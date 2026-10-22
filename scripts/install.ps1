# Installeert deze repo als Typst-package @local/firda-template:<versie> (Windows).
# Standaard via een directory junction (werkt zonder admin/Developer Mode),
# met $env:FIRDA_INSTALL_MODE = "copy" wordt een kopie gemaakt.
# Auteur: Sven Imholz
$ErrorActionPreference = "Stop"

$repoDir = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$toml = Get-Content (Join-Path $repoDir "typst.toml")
$name = ($toml | Select-String '^name\s*=\s*"(.+)"' | Select-Object -First 1).Matches[0].Groups[1].Value
$version = ($toml | Select-String '^version\s*=\s*"(.+)"' | Select-Object -First 1).Matches[0].Groups[1].Value
if (-not $name -or -not $version) { throw "Kon name/version niet uit typst.toml lezen" }

if ($env:TYPST_PACKAGE_PATH) {
  $pkgRoot = $env:TYPST_PACKAGE_PATH
} elseif ($env:APPDATA) {
  $pkgRoot = Join-Path $env:APPDATA "typst\packages"
} else {
  throw "APPDATA is niet gezet"
}

# Work Sans (OFL) downloaden als die nog ontbreekt; Larken nooit.
$fontsDir = Join-Path $repoDir "assets\fonts"
$wsUrl = "https://raw.githubusercontent.com/weiweihuanghuang/Work-Sans/v2.010/fonts/static/TTF"
foreach ($regel in Get-Content (Join-Path $fontsDir "worksans.sha256")) {
  $delen = $regel -split '\s+'
  if ($delen.Count -lt 2) { continue }
  $hash = $delen[0]; $file = $delen[1]
  $pad = Join-Path $fontsDir $file
  if ((Test-Path $pad) -and ((Get-FileHash -Algorithm SHA256 $pad).Hash.ToLower() -eq $hash)) { continue }
  Write-Host "Downloaden: $file"
  Invoke-WebRequest -UseBasicParsing -Uri "$wsUrl/$file" -OutFile "$pad.tmp"
  if ((Get-FileHash -Algorithm SHA256 "$pad.tmp").Hash.ToLower() -ne $hash) {
    Remove-Item "$pad.tmp"
    throw "Checksum klopt niet voor $file"
  }
  Move-Item -Force "$pad.tmp" $pad
}
New-Item -ItemType Directory -Force -Path (Join-Path $repoDir "fonts") | Out-Null

# Larken gevonden (fonts\ of $env:FIRDA_FONT_PATH)? Dan marker fonts\.larken, zodat de
# mise-tasks --input firda-larken=true meegeven. Larken later toegevoegd? Draai
# install opnieuw of zet FIRDA_LARKEN=1 (bijv. voor Larken als systeemfont).
$marker = Join-Path $repoDir "fonts\.larken"
$larken = $null
foreach ($d in @((Join-Path $repoDir "fonts"), $env:FIRDA_FONT_PATH)) {
  if (-not $d -or -not (Test-Path $d -PathType Container)) { continue }
  $hit = Get-ChildItem -Path $d -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like "larken*" -and $_.Extension -in ".otf", ".ttf", ".otc", ".ttc" } | Select-Object -First 1
  if ($hit) { $larken = $d }
}
if ($larken) {
  New-Item -ItemType File -Force -Path $marker | Out-Null
  Write-Host "Larken gevonden in $larken; de mise-tasks gebruiken Larken (--input firda-larken=true)"
} else {
  Remove-Item -Force -ErrorAction SilentlyContinue $marker
  Write-Host "Geen Larken gevonden; koppen in Constantia (Windows) of Libertinus Serif. Zie docs/huisstijl.md"
}

$dest = Join-Path (Join-Path (Join-Path $pkgRoot "local") $name) $version
New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
$mode = if ($env:FIRDA_INSTALL_MODE) { $env:FIRDA_INSTALL_MODE } else { "link" }

if (Test-Path -LiteralPath $dest) {
  $item = Get-Item -LiteralPath $dest -Force
  if ($item.LinkType) {
    # Alleen de junction/symlink zelf verwijderen, niet de inhoud
    $item.Delete()
  } elseif ($mode -eq "copy" -and (Test-Path (Join-Path $dest ".firda-install-copy"))) {
    Remove-Item -LiteralPath $dest -Recurse -Force
  } else {
    throw "Er staat al een map op $dest (geen link). Verwijder of verplaats die zelf en draai 'mise run install' opnieuw."
  }
}

if ($mode -eq "copy") {
  New-Item -ItemType Directory -Force -Path $dest | Out-Null
  foreach ($p in @("typst.toml", "template.typ", "assets")) {
    Copy-Item -Recurse -Path (Join-Path $repoDir $p) -Destination $dest
  }
  New-Item -ItemType File -Path (Join-Path $dest ".firda-install-copy") | Out-Null
  Write-Host "Gekopieerd: $repoDir -> $dest"
} else {
  $linkType = if ($IsWindows -or $env:OS -eq "Windows_NT") { "Junction" } else { "SymbolicLink" }
  New-Item -ItemType $linkType -Path $dest -Target $repoDir | Out-Null
  Write-Host "$linkType : $dest -> $repoDir"
}
# Meerdere versies: een oudere link naar deze repo werkt niet meer, want Typst
# controleert de versie in typst.toml ("mismatched version"). Oude versie nodig?
# Installeer die als kopie vanaf de tag.
Get-ChildItem -Force (Split-Path $dest) | Where-Object { $_.FullName -ne $dest -and $_.LinkType } | ForEach-Object {
  $doel = @($_.Target)[0]
  if ($doel -and ((Resolve-Path $doel).Path.TrimEnd('\', '/') -eq $repoDir.TrimEnd('\', '/'))) {
    Write-Warning "De link voor $($_.Name) wijst ook naar deze repo (nu $version) en werkt daardoor niet meer. Oude versie nodig? git checkout v$($_.Name), dan `$env:FIRDA_INSTALL_MODE='copy'; mise run install. Niet meer nodig? Verwijder de link $($_.FullName)."
  }
}
Write-Host "Fonts: --font-path `"$fontsDir`" --font-path `"$(Join-Path $repoDir 'fonts')`""
Write-Host "Gebruik: #import `"@local/$name`:$version`": *"
