param(
    [switch]$py,
    [switch]$mcm
)

Write-Host "[init.ps1] script started, py=$py, mcm=$mcm"

$logDir = Join-Path $PSScriptRoot "log"
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }
$logFile = Join-Path $logDir ("init_{0}.log" -f (Get-Date -Format "yyyyMMdd_HHmmss"))

function Write-Log {
    param([string]$Message)
    $ts = "[{0}] {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Message
    Write-Host $ts
    Add-Content -Path $logFile -Value $ts
}

if ($py) {
    Write-Log "=== init --py start ==="

    Write-Log "Running: git init"
    git init 2>&1 | ForEach-Object { Write-Log $_ }

    Write-Log "Running: uv init"
    uv init 2>&1 | ForEach-Object { Write-Log $_ }

    Write-Log "Running: uv venv"
    uv venv 2>&1 | ForEach-Object { Write-Log $_ }

    Write-Log "=== init --py done ==="

    Write-Host ""
    Write-Host "Run this to activate the venv:" -ForegroundColor Cyan
    Write-Host "  .\.venv\Scripts\Activate.ps1" -ForegroundColor Yellow
}

if ($mcm) {
    Write-Log "=== init -mcm start ==="

    $dirs = @("data", "img", "md", "ref", "toolboxes", "支撑材料", "diary")
    foreach ($d in $dirs) {
        Write-Log "Creating directory: $d"
        New-Item -ItemType Directory -Path $d -Force | Out-Null
        Write-Log "  created $d"
    }

    Write-Log "Running: git init"
    git init 2>&1 | ForEach-Object { Write-Log $_ }

    Write-Log "Creating .gitignore"
    New-Item -ItemType File -Path ".gitignore" -Force | Out-Null
    Write-Log "  created .gitignore (empty)"

    $src = Join-Path $PSScriptRoot "GOODLUCK.md"
    Write-Log "Copying GOODLUCK.md"
    Copy-Item -Path $src -Destination "." -Force
    Write-Log "  copied GOODLUCK.md"

    Write-Log "=== init -mcm done ==="

    Write-Host ""
    Write-Host "GOODLUCK.md copied. Rendering with glow..." -ForegroundColor Cyan
    glow GOODLUCK.md
}
