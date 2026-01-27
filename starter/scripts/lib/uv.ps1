Set-StrictMode -Version Latest

function Test-UvAvailable {
    [CmdletBinding()]
    param()

    $cmd = Get-Command uv -ErrorAction SilentlyContinue
    return ($null -ne $cmd)
}
