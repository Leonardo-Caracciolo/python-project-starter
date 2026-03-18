[CmdletBinding()]
param(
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

    [Parameter(Mandatory)]
    [ValidateSet("pip", "uv")]
    [string]$PackageManager,

    [Parameter(Mandatory)]
    [ValidateSet("yes", "no")]
    [string]$CreateVenv,

    [Parameter(Mandatory)]
    [ValidateSet("yes", "no")]
    [string]$InstallDeps,

    [Parameter(Mandatory)]
    [ValidateSet("yes", "no")]
    [string]$AddRuffConfig,

    [Parameter(Mandatory)]
    [ValidateSet("yes", "no")]
    [string]$InstallRuff,

    [Parameter(Mandatory)]
    [ValidateSet("yes", "no")]
    [string]$AddTestsSkeleton,

    [Parameter(Mandatory)]
    [ValidateSet("yes", "no")]
    [string]$InstallTestsDeps,

    [Parameter(Mandatory)]
    [ValidateSet("yes", "no")]
    [string]$AddDocker,

    [Parameter(Mandatory)]
    [ValidateSet("yes", "no")]
    [string]$OpenInVSCode
)

Set-StrictMode -Version Latest

function Write-Info([string]$msg) { Write-Host "[INFO] $msg" }
function Write-Warn([string]$msg) { Write-Host "[WARN] $msg" -ForegroundColor Yellow }
function Write-Err([string]$msg)  { Write-Host "[ERROR] $msg" -ForegroundColor Red }

try {
    $ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
    $LibRoot    = Join-Path $ScriptRoot "lib"
    $ConfigRoot = Join-Path $ScriptRoot "config"

    $pathsModule     = Join-Path $LibRoot "paths.ps1"
    $configModule    = Join-Path $LibRoot "config.ps1"
    $templatesModule = Join-Path $LibRoot "templates.ps1"
    $uvModule        = Join-Path $LibRoot "uv.ps1"
    $venvModule      = Join-Path $LibRoot "venv.ps1"
    $depsModule      = Join-Path $LibRoot "deps.ps1"
    $extrasModule    = Join-Path $LibRoot "extras.ps1"

    foreach ($m in @($pathsModule, $configModule, $templatesModule, $uvModule, $venvModule, $depsModule, $extrasModule)) {
        if (-not (Test-Path -LiteralPath $m)) {
            throw "Required module not found: $m"
        }
        . $m
    }

    $paths = Get-StarterPaths -WorkspaceFolder $WorkspaceFolder

    $projName = $ProjectName.Trim()
    if ([string]::IsNullOrWhiteSpace($projName)) {
        throw "ProjectName cannot be empty."
    }

    $invalidChars = [System.IO.Path]::GetInvalidFileNameChars()
    if ($projName.IndexOfAny($invalidChars) -ge 0) {
        throw "ProjectName contains invalid characters for a folder name."
    }

    $useTpl         = $UseTemplate.Trim().ToLowerInvariant()
    $techKey        = $Tech.Trim().ToLowerInvariant()
    $pm             = $PackageManager.Trim().ToLowerInvariant()
    $createV        = $CreateVenv.Trim().ToLowerInvariant()
    $installD       = $InstallDeps.Trim().ToLowerInvariant()
    $addRuffCfg     = $AddRuffConfig.Trim().ToLowerInvariant()
    $installRuffPkg = $InstallRuff.Trim().ToLowerInvariant()
    $addTestsSkel   = $AddTestsSkeleton.Trim().ToLowerInvariant()
    $installTestsPk = $InstallTestsDeps.Trim().ToLowerInvariant()
    $addDockerFlag  = $AddDocker.Trim().ToLowerInvariant()
    $openVS         = $OpenInVSCode.Trim().ToLowerInvariant()

    if ($pm -eq "uv") {
        if (-not (Test-UvAvailable)) {
            Write-Warn "uv is not available on this machine. Falling back to pip."
            $pm = "pip"
        }
    }

    $configPath = Join-Path $ConfigRoot "technologies.json"
    $cfg = Get-TechnologiesConfig -ConfigPath $configPath
    $templateFolder = Resolve-TechnologyTemplateFolder -TechKey $techKey -ConfigObject $cfg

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

    if ($useTpl -eq "yes") {
        Write-Info "Using template structure for tech '$techKey' (folder '$templateFolder')"
        Copy-ProjectTemplate -TemplatesRoot $paths.TemplatesRoot -TemplateFolder $templateFolder -DestinationProjectPath $destProject
        Write-Info "Template copied successfully."
    }
    else {
        Write-Info "No template selected. Created empty project folder."
    }

    if ($createV -eq "yes") {
        Write-Info "Creating venv (.venv) using '$pm'..."
        $venvPath = New-ProjectVenv -ProjectPath $destProject -PackageManager $pm
        Write-Info "Venv created: $venvPath"
    }
    else {
        Write-Info "Skipping venv creation."
    }

    if ($installD -eq "yes") {
        if (-not (Test-Path -LiteralPath (Join-Path $destProject ".venv"))) {
            throw "InstallDeps=yes requires CreateVenv=yes (or an existing .venv)."
        }

        $packages = Get-PackagesForTechFromConfig -TechKey $techKey -ConfigObject $cfg
        $pkgList = @($packages)

        if ($pkgList.Count -eq 0) {
            Write-Info "No dependencies configured for tech '$techKey'. Skipping install."
        }
        else {
            Write-Info "Installing dependencies for '$techKey' using '$pm': $($pkgList -join ', ')"
            Install-ProjectDependencies -ProjectPath $destProject -PackageManager $pm -Packages $pkgList
            Write-Info "Dependencies installed."
        }
    }
    else {
        Write-Info "Skipping dependency installation."
    }

    if ($addRuffCfg -eq "yes") {
        $commonRoot = Join-Path $paths.ExtrasRoot "common"

        $editorconfigSrc  = Join-Path $commonRoot ".editorconfig"
        $pyprojectBaseSrc = Join-Path $commonRoot "pyproject_base.toml"

        if (-not (Test-Path -LiteralPath $editorconfigSrc))  { throw "Missing extras file: $editorconfigSrc" }
        if (-not (Test-Path -LiteralPath $pyprojectBaseSrc)) { throw "Missing extras file: $pyprojectBaseSrc" }

        Copy-ExtrasFileAs -SourceFile $editorconfigSrc  -DestinationFile (Join-Path $destProject ".editorconfig")
        Copy-ExtrasFileAs -SourceFile $pyprojectBaseSrc -DestinationFile (Join-Path $destProject "pyproject.toml")

        Write-Info "Ruff config added (.editorconfig + pyproject.toml)."
    }
    else {
        Write-Info "Skipping Ruff config."
    }

    if ($installRuffPkg -eq "yes") {
        if (-not (Test-Path -LiteralPath (Join-Path $destProject ".venv"))) {
            throw "InstallRuff=yes requires CreateVenv=yes (or an existing .venv)."
        }

        Write-Info "Installing Ruff using '$pm'..."
        Install-ProjectDependencies -ProjectPath $destProject -PackageManager $pm -Packages @("ruff")
        Write-Info "Ruff installed."
    }
    else {
        Write-Info "Skipping Ruff installation."
    }

    if ($addTestsSkel -eq "yes") {
        Copy-ExtrasFolder -ExtrasRoot $paths.ExtrasRoot -ExtrasSubfolder "tests" -DestinationProjectPath $destProject
        Write-Info "Tests skeleton added (pytest.ini + tests/)."
    }
    else {
        Write-Info "Skipping tests skeleton."
    }

    if ($installTestsPk -eq "yes") {
        if (-not (Test-Path -LiteralPath (Join-Path $destProject ".venv"))) {
            throw "InstallTestsDeps=yes requires CreateVenv=yes (or an existing .venv)."
        }

        Write-Info "Installing pytest + pytest-cov using '$pm'..."
        Install-ProjectDependencies -ProjectPath $destProject -PackageManager $pm -Packages @("pytest", "pytest-cov")
        Write-Info "pytest dependencies installed."
    }
    else {
        Write-Info "Skipping pytest installation."
    }

    # --- Docker opt-in (copy-only) ---
    if ($addDockerFlag -eq "yes") {
        $dockerSupported = @("fastapi", "django", "streamlit")
        if ($dockerSupported -notcontains $techKey) {Q
            Write-Warn "Docker opt-in is available for: fastapi, django, streamlit. Tech '$techKey' is not supported (GUI apps). Skipping Docker files."
        }
        else {
            # copy common docker files
            Copy-ExtrasFolder -ExtrasRoot $paths.ExtrasRoot -ExtrasSubfolder "docker\common" -DestinationProjectPath $destProject
            # copy tech-specific docker files
            Copy-ExtrasFolder -ExtrasRoot $paths.ExtrasRoot -ExtrasSubfolder ("docker\" + $techKey) -DestinationProjectPath $destProject
            Write-Info "Docker files added (opt-in)."
        }
    }
    else {
        Write-Info "Skipping Docker opt-in."
    }

    # --- Paso 4: Open in VS Code (optional) ---
    if ($openVS -eq "yes") {
        Write-Info "Attempting to open project in VS Code..."

        $codeCmd = Get-Command "code" -ErrorAction SilentlyContinue

        if ($null -eq $codeCmd) {
            Write-Warn "VS Code CLI ('code') not found in PATH."
            Write-Warn "To enable it:"
            Write-Warn "1) Open VS Code"
            Write-Warn "2) Press Ctrl+Shift+P"
            Write-Warn "3) Run: Shell Command: Install 'code' command in PATH"
            Write-Warn "4) Restart VS Code / terminal"
        }
        else {
            & $codeCmd.Path "$destProject" -n | Out-Null
            Write-Info "VS Code opened with project: $destProject"
        }
    }
    else {
        Write-Info "Skipping auto-open in VS Code."
    }

    Write-Info "Done. Output: $destProject"
    exit 0
}
catch {
    Write-Err $_.Exception.Message
    exit 1
}
