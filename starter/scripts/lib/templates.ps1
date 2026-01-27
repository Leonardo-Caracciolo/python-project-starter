Set-StrictMode -Version Latest

function Copy-ProjectTemplate {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$TemplatesRoot,

        [Parameter(Mandatory)]
        [string]$TemplateFolder,

        [Parameter(Mandatory)]
        [string]$DestinationProjectPath
    )

    $source = Join-Path -Path $TemplatesRoot -ChildPath $TemplateFolder

    if (-not (Test-Path -LiteralPath $source)) {
        throw "Template folder not found: $source"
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
