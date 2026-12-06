@echo off
title Auto Open PC (skip login screen)

:: --- Require Administrator ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Please right-click this file and choose "Run as administrator".
    pause
    exit /b 1
)

set "KEY=HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon"

:: Auto-logon using the current account and a blank password (no prompts)
reg add "%KEY%" /v AutoAdminLogon /t REG_SZ /d 1 /f >nul
reg add "%KEY%" /v DefaultUserName /t REG_SZ /d "%USERNAME%" /f >nul
reg add "%KEY%" /v DefaultDomainName /t REG_SZ /d "%COMPUTERNAME%" /f >nul
reg add "%KEY%" /v DefaultPassword /t REG_SZ /d "" /f >nul

:: Turn off "only allow Windows Hello sign-in" so auto-logon is not blocked
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\PasswordLess\Device" /v DevicePasswordLessBuildVersion /t REG_DWORD /d 0 /f >nul 2>&1

echo.
echo Done. The PC will open directly as %COMPUTERNAME%\%USERNAME% after restart.
echo.
pause