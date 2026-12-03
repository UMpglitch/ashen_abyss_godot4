param(
    [string]$CommitMsg = ""
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$repoDir = Split-Path -Parent $PSScriptRoot
Set-Location $repoDir

$gitExe = $null
$sysGit = Get-Command git -ErrorAction SilentlyContinue
if ($sysGit) {
    $gitExe = $sysGit.Source
} else {
    $bundled = Get-ChildItem "$env:LOCALAPPDATA\github-copilot-git-*" -Directory -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        ForEach-Object { Join-Path $_.FullName "cmd\git.exe" } |
        Where-Object { Test-Path $_ } |
        Select-Object -First 1
    if ($bundled) { $gitExe = $bundled }
}

if (-not $gitExe) {
    Write-Host "[ERROR] Git executable not found." -ForegroundColor Red
    if ($CommitMsg -eq "") { Read-Host "Press Enter to exit" }
    exit 1
}

Write-Host "========================================================" -ForegroundColor Yellow
Write-Host "  [The Seventh Ember] GitHub Auto Backup" -ForegroundColor Yellow
Write-Host "========================================================" -ForegroundColor Yellow

$statusOut = & $gitExe -C $repoDir status -s
if ($statusOut) {
    $msg = $CommitMsg
    if ([string]::IsNullOrWhiteSpace($msg)) {
        $msg = "Auto save (" + (Get-Date -Format "yyyy-MM-dd HH:mm") + ")"
    }
    & $gitExe -C $repoDir add -A
    & $gitExe -C $repoDir commit -m $msg
} else {
    Write-Host "No new uncommitted files. Syncing local commits to GitHub..." -ForegroundColor Cyan
}

Write-Host "Pushing to GitHub (UMpglitch/ashen_abyss_godot4)..." -ForegroundColor Cyan
& $gitExe -C $repoDir push origin main

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "[SUCCESS] Saved safely to GitHub (UMpglitch/ashen_abyss_godot4)!" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "[WARN] Push failed. Please check GitHub sign-in or network." -ForegroundColor Red
}

if ($CommitMsg -eq "") {
    Write-Host ""
    Read-Host "Press Enter to close"
}
