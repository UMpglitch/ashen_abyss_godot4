@echo off
chcp 65001 >nul
echo ========================================================
echo   [일곱 번째 불씨] 보스전 전용 샘플 (HARDCORE BOSS RUSH)
echo ========================================================
set "GODOT_EXE=C:\Users\박의민\Desktop\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT_EXE%" (
    set "GODOT_EXE=C:\Users\박의민\Desktop\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe"
)
start "" "%GODOT_EXE%" --path "%~dp0" "res://scenes/boss_rush_sample.tscn"
