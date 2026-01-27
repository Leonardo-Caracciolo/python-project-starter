# starter/scripts/lib/venv.ps1
Set-StrictMode -Version Latest

function Get-PythonCommand {
    [CmdletBinding()]
    param()

    # Prefer Python Launcher on Windows
    $py = Get-Command py -ErrorAction SilentlyContinue
    if ($null -ne $py) { return "py" }

    $python = Get-Command python -ErrorAction SilentlyContinue
    if ($null -ne $python) { return "python" }

    throw "Python not found. Install Python or ensure 'py'/'python' is available in PATH."
}

function New-ProjectVenv {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath,

        [Parameter(Mandatory)]
        [ValidateSet("pip", "uv")]
        [string]$PackageManager
    )

    $venvPath = Join-Path $ProjectPath ".venv"

    if (Test-Path -LiteralPath $venvPath) {
        throw "Venv already exists: $venvPath"
    }

    if ($PackageManager -eq "uv") {
        # uv venv .venv
        Push-Location $ProjectPath
        try {
            & uv venv ".venv" | Out-Host
        }
        finally {
            Pop-Location
        }
        return $venvPath
    }

    # pip => python -m venv .venv
    $pycmd = Get-PythonCommand
    Push-Location $ProjectPath
    try {
        & $pycmd -m venv ".venv" | Out-Host
    }
    finally {
        Pop-Location
    }

    return $venvPath
}

function Get-VenvPythonPath {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    $py = Join-Path $ProjectPath ".venv\Scripts\python.exe"
    if (-not (Test-Path -LiteralPath $py)) {
        throw "Venv python not found. Expected: $py"
    }
    return $py
}

Export-ModuleMember -Function Get-PythonCommand, New-ProjectVenv, Get-VenvPythonPath
