# Copie l'atelier dans un dossier jetable pour tester apply, discard et safe-delete
# sans toucher aux sources du dépôt.
# Usage : powershell -ExecutionPolicy Bypass -File .\preparer-essai.ps1 [-Destination <dossier>]

param(
  [string]$Destination = (Join-Path $env:TEMP ('atelier-diffs-essai-' + (Get-Date -Format 'yyyyMMdd-HHmmss')))
)

$ErrorActionPreference = 'Stop'
$atelier = $PSScriptRoot
$cli = Join-Path $atelier '..\..\node_modules\.bin\likec4.cmd'
if (-not (Test-Path $cli)) {
  Write-Error "CLI LikeC4 introuvable : lancez 'pnpm install' dans le dossier presentation."
  exit 1
}
$cli = (Resolve-Path $cli).Path

if (Test-Path $Destination) {
  Write-Error "Le dossier existe déjà : $Destination"
  exit 1
}

$copie = Join-Path $Destination 'atelier-diffs'
New-Item -ItemType Directory -Path $copie -Force | Out-Null
foreach ($dossier in 'modele', 'v1-vers-v2', 'exercices') {
  Copy-Item (Join-Path $atelier $dossier) $copie -Recurse
}

# v1-vers-v2 charge ../../projects/shared : la copie garde la même position relative.
$projets = Join-Path $Destination 'projects'
New-Item -ItemType Directory -Path $projets -Force | Out-Null
Copy-Item (Join-Path $atelier '..\projects\shared') $projets -Recurse

Write-Host "Copie jetable prête : $copie"
Write-Host ''
Write-Host 'Dans une console PowerShell :'
Write-Host "  `$likec4 = '$cli'"
Write-Host "  Set-Location '$(Join-Path $copie 'modele')'"
Write-Host '  & $likec4 diff list'
Write-Host ''
Write-Host "Pour tout effacer ensuite : Remove-Item '$Destination' -Recurse -Force"
