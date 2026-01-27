# starter/scripts/lib/config.ps1
# Reads technologies config and resolves the template folder for a given technology key.

Set-StrictMode -Version Latest

function Get-TechnologiesConfig {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$ConfigPath
    )

    if (-not (Test-Path -LiteralPath $ConfigPath)) {
        throw "Config file not found: $ConfigPath"
    }

    try {
        $raw = Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8
        $json = $raw | ConvertFrom-Json
    }
    catch {
        throw "Failed to read/parse technologies config JSON at '$ConfigPath'. Error: $($_.Exception.Message)"
    }

    if ($null -eq $json.technologies -or $json.technologies.Count -eq 0) {
        throw "Invalid config format: 'technologies' array is missing or empty in '$ConfigPath'."
    }

    return $json
}

function Resolve-TechnologyTemplateFolder {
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

    if (-not $match.templateFolder) {
        throw "Invalid config entry for '$TechKey': missing 'templateFolder'."
    }

    return $match.templateFolder.ToString()
}

# Export-ModuleMember -Function Get-TechnologiesConfig, Resolve-TechnologyTemplateFolder
