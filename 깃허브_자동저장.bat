@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
cd /d "%~dp0"

set "GIT_EXE="
where git >nul 2>nul && set "GIT_EXE=git"
if "%GIT_EXE%"=="" (
    for /d %%D in ("%LOCALAPPDATA%\github-copilot-git-*") do (
        if exist "%%D\cmd\git.exe" set "GIT_EXE=%%D\cmd\git.exe"
    )
)
if "%GIT_EXE%"=="" (
    echo [오류] Git 실행파일을 찾지 못했습니다.
    pause
    exit /b 1
)

echo ========================================================
echo   《 일곱 번째 불씨 》 GitHub 자동 백업 시작
echo ========================================================
"%GIT_EXE%" status -s > "%TEMP%\tse_git_status.tmp"
for %%A in ("%TEMP%\tse_git_status.tmp") do set "SZ=%%~zA"
del "%TEMP%\tse_git_status.tmp" >nul 2>nul

if not "%SZ%"=="0" (
    set "MSG=%~1"
    if "!MSG!"=="" (
        for /f "tokens=1-3 delims=-/ " %%a in ("%DATE%") do set "D=%%a-%%b-%%c"
        set "T=%TIME:~0,5%"
        set "T=!T: =0!"
        set "MSG=자동 저장 (!D! !T!)"
    )
    "%GIT_EXE%" add -A
    "%GIT_EXE%" commit -m "!MSG!"
) else (
    echo 새 변경 파일은 없으며, 미전송 커밋을 GitHub로 동기화합니다...
)

"%GIT_EXE%" push origin main

if errorlevel 1 (
    echo.
    echo [경고] 푸시에 실패했습니다. 인터넷 연결 또는 GitHub 로그인을 확인하세요.
) else (
    echo.
    echo [완료] GitHub(UMpglitch/ashen_abyss_godot4)에 안전하게 저장되었습니다!
)
if "%~1"=="" pause
