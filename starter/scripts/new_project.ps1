# starter/scripts/new_project.ps1
# Set-StrictMode -Version Latest

[CmdletBinding()]
param(
    # VS Code workspace folder (you are opening "starter/" folder in VS Code)
    [Parameter(Mandatory)]
    [string]$WorkspaceFolder,

    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$ProjectName,

    [Parameter(Mandatory)]
    [ValidateSet("yes", "no")]
    [string]$UseTemplate,

    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$Tech,

    # NEW
    [Parameter(Mandatory)]
    [ValidateSet("pip", "uv")]
    [string]$PackageManager,

    # NEW
    [Parameter(Mandatory)]
    [ValidateSet("yes", "no")]
    [string]$CreateVenv,

    # NEW
    [Parameter(Mandatory)]
    [ValidateSet("yes", "no")]
    [string]$InstallDeps
)
Set-StrictMode -Version Latest

function Write-Info([string]$msg) { Write-Host "[INFO] $msg" }
function Write-Warn([string]$msg) { Write-Host "[WARN] $msg" -ForegroundColor Yellow }
function Write-Err([string]$msg)  { Write-Host "[ERROR] $msg" -ForegroundColor Red }

try {
    # ----- Resolve script root and import libs -----
    $ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
    $LibRoot = Join-Path $ScriptRoot "lib"
    $ConfigRoot = Join-Path $ScriptRoot "config"

    $pathsModule     = Join-Path $LibRoot "paths.ps1"
    $configModule    = Join-Path $LibRoot "config.ps1"
    $templatesModule = Join-Path $LibRoot "templates.ps1"
    $uvModule        = Join-Path $LibRoot "uv.ps1"
    $venvModule      = Join-Path $LibRoot "venv.ps1"
    $depsModule      = Join-Path $LibRoot "deps.ps1"

    foreach ($m in @($pathsModule, $configModule, $templatesModule, $uvModule, $venvModule, $depsModule)) {
        if (-not (Test-Path -LiteralPath $m)) {
            throw "Required module not found: $m"
        }
        . $m
    }

    # ----- Resolve absolute paths (no hardcode) -----
    $paths = Get-StarterPaths -WorkspaceFolder $WorkspaceFolder

    # ----- Validate and normalize inputs -----
    $projName = $ProjectName.Trim()
    if ([string]::IsNullOrWhiteSpace($projName)) {
        throw "ProjectName cannot be empty."
    }

    # Basic Windows-invalid name check
    $invalidChars = [System.IO.Path]::GetInvalidFileNameChars()
    if ($projName.IndexOfAny($invalidChars) -ge 0) {
        throw "ProjectName contains invalid characters for a folder name."
    }

    $useTpl = $UseTemplate.Trim().ToLowerInvariant()
    $techKey = $Tech.Trim().ToLowerInvariant()

    $pm = $PackageManager.Trim().ToLowerInvariant()
    $createV = $CreateVenv.Trim().ToLowerInvariant()
    $installD = $InstallDeps.Trim().ToLowerInvariant()

    # ----- If uv requested, ensure availability; otherwise fallback to pip -----
    if ($pm -eq "uv") {
        if (-not (Test-UvAvailable)) {
            Write-Warn "uv is not available on this machine. Falling back to pip."
            $pm = "pip"
        }
    }

    # ----- Load config and resolve template folder -----
    $configPath = Join-Path $ConfigRoot "technologies.json"
    $cfg = Get-TechnologiesConfig -ConfigPath $configPath
    $templateFolder = Resolve-TechnologyTemplateFolder -TechKey $techKey -ConfigObject $cfg

    # ----- Build destination path -----
    if (-not (Test-Path -LiteralPath $paths.ProjectsRoot)) {
        New-Item -ItemType Directory -Path $paths.ProjectsRoot -Force | Out-Null
        Write-Info "Created projects folder: $($paths.ProjectsRoot)"
    }

    $destProject = Join-Path -Path $paths.ProjectsRoot -ChildPath $projName

    if (Test-Path -LiteralPath $destProject) {
        throw "Destination project folder already exists: $destProject"
    }

    New-Item -ItemType Directory -Path $destProject -Force | Out-Null
    Write-Info "Project folder created: $destProject"

    # ----- Copy template if requested -----
    if ($useTpl -eq "yes") {
        Write-Info "Using template structure for tech '$techKey' (folder '$templateFolder')"
        Copy-ProjectTemplate -TemplatesRoot $paths.TemplatesRoot -TemplateFolder $templateFolder -DestinationProjectPath $destProject
        Write-Info "Template copied successfully."
    }
    else {
        Write-Info "No template selected. Created empty project folder."
    }

    # ----- Create venv (optional) -----
    if ($createV -eq "yes") {
        Write-Info "Creating venv (.venv) using '$pm'..."
        $venvPath = New-ProjectVenv -ProjectPath $destProject -PackageManager $pm
        Write-Info "Venv created: $venvPath"
    }
    else {
        Write-Info "Skipping venv creation."
    }

    # ----- Install deps (optional) -----
    if ($installD -eq "yes") {
        # requires venv
        if (-not (Test-Path -LiteralPath (Join-Path $destProject ".venv"))) {
            throw "InstallDeps=yes requires CreateVenv=yes (or an existing .venv)."
        }

        $packages = Get-PackagesForTechFromConfig -TechKey $techKey -ConfigObject $cfg

        if ($packages.Count -eq 0) {
            Write-Info "No dependencies configured for tech '$techKey'. Skipping install."
        }
        else {
            Write-Info "Installing dependencies for '$techKey' using '$pm': $($packages -join ', ')"
            Install-ProjectDependencies -ProjectPath $destProject -PackageManager $pm -Packages $packages
            Write-Info "Dependencies installed."
        }
    }
    else {
        Write-Info "Skipping dependency installation."
    }

    Write-Info "Done. Output: $destProject"
    exit 0
}
catch {
    Write-Err $_.Exception.Message
    exit 1
}
