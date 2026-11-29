param(
    [switch]$Demo
)

$ErrorActionPreference = "Stop"

$runner = Join-Path $PSScriptRoot "run_unihub.ps1"

if ($Demo) {
    & $runner -UniMind -Demo
}
else {
    & $runner -UniMind
}
