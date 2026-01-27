# starter/scripts/lib/paths.ps1
# Centralized path resolution for the starter.
# Assumes VS Code opens the "starter/" folder as workspaceFolder.

Set-StrictMode -Version Latest

function Get-StarterPaths {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$WorkspaceFolder
    )

    # Normalize workspace folder
    $ws = (Resolve-Path -LiteralPath $WorkspaceFolder).Path

    # Repo root is parent of "starter/"
    $repoRoot = (Resolve-Path -LiteralPath (Join-Path $ws "..")).Path

    # Standard roots
    $projectsRoot  = Join-Path $repoRoot "projects"
    $templatesRoot = Join-Path $repoRoot "templates\python_project_structures"
    $extrasRoot    = Join-Path $repoRoot "templates_extras"  # future optional layers

    # Return a simple object with all paths
    return [pscustomobject]@{
        WorkspaceRoot = $ws
        RepoRoot      = $repoRoot
        ProjectsRoot  = $projectsRoot
        TemplatesRoot = $templatesRoot
        ExtrasRoot    = $extrasRoot
    }
}

Export-ModuleMember -Function Get-StarterPaths
