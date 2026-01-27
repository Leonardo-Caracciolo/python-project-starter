Set-StrictMode -Version Latest

function Install-ProjectDependencies {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath,

        [Parameter(Mandatory)]
        [ValidateSet("pip", "uv")]
        [string]$PackageManager,

        [Parameter(Mandatory)]
        [string[]]$Packages
    )

    if ($Packages.Count -eq 0) { return }

    $venvPython = Join-Path $ProjectPath ".venv\Scripts\python.exe"
    if (-not (Test-Path -LiteralPath $venvPython)) {
        throw "Cannot install deps: venv not found at '$venvPython'. Create venv first."
    }

    & $venvPython -m pip install --upgrade pip | Out-Host

    if ($PackageManager -eq "uv") {
        Push-Location $ProjectPath
        try {
            & uv pip install --python ".venv" @Packages | Out-Host
        }
        finally {
            Pop-Location
        }
        return
    }

    & $venvPython -m pip install @Packages | Out-Host
}

function Get-PackagesForTechFromConfig {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$TechKey,

        [Parameter(Mandatory)]
        [pscustomobject]$ConfigObject
    )

    $techKeyNorm = $TechKey.Trim().ToLowerInvariant()

    $match = $ConfigObject.technologies | Where-Object {
        $_.key -and ($_.key.ToString().Trim().ToLowerInvariant() -eq $techKeyNorm)
    } | Select-Object -First 1

    if ($null -eq $match) {
        $available = ($ConfigObject.technologies | ForEach-Object { $_.key }) -join ", "
        throw "Unknown technology '$TechKey'. Available: $available"
    }

    if ($null -eq $match.deps) { return @() }

    $deps = @()
    foreach ($d in $match.deps) {
        if ($null -ne $d -and $d.ToString().Trim().Length -gt 0) {
            $deps += $d.ToString()
        }
    }
    return $deps
}
