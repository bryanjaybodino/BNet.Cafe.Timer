@echo off
setlocal

set "TASK_NAME=BNetKiosk"

:: Check for admin rights once; if missing, elevate once and exit this instance
fltmc >nul 2>&1 || (
    echo Requesting administrator rights once...
    powershell -NoProfile -Command "Start-Process -FilePath cmd.exe -ArgumentList '/c \"\"%~f0\"\"' -Verb RunAs" >nul 2>&1
    exit /b
)

echo Removing scheduled task "%TASK_NAME%"...
schtasks /delete /tn "%TASK_NAME%" /f >nul 2>&1
if errorlevel 1 (
    echo Task "%TASK_NAME%" was not found or already removed.
) else (
    echo Task "%TASK_NAME%" deleted successfully.
)

echo Stopping BNetBrowser and kiosk helper processes...
taskkill /F /IM BNetBrowser.exe /T >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-CimInstance Win32_Process -Filter \"Name LIKE 'powershell%'\" | Where-Object { $_.CommandLine -match 'kiosk-mode\.ps1|/fromtask' } | Invoke-CimMethod -MethodName Terminate" >nul 2>&1

set "SHELL_KEY=HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon"
for /f "tokens=2*" %%A in ('reg query "%SHELL_KEY%" /v Shell 2^>nul ^| findstr /i "Shell"') do set "CURR_SHELL=%%B"

if defined CURR_SHELL (
    if /i not "%CURR_SHELL%"=="explorer.exe" (
        echo Restoring default Windows Shell to explorer.exe...
        reg add "%SHELL_KEY%" /v Shell /t REG_SZ /d "explorer.exe" /f >nul 2>&1
    )
)

tasklist /FI "IMAGENAME eq explorer.exe" 2>nul | find /I "explorer.exe" >nul
if errorlevel 1 (
    start "" explorer.exe
)

echo.
echo Finished.
pause
exit /b