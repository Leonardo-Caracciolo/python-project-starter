param(
  [Parameter(Mandatory=$true)][string]$Templates,
  [Parameter(Mandatory=$true)][string]$DestBase,
  [Parameter(Mandatory=$true)][string]$ProjectName,
  [Parameter(Mandatory=$true)][string]$UseTemplate,
  [Parameter(Mandatory=$true)][string]$Tech
)

$dest = Join-Path $DestBase $ProjectName

if ($UseTemplate -ne "yes") {
  New-Item -ItemType Directory -Force -Path $dest | Out-Null
  Write-Host "Created empty project -> $dest"
  exit 0
}

$src = Join-Path $Templates $Tech

if (-not (Test-Path $src)) {
  Write-Error "Template folder not found: $src"
  exit 1
}

Copy-Item -Recurse -Force $src $dest
Write-Host "Created project from template: $Tech -> $dest"
