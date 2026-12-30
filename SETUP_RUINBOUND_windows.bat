@echo off
PowerShell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup_ruinbound.ps1" %*
if errorlevel 1 (
    echo.
    echo Ruinbound setup did not complete successfully.
    pause
    exit /b 1
)
pause
