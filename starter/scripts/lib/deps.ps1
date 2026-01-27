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

    # Siempre tratar como array
    $pkgs = @($Packages) | Where-Object { $_ -and $_.ToString().Trim().Length -gt 0 }
    if ($pkgs.Count -eq 0) { return }

    $venvPython = Join-Path $ProjectPath ".venv\Scripts\python.exe"
    if (-not (Test-Path -LiteralPath $venvPython)) {
        throw "Cannot install deps: venv not found at '$venvPython'. Create venv first."
    }

    & $venvPython -m pip install --upgrade pip | Out-Host

    if ($PackageManager -eq "uv") {
        Push-Location $ProjectPath
        try {
            & uv pip install --python ".venv" @pkgs | Out-Host
        }
        finally {
            Pop-Location
        }
        return
    }

    & $venvPython -m pip install @pkgs | Out-Host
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

    # Si no existe deps o es null, devolver array vacío
    if ($null -eq $match.PSObject.Properties["deps"] -or $null -eq $match.deps) {
        return @()
    }

    # Forzar array SIEMPRE (aunque sea un solo valor)
    $depsRaw = @($match.deps)

    $deps = @()
    foreach ($d in $depsRaw) {
        if ($null -ne $d) {
            $s = $d.ToString().Trim()
            if ($s.Length -gt 0) { $deps += $s }
        }
    }

    return ,$deps  # <- garantiza array
}
