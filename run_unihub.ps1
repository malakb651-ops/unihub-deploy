param(
    [switch]$UniMind,
    [switch]$Demo
)

$ErrorActionPreference = "Stop"

$repoRoot = $PSScriptRoot
$kioskPath = Join-Path $repoRoot "apps\kiosk"
$definesPath = Join-Path $kioskPath "dart_defines.json"
$examplePath = Join-Path $kioskPath "dart_defines.example.json"

$flutterPath = "C:\src\flutter\bin\flutter.bat"
if (-not (Test-Path $flutterPath)) {
    $flutterCommand = Get-Command flutter -ErrorAction SilentlyContinue
    if ($null -eq $flutterCommand) {
        throw "Flutter was not found. Install Flutter or add it to PATH."
    }
    $flutterPath = $flutterCommand.Source
}

if (-not $Demo -and -not (Test-Path $definesPath)) {
    Copy-Item $examplePath $definesPath
    Write-Host "Created dart_defines.json. Configure the backend URL and team access token."
    Start-Process notepad.exe -ArgumentList "`"$definesPath`""
    return
}

$flutterArgs = @("run", "-d", "windows")

if ($UniMind) {
    $flutterArgs += "--dart-define=UNIMIND_ONLY=true"
}

if (Test-Path $definesPath) {
    try {
        $config = Get-Content $definesPath -Raw | ConvertFrom-Json
    }
    catch {
        throw "dart_defines.json is invalid JSON."
    }

    foreach ($legacyKey in @("STT_API_KEY", "CHAT_API_KEY")) {
        if ($null -ne $config.PSObject.Properties[$legacyKey]) {
            $config.PSObject.Properties.Remove($legacyKey)
        }
    }

    $backendUrl = [string]$config.UNIHUB_BACKEND_URL
    $accessToken = [string]$config.UNIHUB_ACCESS_TOKEN

    if (-not $Demo) {
        if ([string]::IsNullOrWhiteSpace($backendUrl)) {
            throw "UNIHUB_BACKEND_URL is missing."
        }

        if ([string]::IsNullOrWhiteSpace($accessToken)) {
            throw "UNIHUB_ACCESS_TOKEN is missing."
        }
    }

    $config | ConvertTo-Json -Depth 10 |
        Set-Content $definesPath -Encoding utf8

    $flutterArgs += "--dart-define-from-file=dart_defines.json"
}

if ($Demo) {
    $flutterArgs += "--dart-define=DEMO_MODE=true"
}

if ($UniMind) {
    Write-Host "Starting UniMind AI directly..." -ForegroundColor Green
}
else {
    Write-Host "Starting the full UniHub Kiosk..." -ForegroundColor Green
}

Push-Location $kioskPath
try {
    & $flutterPath @flutterArgs
    if ($LASTEXITCODE -ne 0) {
        throw "Flutter exited with code $LASTEXITCODE."
    }
}
finally {
    Pop-Location
}