@echo off
setlocal EnableDelayedExpansion

:: ============================================================
:: CHANGED: URL moved here (top of file) so the elevated "regonly"
:: run can build the Web Serial policy from it. Edit the URL HERE.
:: ============================================================
set "URL=http://localhost:2000/BNet.Cafe.Server/BNetVendoMachine.aspx"

:: CHANGED: origin (scheme://host:port) taken from URL for the serial policy.
set "ORIGIN="
for /f "tokens=1,2 delims=/" %%a in ("%URL%") do set "ORIGIN=%%a//%%b"

:: CHANGED: USB vendor IDs (decimal) allowed to auto-connect over Web Serial (no picker):
::   9025  = 0x2341 Arduino            10755 = 0x2A03 Arduino.org
::   11914 = 0x2E8A Raspberry Pi Pico  6987  = 0x1B4F SparkFun (Pro Micro)
::   6790  = 0x1A86 CH340/CH9102       4292  = 0x10C4 CP210x (ESP32/ESP8266)
::   1027  = 0x0403 FTDI               12346 = 0x303A Espressif native USB
::   1659  = 0x067B Prolific PL2303
set "SERIAL_JSON={\"devices\":[{\"vendor_id\":9025},{\"vendor_id\":10755},{\"vendor_id\":11914},{\"vendor_id\":6987},{\"vendor_id\":6790},{\"vendor_id\":4292},{\"vendor_id\":1027},{\"vendor_id\":12346},{\"vendor_id\":1659}],\"urls\":[\"!ORIGIN!\"]}"

:: CHANGED: the elevated policy run goes straight to APPLY_POLICY
:: (so it does not re-check / re-create the scheduled task).
if /i "%~1"=="regonly" goto APPLY_POLICY

set "TASK_NAME=BNetKiosk"
set "FROM_TASK=0"
if /i "%~1"=="/fromtask" set "FROM_TASK=1"

:: ============================================================
:: One-time: create scheduled task "BNetKiosk" with HIGHEST
:: privileges if it does not already exist.
:: ============================================================
if /i "%~1"=="maketask" goto CREATE_TASK

if "%FROM_TASK%"=="0" (
    schtasks /query /tn "%TASK_NAME%" >nul 2>&1
    if errorlevel 1 (
        echo Scheduled task "%TASK_NAME%" not found. Creating with highest privileges...
        powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -ArgumentList 'maketask' -Verb RunAs -Wait" >nul 2>&1
    ) else (
        echo Scheduled task "%TASK_NAME%" already exists. Skipping creation.
    )
)
goto TASK_DONE

:CREATE_TASK
schtasks /query /tn "%TASK_NAME%" >nul 2>&1
if not errorlevel 1 (
    echo Scheduled task "%TASK_NAME%" already exists.
    exit /b 0
)

set "RUN_USER=%USERNAME%"
if defined USERDOMAIN if not "%USERDOMAIN%"=="" set "RUN_USER=%USERDOMAIN%\%USERNAME%"

schtasks /create /tn "%TASK_NAME%" /sc ONLOGON /rl HIGHEST /ru "%RUN_USER%" /tr "\"%~f0\" /fromtask" /f
if errorlevel 1 (
    echo WARNING: Failed to create scheduled task "%TASK_NAME%".
    timeout /t 5 /nobreak >nul
)
exit /b

:TASK_DONE

:: ============================================================
:: One-time: disable edge-swipe (Task View) and Widgets/News,
:: and grant Web Serial access to the boards.
:: Asks for administrator ONLY if the policies are missing.
:: ============================================================
if /i "%~1"=="regonly" goto APPLY_POLICY

set "NEED_REG=0"
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\EdgeUI" /v AllowEdgeSwipe 2>nul | find "0x0" >nul || set "NEED_REG=1"
reg query "HKLM\SOFTWARE\Policies\Microsoft\Dsh" /v AllowNewsAndInterests 2>nul | find "0x0" >nul || set "NEED_REG=1"
:: CHANGED: serial policy check. "10755" only exists in the new single-entry
:: format, so PCs with the old two-entry policy are upgraded automatically.
reg query "HKLM\SOFTWARE\Policies\Microsoft\Edge\SerialAllowUsbDevicesForUrls" /v 1 2>nul | find "10755" >nul || set "NEED_REG=1"
reg query "HKLM\SOFTWARE\Policies\Google\Chrome\SerialAllowUsbDevicesForUrls" /v 1 2>nul | find "10755" >nul || set "NEED_REG=1"
:: CHANGED: SparkFun/CH340 added later - upgrade PCs that do not have them yet.
reg query "HKLM\SOFTWARE\Policies\Microsoft\Edge\SerialAllowUsbDevicesForUrls" /v 1 2>nul | find "6790" >nul || set "NEED_REG=1"
:: CHANGED: CP210x (4292), FTDI (1027), Espressif native USB (12346), Prolific (1659).
:: ":NNNN}" only matches a vendor_id entry (each ends with "}"), never a port number.
reg query "HKLM\SOFTWARE\Policies\Microsoft\Edge\SerialAllowUsbDevicesForUrls" /v 1 2>nul | find ":4292}" >nul || set "NEED_REG=1"
reg query "HKLM\SOFTWARE\Policies\Microsoft\Edge\SerialAllowUsbDevicesForUrls" /v 1 2>nul | find ":1027}" >nul || set "NEED_REG=1"
reg query "HKLM\SOFTWARE\Policies\Microsoft\Edge\SerialAllowUsbDevicesForUrls" /v 1 2>nul | find ":12346}" >nul || set "NEED_REG=1"
reg query "HKLM\SOFTWARE\Policies\Microsoft\Edge\SerialAllowUsbDevicesForUrls" /v 1 2>nul | find ":1659}" >nul || set "NEED_REG=1"
reg query "HKLM\SOFTWARE\Policies\Google\Chrome\SerialAllowUsbDevicesForUrls" /v 1 2>nul | find ":4292}" >nul || set "NEED_REG=1"
reg query "HKLM\SOFTWARE\Policies\Google\Chrome\SerialAllowUsbDevicesForUrls" /v 1 2>nul | find ":1027}" >nul || set "NEED_REG=1"
reg query "HKLM\SOFTWARE\Policies\Google\Chrome\SerialAllowUsbDevicesForUrls" /v 1 2>nul | find ":12346}" >nul || set "NEED_REG=1"
reg query "HKLM\SOFTWARE\Policies\Google\Chrome\SerialAllowUsbDevicesForUrls" /v 1 2>nul | find ":1659}" >nul || set "NEED_REG=1"
:: CHANGED: re-apply if the URL/port changed.
reg query "HKLM\SOFTWARE\Policies\Microsoft\Edge\SerialAllowUsbDevicesForUrls" /v 1 2>nul | find "!ORIGIN!" >nul || set "NEED_REG=1"
:: CHANGED (autoplay): autoplay policy check for Edge and Chrome.
reg query "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v AutoplayAllowed 2>nul | find "0x1" >nul || set "NEED_REG=1"
reg query "HKLM\SOFTWARE\Policies\Google\Chrome" /v AutoplayAllowed 2>nul | find "0x1" >nul || set "NEED_REG=1"

if "!NEED_REG!"=="1" (
    echo Kiosk policies missing. Requesting administrator permission once...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -ArgumentList 'regonly' -Verb RunAs -Wait" >nul 2>&1
)

:: The policy is only read when explorer.exe STARTS. If it was written while
:: Explorer was already running (first run on a new PC), the swipe still works
:: until a reboot. So restart Explorer ONCE per user to make it apply now.
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\EdgeUI" /v AllowEdgeSwipe 2>nul | find "0x0" >nul
if not errorlevel 1 (
    reg query "HKCU\Software\BNetKiosk" /v ExplorerRestarted >nul 2>&1
    if errorlevel 1 (
        tasklist /fi "imagename eq explorer.exe" 2>nul | find /i "explorer.exe" >nul
        if not errorlevel 1 (
            echo Applying edge-swipe policy: restarting Windows Explorer once...
            taskkill /f /im explorer.exe >nul 2>&1
            timeout /t 2 /nobreak >nul
            start "" explorer.exe
            timeout /t 3 /nobreak >nul
        )
        reg add "HKCU\Software\BNetKiosk" /v ExplorerRestarted /t REG_DWORD /d 1 /f >nul
    )
) else (
    echo WARNING: edge-swipe policy was NOT applied - administrator permission was refused.
    timeout /t 5 /nobreak >nul
)
goto POLICY_DONE

:APPLY_POLICY
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\EdgeUI" /v AllowEdgeSwipe /t REG_DWORD /d 0 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Dsh" /v AllowNewsAndInterests /t REG_DWORD /d 0 /f >nul

:: CHANGED: Web Serial auto-select policy for Edge and Chrome.
:: Old per-vendor entries (/v 1, /v 2) are removed, then one entry with all boards is written.
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Edge\SerialAllowUsbDevicesForUrls" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Google\Chrome\SerialAllowUsbDevicesForUrls" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge\SerialAllowUsbDevicesForUrls" /v 1 /t REG_SZ /d "!SERIAL_JSON!" /f >nul
reg add "HKLM\SOFTWARE\Policies\Google\Chrome\SerialAllowUsbDevicesForUrls" /v 1 /t REG_SZ /d "!SERIAL_JSON!" /f >nul

:: CHANGED (autoplay): allow sound / text-to-speech without a click in Edge and Chrome.
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v AutoplayAllowed /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Google\Chrome" /v AutoplayAllowed /t REG_DWORD /d 1 /f >nul

netsh interface portproxy reset >nul
exit /b

:POLICY_DONE

:: ============================================================
:: CONFIG - the only lines you need to edit
:: ============================================================
:: CHANGED: URL is now set at the TOP of this file (needed by the serial policy).

:: Force-close every other application before the kiosk starts (1 = yes, 0 = no)
set "CLOSE_APPS=1"

:: Seconds the kiosk waits after the browser closes before relaunching it.
:: During this time you can press X to enter maintenance mode.
set "RELAUNCH_WAIT=10"

:: Process names (no .exe, comma separated, no spaces) that must NEVER be closed.
:: Note: Any process whose name contains "BNet" is also automatically protected.
:: CHANGED: added Windows shell/system processes so modified OS builds are not broken.
set "PROTECT_APPS=explorer,cmd,conhost,WindowsTerminal,powershell,pwsh,iisexpress,w3wp,dotnet,BNet.Cafe.Server,BNetBrowser,msedgewebview2,dwm,csrss,winlogon,sihost,ShellExperienceHost,StartMenuExperienceHost,SearchHost,SearchApp,TextInputHost,ctfmon,RuntimeBroker,taskhostw,fontdrvhost,LockApp,ShellHost"

:: Extra command-line arguments passed to BNetBrowser.exe (leave empty if not needed).
:: Only use this if your browser accepts Chromium switches on its command line.
set "EXTRA_ARGS="

:: Set to 1 only if the screen is black or flickers with the GPU on.
set "DISABLE_GPU=0"

:: ============================================================
:: SECURE-CONTEXT FIX (Web Serial / USB / etc. over plain http://)
:: Web Serial only works on https:// or localhost. This tells the
:: Chromium engine to treat your server's origin as secure.
:: The origin (scheme://host:port) is taken automatically from URL.
:: ============================================================
set "ORIGIN="
for /f "tokens=1,2 delims=/" %%a in ("%URL%") do set "ORIGIN=%%a//%%b"
echo Secure origin: !ORIGIN!

:: CHANGED: store WebView2 data somewhere that is always writable.
set "WEBVIEW2_USER_DATA_FOLDER=%LOCALAPPDATA%\BNetBrowser\WebView2"
if not exist "%WEBVIEW2_USER_DATA_FOLDER%" mkdir "%WEBVIEW2_USER_DATA_FOLDER%"

:: Picked up by any WebView2-based app (BNetBrowser.exe) at startup.
:: CHANGED (autoplay): added --autoplay-policy=no-user-gesture-required. This variable is also
:: reused in BROWSER_ARGS below, so it applies to Chrome, Edge, Brave and any other Chromium browser.
set "WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS=--unsafely-treat-insecure-origin-as-secure=!ORIGIN! --enable-features=SerialPortProtocolDeviceAccess --autoplay-policy=no-user-gesture-required"
:: Software rendering makes animations lag, so it is only used when DISABLE_GPU=1.
if "%DISABLE_GPU%"=="1" set "WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS=!WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS! --disable-gpu"

:: Same flag for Chromium/Electron/CEF-based wrappers (some read this env var too).
:: CHANGED (autoplay): autoplay flag added here too.
set "CHROMIUM_FLAGS=--unsafely-treat-insecure-origin-as-secure=!ORIGIN! --autoplay-policy=no-user-gesture-required"

:: ============================================================
:: Close existing browsers (they use a lot of RAM)
:: ============================================================
echo Closing existing browser background tasks...
taskkill /F /IM chrome.exe /T >nul 2>&1
taskkill /F /IM msedge.exe /T >nul 2>&1
taskkill /F /IM brave.exe /T >nul 2>&1
taskkill /F /IM vivaldi.exe /T >nul 2>&1
taskkill /F /IM firefox.exe /T >nul 2>&1

:: ============================================================
:: Force-close ALL other applications (anything with a visible window)
:: ============================================================
if "%CLOSE_APPS%"=="1" (
    echo Force closing all other applications...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "try { (New-Object -ComObject Shell.Application).Windows() | ForEach-Object { $_.Quit() } } catch {}" >nul 2>&1
    powershell -NoProfile -ExecutionPolicy Bypass -Command "$keep = $env:PROTECT_APPS -split ','; Get-Process | Where-Object { $_.MainWindowHandle -ne 0 -and $keep -notcontains $_.ProcessName -and $keep -notlike '*BNet*' -and $_.Id -ne $PID } | Stop-Process -Force -ErrorAction SilentlyContinue" >nul 2>&1
)

timeout /t 1 /nobreak >nul

:: ============================================================
:: Find the Windows default browser (the one that opens http://)
:: ============================================================
set "APP="
for /f "usebackq delims=" %%B in (`powershell -NoProfile -Command "$id = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\Shell\Associations\UrlAssociations\http\UserChoice').ProgId; $cmd = (Get-ItemProperty ('Registry::HKEY_CLASSES_ROOT\' + $id + '\shell\open\command')).'(default)'; if ($cmd -match '^\s*(\x22([^\x22]+)\x22|(.+?\.exe))') { $matches[2] + $matches[3] }" 2^>nul`) do set "APP=%%B"

if defined APP if not exist "!APP!" set "APP="

if not defined APP (
    echo Default browser not found. Set one in Windows Settings - Default apps.
    pause
    exit /b
)

for %%F in ("!APP!") do set "APPNAME=%%~nxF"
echo Default browser: !APPNAME!

:: A separate kiosk profile gives the browser its own process, so the
:: script can wait for it to close.
set "KIOSK_PROFILE=%LOCALAPPDATA%\BNetKiosk\Profile-!APPNAME!"
if not exist "!KIOSK_PROFILE!" mkdir "!KIOSK_PROFILE!"

:: CHANGED: fallback only - if the serial policy is still missing and this run is
:: already elevated (e.g. from the HIGHEST scheduled task), write the new format now.
reg query "HKLM\SOFTWARE\Policies\Microsoft\Edge\SerialAllowUsbDevicesForUrls" /v 1 >nul 2>&1
if errorlevel 1 (
    net session >nul 2>&1
    if not errorlevel 1 (
        reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge\SerialAllowUsbDevicesForUrls" /v 1 /t REG_SZ /d "!SERIAL_JSON!" /f >nul 2>&1
        reg add "HKLM\SOFTWARE\Policies\Google\Chrome\SerialAllowUsbDevicesForUrls" /v 1 /t REG_SZ /d "!SERIAL_JSON!" /f >nul 2>&1
    )
)

:: Chromium-based browsers (Chrome, Edge, Brave, ...)
set "BROWSER_ARGS=--user-data-dir="!KIOSK_PROFILE!" --no-first-run --no-default-browser-check --disable-background-mode --do-not-de-elevate !WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS!"
if /i "!APPNAME!"=="msedge.exe" set "BROWSER_ARGS=!BROWSER_ARGS! --edge-kiosk-type=fullscreen"
:: Firefox uses different switches
if /i "!APPNAME!"=="firefox.exe" set "BROWSER_ARGS=-wait-for-browser -no-remote -profile "!KIOSK_PROFILE!""
:: CHANGED (autoplay): Firefox does not know the Chromium flag, so allow autoplay through its profile instead.
if /i "!APPNAME!"=="firefox.exe" >"!KIOSK_PROFILE!\user.js" echo user_pref("media.autoplay.default", 0^);
if /i "!APPNAME!"=="firefox.exe" >>"!KIOSK_PROFILE!\user.js" echo user_pref("media.autoplay.blocking_policy", 0^);

:: ============================================================
:: Main loop: helper + browser. Never exits on its own, because
:: when this .bat is the Windows shell, ending it signs the user out.
:: ============================================================
:RUN
if exist "%~dp0kiosk-mode.ps1" (
    echo Starting always-on-top helper...
    start "" /min powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "%~dp0kiosk-mode.ps1"
)

echo Launching default browser in kiosk mode...
start "" /wait "!APP!" !BROWSER_ARGS! --kiosk "%URL%" %EXTRA_ARGS%

:: Browser closed (crash, Alt+F4, ...). Relaunch unless X is pressed.
cls
echo Kiosk closed. Restarting in %RELAUNCH_WAIT% seconds...
echo Press X to stop the kiosk and enter maintenance mode.
choice /c RX /t %RELAUNCH_WAIT% /d R /n >nul
if errorlevel 2 goto MAINT
goto RUN

:: ============================================================
:: Maintenance mode: brings back the normal Windows desktop
:: ============================================================
:MAINT
cls
echo MAINTENANCE MODE - Windows Explorer started.
echo Press any key (or close this window) to sign out.
start "" explorer.exe
pause >nul
exit /b