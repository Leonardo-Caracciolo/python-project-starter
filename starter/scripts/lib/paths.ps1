Set-StrictMode -Version Latest

function Get-StarterPaths {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$WorkspaceFolder
    )

    $ws = (Resolve-Path -LiteralPath $WorkspaceFolder).Path
    $repoRoot = (Resolve-Path -LiteralPath (Join-Path $ws "..")).Path

    $projectsRoot  = Join-Path $repoRoot "projects"
    $templatesRoot = Join-Path $repoRoot "templates\python_project_structures"
    $extrasRoot    = Join-Path $repoRoot "templates_extras"

    [pscustomobject]@{
        WorkspaceRoot = $ws
        RepoRoot      = $repoRoot
        ProjectsRoot  = $projectsRoot
        TemplatesRoot = $templatesRoot
        ExtrasRoot    = $extrasRoot
    }
}
