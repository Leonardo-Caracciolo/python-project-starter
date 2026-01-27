Set-StrictMode -Version Latest

function Copy-ExtrasFolder {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$ExtrasRoot,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$ExtrasSubfolder,

        [Parameter(Mandatory)]
        [string]$DestinationProjectPath
    )

    $source = Join-Path $ExtrasRoot $ExtrasSubfolder

    if (-not (Test-Path -LiteralPath $source)) {
        throw "Extras folder not found: $source"
    }

    if (-not (Test-Path -LiteralPath $DestinationProjectPath)) {
        New-Item -ItemType Directory -Path $DestinationProjectPath -Force | Out-Null
    }

    $items = Get-ChildItem -LiteralPath $source -Force
    foreach ($item in $items) {
        $target = Join-Path -Path $DestinationProjectPath -ChildPath $item.Name
        Copy-Item -LiteralPath $item.FullName -Destination $target -Recurse -Force
    }
}

function Copy-ExtrasFileAs {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$SourceFile,

        [Parameter(Mandatory)]
        [string]$DestinationFile
    )

    $destDir = Split-Path -Parent $DestinationFile
    if (-not (Test-Path -LiteralPath $destDir)) {
        New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    }

    Copy-Item -LiteralPath $SourceFile -Destination $DestinationFile -Force
}
