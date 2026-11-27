# Reconstruit les deux aperçus du laboratoire sans toucher aux exports du diaporama.
# Usage : powershell -ExecutionPolicy Bypass -File .\construire-apercus.ps1

$atelier = $PSScriptRoot
$cli = Join-Path $atelier '..\..\node_modules\.bin\likec4.cmd'
if (-not (Test-Path $cli)) {
  Write-Error "CLI LikeC4 introuvable : lancez 'pnpm install' dans le dossier presentation."
  exit 1
}

$builds = @(
  @{ Source = 'modele';     Sortie = 'apercu' },
  @{ Source = 'v1-vers-v2'; Sortie = 'apercu-v1-vers-v2' }
)

foreach ($build in $builds) {
  $source = Join-Path $atelier $build.Source
  $sortie = Join-Path $atelier $build.Sortie
  Write-Host "== $($build.Source) -> $($build.Sortie)"

  Push-Location $source
  try {
    & $cli validate .
    if ($LASTEXITCODE -ne 0) { Write-Error "Validation échouée : $($build.Source)"; exit 1 }

    if (Test-Path $sortie) { Remove-Item $sortie -Recurse -Force }
    & $cli build . --output $sortie --use-hash-history --output-single-file
    if ($LASTEXITCODE -ne 0) { Write-Error "Build échoué : $($build.Source)"; exit 1 }
  }
  finally {
    Pop-Location
  }
}

Write-Host "Aperçus prêts : apercu\index.html et apercu-v1-vers-v2\index.html"
