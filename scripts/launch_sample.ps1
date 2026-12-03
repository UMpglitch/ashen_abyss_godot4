$ErrorActionPreference = "Stop"
$projDir = Split-Path -Parent $PSScriptRoot
$candidates = @(
    "$env:USERPROFILE\Desktop\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe",
    "$env:USERPROFILE\Desktop\Godot_v4.7.2-stable_win64.exe",
    "C:\Program Files\Godot\Godot_v4.7.2-stable_win64.exe"
)
$godotExe = $null
foreach ($c in $candidates) {
    if (Test-Path $c) {
        $godotExe = $c
        break
    }
}
if (-not $godotExe) {
    $cmd = Get-Command godot -ErrorAction SilentlyContinue
    if ($cmd) { $godotExe = $cmd.Source }
}
if (-not $godotExe) {
    Write-Host "[ERROR] Godot 4.7.2 실행 파일을 찾지 못했습니다." -ForegroundColor Red
    Write-Host "Godot 에디터에서 직접 프로젝트를 열고 F5를 눌러 실행해 주세요."
    Read-Host "엔터를 눌러 닫기"
    exit 1
}
Write-Host "========================================================" -ForegroundColor Yellow
Write-Host "  [일곱 번째 불씨] TOP 13 액션 샘플 버전 실행" -ForegroundColor Yellow
Write-Host "========================================================" -ForegroundColor Yellow
Write-Host "타이틀에서 [TOP 13 액션 샘플 체험]을 누르면 즉시 전투/오의/미궁을 테스트할 수 있습니다!" -ForegroundColor Cyan
Start-Process -FilePath $godotExe -ArgumentList @("--path", $projDir)
