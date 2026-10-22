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
Write-Host "Gebruik: #import `"@local/$name`:$version`": *"
