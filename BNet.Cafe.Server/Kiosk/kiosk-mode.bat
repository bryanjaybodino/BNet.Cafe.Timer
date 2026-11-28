@echo off
setlocal EnableDelayedExpansion

:: ============================================================
:: CONFIG - the only lines you need to edit
:: ============================================================
set "URL=http://localhost:2000/BNet.Cafe.Server/BNetVendoMachine.aspx"


:: ---- COM port over plain HTTP ----
:: Browsers treat http://127.0.0.1 as a SECURE origin, so COM port (Web Serial) works there.
:: 1 = forward 127.0.0.1:LOCAL_PORT -> the server in URL above, and open the kiosk on 127.0.0.1
:: 0 = open URL directly (only the secure-origin flag is used)
:: The IP, port and path are read from URL automatically - change them ONLY in URL.
set "USE_PORTPROXY=1"

:: Local port used on this PC for the forward (leave blank = same port as the server in URL).
:: Only set this if that port is already used on this PC.
set "LOCAL_PORT="

:: WebSocket port used by the web app (RemoteMessaging.js connects to <same host>:2050).
:: Because the page is opened on 127.0.0.1, the WebSocket also goes to 127.0.0.1:2050,
:: so this port is forwarded to the server too. Leave blank to skip.
set "WS_PORT=2050"

:: Optional explicit folder for BNetBrowser.exe (leave blank to auto-detect)
set "BROWSER_DIR="

:: Set to 1 to use kiosk-loader.html (if present next to this .bat), 0 for direct URL
set "USE_LOADER=0"

:: Force-close every other application before the kiosk starts (1 = yes, 0 = no)
set "CLOSE_APPS=1"

:: Process names (no .exe, comma separated, no spaces) that must NEVER be closed.
set "PROTECT_APPS=explorer,cmd,conhost,WindowsTerminal,powershell,pwsh,iisexpress,w3wp,dotnet,BNet.Cafe.Server,BNetBrowser,msedgewebview2"

:: ============================================================
:: Paths & Task Setup
:: ============================================================
set "TASK_NAME=BNetKiosk"
set "SCRIPT_DIR=%~dp0"
if "%SCRIPT_DIR:~-1%"=="\" set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
set "LOG_FILE=%SCRIPT_DIR%\kiosk-launch.log"
set "RUNNER_BAT=%SCRIPT_DIR%\run-bnetkiosk.cmd"

if /i "%~1"=="/maint" goto MAINT
if /i "%~1"=="/fromtask" goto TASK_DONE

:: Elevate to Administrator if needed
net session >nul 2>&1
if errorlevel 1 (
    echo Requesting administrator rights...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:: Write a dedicated runner script so Task Scheduler /tr needs zero nested quotes
(
    echo @echo off
    echo cd /d "%SCRIPT_DIR%"
    echo call "%~f0" /fromtask
) > "%RUNNER_BAT%"

echo Creating scheduled task "%TASK_NAME%"...
schtasks /create /tn "%TASK_NAME%" /tr "\"%RUNNER_BAT%\"" /sc onlogon /rl highest /f
if errorlevel 1 (
    echo [ERROR] schtasks /create failed.
    pause
    exit /b 1
)

tasklist /fi "imagename eq BNetBrowser.exe" 2>nul | find /i "BNetBrowser.exe" >nul
if not errorlevel 1 (
    echo BNetBrowser is already running. Nothing to do.
    exit /b
)

echo Running scheduled task "%TASK_NAME%"...
schtasks /run /tn "%TASK_NAME%"
if errorlevel 1 (
    echo [ERROR] schtasks /run failed. Running directly...
    goto TASK_DONE
)

timeout /t 2 /nobreak >nul
schtasks /query /tn "%TASK_NAME%" /fo LIST /v | findstr /i "Status Last Run Result"
exit /b

:TASK_DONE
cd /d "%SCRIPT_DIR%"

:: Already running? Do nothing (prevents duplicate kiosk windows)
tasklist /fi "imagename eq BNetBrowser.exe" 2>nul | find /i "BNetBrowser.exe" >nul
if not errorlevel 1 (
    echo [%DATE% %TIME%] BNetBrowser already running - skipping launch. >> "%LOG_FILE%"
    exit /b
)
echo [%DATE% %TIME%] TASK_DONE started in "%SCRIPT_DIR%" > "%LOG_FILE%"

:: ============================================================
:: Port forward 127.0.0.1:LOCAL_PORT (+ WS_PORT) -> REMOTE_HOST
:: ============================================================
set "REMOTE_URL=%URL%"
set "_U=%URL:http://=%"
for /f "tokens=1* delims=/" %%A in ("!_U!") do (
    set "_HP=%%A"
    set "URL_PATH=/%%B"
)
set "REMOTE_PORT=80"
for /f "tokens=1,2 delims=:" %%A in ("!_HP!") do (
    set "REMOTE_HOST=%%A"
    if not "%%B"=="" set "REMOTE_PORT=%%B"
)
if not defined LOCAL_PORT set "LOCAL_PORT=!REMOTE_PORT!"
set "SECURE_ORIGINS=http://!REMOTE_HOST!:!REMOTE_PORT!,http://127.0.0.1:!LOCAL_PORT!,http://localhost:!LOCAL_PORT!"
echo Parsed host=!REMOTE_HOST! port=!REMOTE_PORT! path=!URL_PATH! >> "%LOG_FILE%"

if "%USE_PORTPROXY%"=="1" (
    sc config iphlpsvc start= auto >nul 2>&1
    net start iphlpsvc >nul 2>&1
    netsh interface portproxy delete v4tov4 listenaddress=127.0.0.1 listenport=!LOCAL_PORT! >nul 2>&1
    netsh interface portproxy add v4tov4 listenaddress=127.0.0.1 listenport=!LOCAL_PORT! connectaddress=!REMOTE_HOST! connectport=!REMOTE_PORT! >> "%LOG_FILE%" 2>&1
    if defined WS_PORT (
        netsh interface portproxy delete v4tov4 listenaddress=127.0.0.1 listenport=!WS_PORT! >nul 2>&1
        netsh interface portproxy add v4tov4 listenaddress=127.0.0.1 listenport=!WS_PORT! connectaddress=!REMOTE_HOST! connectport=!WS_PORT! >> "%LOG_FILE%" 2>&1
    )
    netsh interface portproxy show v4tov4 >> "%LOG_FILE%" 2>&1
    set "URL=http://127.0.0.1:!LOCAL_PORT!!URL_PATH!"
)
echo Target URL: !URL! >> "%LOG_FILE%"

:: ============================================================
:: Close existing browsers
:: ============================================================
echo Closing existing browser background tasks... >> "%LOG_FILE%"
taskkill /F /IM chrome.exe /T >nul 2>&1
taskkill /F /IM msedge.exe /T >nul 2>&1
taskkill /F /IM brave.exe /T >nul 2>&1
taskkill /F /IM vivaldi.exe /T >nul 2>&1
taskkill /F /IM firefox.exe /T >nul 2>&1

:: ============================================================
:: Force-close other visible applications
:: ============================================================
if "%CLOSE_APPS%"=="1" (
    echo Force closing other applications... >> "%LOG_FILE%"
    powershell -NoProfile -ExecutionPolicy Bypass -Command "try { (New-Object -ComObject Shell.Application).Windows() | ForEach-Object { $_.Quit() } } catch {}" >nul 2>&1
    powershell -NoProfile -ExecutionPolicy Bypass -Command "$keep = $env:PROTECT_APPS -split ','; Get-Process | Where-Object { $_.MainWindowHandle -ne 0 -and $keep -notcontains $_.ProcessName -and $_.Id -ne $PID } | Stop-Process -Force -ErrorAction SilentlyContinue" >nul 2>&1
    taskkill /F /IM ApplicationFrameHost.exe >nul 2>&1
)

:: Stale WebView2 processes keep their OLD startup flags, so end them
:: (BNetBrowser is not running at this point - checked above)
taskkill /F /IM msedgewebview2.exe /T >nul 2>&1

timeout /t 1 /nobreak >nul

:: ============================================================
:: Dynamically find BNetBrowser.exe
:: ============================================================
set "APP="

if defined BROWSER_DIR (
    set "CLEAN_BDIR=%BROWSER_DIR%"
    if "!CLEAN_BDIR:~-1!"=="\" set "CLEAN_BDIR=!CLEAN_BDIR:~0,-1!"
    if exist "!CLEAN_BDIR!\BNetBrowser.exe" set "APP=!CLEAN_BDIR!\BNetBrowser.exe"
)

if not defined APP if exist "%SCRIPT_DIR%\BNetBrowser.exe" set "APP=%SCRIPT_DIR%\BNetBrowser.exe"
if not defined APP if exist "%SCRIPT_DIR%\BNetBrowser\BNetBrowser.exe" set "APP=%SCRIPT_DIR%\BNetBrowser\BNetBrowser.exe"
if not defined APP if exist "%SCRIPT_DIR%\Browser\BNetBrowser.exe" set "APP=%SCRIPT_DIR%\Browser\BNetBrowser.exe"
if not defined APP if exist "%SCRIPT_DIR%\bin\BNetBrowser.exe" set "APP=%SCRIPT_DIR%\bin\BNetBrowser.exe"
if not defined APP if exist "%SCRIPT_DIR%\..\BNetBrowser\BNetBrowser.exe" set "APP=%SCRIPT_DIR%\..\BNetBrowser\BNetBrowser.exe"
if not defined APP if exist "%SCRIPT_DIR%\..\BNetBrowser.exe" set "APP=%SCRIPT_DIR%\..\BNetBrowser.exe"
if not defined APP if exist "%CD%\BNetBrowser.exe" set "APP=%CD%\BNetBrowser.exe"

if not defined APP (
    for /f "delims=" %%P in ('where BNetBrowser.exe 2^>nul') do (
        if not defined APP set "APP=%%P"
    )
)

if not defined APP if exist "C:\Kiosk\BNetBrowser.exe" set "APP=C:\Kiosk\BNetBrowser.exe"

if not defined APP (
    echo [ERROR] BNetBrowser.exe not found. Checked "%SCRIPT_DIR%" and common subfolders/parent. >> "%LOG_FILE%"
    echo BNetBrowser.exe not found. Check "%LOG_FILE%".
    pause
    exit /b 1
)

for %%F in ("!APP!") do set "APP_DIR=%%~dpF"
if "%APP_DIR:~-1%"=="\" set "APP_DIR=%APP_DIR:~0,-1%"
echo Found BNetBrowser at "!APP!" >> "%LOG_FILE%"

:: ============================================================
:: Determine target URL / loader
:: ============================================================
set "LAUNCH_TARGET=%URL%"
if "%USE_LOADER%"=="1" if exist "%SCRIPT_DIR%\kiosk-loader.html" (
    for %%L in ("%SCRIPT_DIR%\kiosk-loader.html") do set "LOADER_URI=file:///%%~fL"
    set "LOADER_URI=!LOADER_URI:\=/!"
    set "LOADER_URI=!LOADER_URI: =%%20!"
    set "LAUNCH_TARGET=!LOADER_URI!#%URL%"
)

:: ============================================================
:: Start helper + browser
:: ============================================================
:RUN
:: Make the web page a "secure context" so navigator.serial (COM port) works on http://
set "WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS=--unsafely-treat-insecure-origin-as-secure=!SECURE_ORIGINS!"
echo WebView2 args: !WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS! >> "%LOG_FILE%"

if exist "%SCRIPT_DIR%\kiosk-mode.ps1" (
    echo Starting kiosk-mode.ps1 helper... >> "%LOG_FILE%"
    start "" /min powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_DIR%\kiosk-mode.ps1"
)

echo Launching "!APP!" with target "!LAUNCH_TARGET!" >> "%LOG_FILE%"
start "" /d "!APP_DIR!" /wait "!APP!" --kiosk "!LAUNCH_TARGET!"

echo Browser exited. Exiting script. >> "%LOG_FILE%"
exit /b

:: ============================================================
:: Maintenance mode
:: ============================================================
:MAINT
cls
echo MAINTENANCE MODE - Windows Explorer started.
echo Press any key (or close this window) to sign out.
start "" explorer.exe
pause >nul
exit /b