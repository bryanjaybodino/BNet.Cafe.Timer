#Requires -RunAsAdministrator
param([string]$TargetDir)   # folder to update; passed along when the script relaunches itself from TEMP

$ErrorActionPreference = 'Stop'
$ProgressPreference    = 'SilentlyContinue'   # Windows PowerShell 5.1's progress bar makes downloads extremely slow
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$ProcessName = "BNet.Cafe.Websocket"
$Owner       = "bryanjaybodino"
$Repo        = "BNet.Cafe.Timer"
$Branch      = "main"
$SourceFolder = "BNet.Cafe.Server"
$ManifestName = "server-manifest.txt"
$lastUrl      = $null
$ExcludeExt   = @(".placeholder")   # never download or overwrite these (keeps local settings)

# The script relaunches itself from TEMP, where $PSScriptRoot is TEMP and NOT the real folder.
# So the real folder is handed over twice: as -TargetDir and in a small state file.
$RunnerName = "patcher_runner.ps1"
$StateFile  = "$env:TEMP\$RunnerName.target.txt"
$IsRunner   = $MyInvocation.MyCommand.Path -and ((Split-Path $MyInvocation.MyCommand.Path -Leaf) -eq $RunnerName)

if (-not $TargetDir -and $IsRunner -and (Test-Path $StateFile)) { $TargetDir = (Get-Content $StateFile -Raw).Trim() }
if (-not $TargetDir) { $TargetDir = $PSScriptRoot }
# Clean the path: a batch file can hand it over with stray quotes, spaces or a trailing backslash (e.g. "C:\Folder\ ")
$TargetDir = $TargetDir.Trim().TrimStart('"').TrimEnd(' ', '"', '\')
if ($TargetDir -match '^[A-Za-z]:$') { $TargetDir += '\' }   # keep drive roots valid

# Safety net: never write into TEMP (the folder that holds the runner copy)
if ($IsRunner -and (Test-Path (Join-Path $TargetDir $RunnerName))) {
    Write-Host "[ERROR] Could not determine the real patcher folder (got: $TargetDir)." -ForegroundColor Red
    Write-Host "        Start the patcher from patcher.bat inside the folder you want to update." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

if (-not (Test-Path -LiteralPath $TargetDir -PathType Container)) {
    Write-Host "[ERROR] Target folder does not exist: [$TargetDir]" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Fallback only (full repo zip)
$ZipUrl      = "https://github.com/$Owner/$Repo/archive/refs/heads/$Branch.zip"
$TempZip     = "$env:TEMP\BNet_Repo.zip"
$TempExtract = "$env:TEMP\BNet_Extracted"

# SELF-RELOCATION PROTECTION (Prevents file locks on patcher files while updating)
$RunningScriptPath = $MyInvocation.MyCommand.Path
if ($RunningScriptPath -and -not $IsRunner) {   # relocate only once: the TEMP copy must not relocate again
    $RunnerCopy = "$env:TEMP\$RunnerName"
    Copy-Item -Path $RunningScriptPath -Destination $RunnerCopy -Force

    $BatSource = Join-Path $TargetDir "patcher.bat"
    if (Test-Path $BatSource) {
        Copy-Item -Path $BatSource -Destination "$env:TEMP\patcher.bat" -Force
    }

    Set-Content -Path $StateFile -Value $TargetDir -Encoding UTF8   # remember the real folder for the TEMP copy
    $env:BNET_PATCHER_RUNNING_FROM_TEMP = "1"
    Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$RunnerCopy`" -TargetDir `"$TargetDir`"" -Verb RunAs
    exit
}

# Git blob SHA-1 of a local file (lets us skip files that are already up to date)
function Get-GitBlobSha([string]$Path) {
    $bytes  = [IO.File]::ReadAllBytes($Path)
    $header = [Text.Encoding]::ASCII.GetBytes("blob $($bytes.Length)`0")
    $sha    = [Security.Cryptography.SHA1]::Create()
    [void]$sha.TransformBlock($header, 0, $header.Length, $null, 0)
    [void]$sha.TransformFinalBlock($bytes, 0, $bytes.Length)
    -join ($sha.Hash | ForEach-Object { $_.ToString("x2") })
}

# Latest commit SHA of a branch (uses the GitHub API; one small call per patch run)
function Get-LatestCommitSha([string]$RepoOwner, [string]$RepoName, [string]$BranchName) {
    $url     = "https://api.github.com/repos/$RepoOwner/$RepoName/commits/$BranchName"
    $headers = @{
        'User-Agent' = 'BNet-Patcher'
        'Accept'     = 'application/vnd.github.sha'   # returns just the SHA as plain text
    }
    $resp = Invoke-WebRequest -Uri $url -Headers $headers -UseBasicParsing
    $sha  = $resp.Content
    if ($sha -is [byte[]]) { $sha = [Text.Encoding]::UTF8.GetString($sha) }
    $sha = $sha.Trim()
    if ($sha -notmatch '^[0-9a-f]{40}$') { throw "Unexpected response from GitHub: $sha" }
    return $sha
}

# Full-repo zip download (slow; only used if the manifest is unavailable)
function Update-FromZip {
    Write-Host "[INFO] Falling back to full archive download (slower)..." -ForegroundColor DarkYellow
    if (Test-Path $TempZip)     { Remove-Item $TempZip -Force }
    if (Test-Path $TempExtract) { Remove-Item $TempExtract -Recurse -Force }
    Invoke-WebRequest -Uri $ZipUrl -OutFile $TempZip -UseBasicParsing
    Expand-Archive -Path $TempZip -DestinationPath $TempExtract -Force
    $src = Get-ChildItem -Path $TempExtract -Recurse -Directory | Where-Object { $_.Name -eq $SourceFolder } | Select-Object -First 1
    if (-not $src) { throw "Could not find '$SourceFolder' folder in the downloaded archive." }
    Get-ChildItem -Path $src.FullName -Recurse -File | Where-Object { $ExcludeExt -notcontains $_.Extension.ToLower() } | ForEach-Object {
        $rel  = $_.FullName.Substring($src.FullName.Length).TrimStart('\', '/')
        $dest = Join-Path $TargetDir $rel
        Write-Host "  -> Updating: $rel" -ForegroundColor Cyan
        New-Item -ItemType Directory -Path (Split-Path $dest -Parent) -Force | Out-Null
        Copy-Item -Path $_.FullName -Destination $dest -Force
    }
    if (Test-Path $TempZip)     { Remove-Item $TempZip -Force }
    if (Test-Path $TempExtract) { Remove-Item $TempExtract -Recurse -Force }
}

$KillerJob = $null
function Stop-KillerJob {
    if ($script:KillerJob) {
        try { Stop-Job -Job $script:KillerJob -ErrorAction SilentlyContinue } catch {}
        try { Remove-Job -Job $script:KillerJob -Force -ErrorAction SilentlyContinue } catch {}
        $script:KillerJob = $null
    }
}

try { Start-Transcript -Path (Join-Path $TargetDir "patcher.log") -Force | Out-Null } catch {}

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "     BNet.Cafe.Server Auto-Patcher        " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "[INFO] Target Directory: [$TargetDir]" -ForegroundColor Gray
Write-Host ""

# STEP 1: Terminate Process & Start Continuous Killer Loop
Write-Host "[STEP 1/3] Checking for running process: $ProcessName.exe..." -ForegroundColor Yellow
$RunningProcess = Get-Process -Name $ProcessName -ErrorAction SilentlyContinue
if ($RunningProcess) {
    Write-Host "[INFO] Terminating $ProcessName..." -ForegroundColor DarkYellow
    Stop-Process -Name $ProcessName -Force
    Start-Sleep -Seconds 1
    Write-Host "[SUCCESS] Process terminated." -ForegroundColor Green
} else {
    Write-Host "[INFO] Process is not running." -ForegroundColor Gray
}
Write-Host "[INFO] Starting continuous watcher to keep $ProcessName.exe stopped during update..." -ForegroundColor DarkYellow
$KillerJob = Start-Job -ScriptBlock {
    param($TargetProc)
    while ($true) {
        Get-Process -Name $TargetProc -ErrorAction SilentlyContinue | ForEach-Object {
            Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue
        }
        Start-Sleep -Milliseconds 300
    }
} -ArgumentList $ProcessName
Write-Host ""

# STEP 2: Download ONLY the BNet.Cafe.Server folder (and only files that changed)
Write-Host "[STEP 2/3] Checking for updated files in $SourceFolder..." -ForegroundColor Yellow
try {
    # $ManifestName is generated by GitHub Actions: "<git blob sha>`t<relative path>" per line.
    # It comes from raw.githubusercontent.com, so it does NOT use the rate-limited GitHub API.
    $stamp   = [DateTime]::UtcNow.Ticks   # cache-buster so we always see the latest manifest
    $lastUrl = "https://raw.githubusercontent.com/$Owner/$Repo/$Branch/${ManifestName}?t=$stamp"
    $content = (Invoke-WebRequest -Uri $lastUrl -UseBasicParsing).Content
    if ($content -is [byte[]]) { $content = [Text.Encoding]::UTF8.GetString($content) }

    $files = @()
    foreach ($line in ($content -split "`n")) {
        $line = $line.TrimEnd("`r")
        if (-not $line) { continue }
        $parts = $line -split "`t", 2
        if ($parts.Count -ne 2) { continue }
        if ($ExcludeExt -contains [IO.Path]::GetExtension($parts[1]).ToLower()) { continue }   # skip .config files
        $files += [pscustomobject]@{ sha = $parts[0]; path = $parts[1] }
    }
    if ($files.Count -eq 0) { throw "Manifest is empty or invalid." }

    $updated = 0; $skipped = 0; $failed = 0
    foreach ($f in $files) {
        $localPath = Join-Path $TargetDir ($f.path -replace '/', '\')

        if ((Test-Path $localPath) -and ((Get-GitBlobSha $localPath) -eq $f.sha)) {
            $skipped++
            continue
        }

        $encoded = ($f.path -split '/' | ForEach-Object { [Uri]::EscapeDataString($_) }) -join '/'
        $rawUrl  = "https://raw.githubusercontent.com/$Owner/$Repo/$Branch/$SourceFolder/$encoded"
        $tmp     = "$env:TEMP\bnet_$([guid]::NewGuid().ToString('N')).tmp"

        try {
            Write-Host "  -> Updating: $($f.path)" -ForegroundColor Cyan
            $lastUrl = "${rawUrl}?t=$([DateTime]::UtcNow.Ticks)"   # cache-buster: raw.githubusercontent.com caches files for ~5 min
            Invoke-WebRequest -Uri $lastUrl -OutFile $tmp -UseBasicParsing
            if ((Get-GitBlobSha $tmp) -ne $f.sha) {
                Write-Host "     [WARNING] Downloaded file does not match the manifest hash (manifest may be older than the file, or GitHub is still caching)." -ForegroundColor DarkYellow
            }
            New-Item -ItemType Directory -Path (Split-Path $localPath -Parent) -Force | Out-Null
            Move-Item -Path $tmp -Destination $localPath -Force
            $updated++
        } catch {
            $failed++
            Write-Host "  [ERROR] $($f.path): $_" -ForegroundColor Red
            if (Test-Path $tmp) { Remove-Item $tmp -Force }
        }
    }

    if ($failed -gt 0) { throw "$failed file(s) failed to download." }
    Write-Host "[SUCCESS] $updated updated, $skipped already up to date." -ForegroundColor Green
} catch {
    Write-Host "[WARNING] Selective update failed: $_" -ForegroundColor DarkYellow
    if ($lastUrl) { Write-Host "[WARNING] Last URL requested: $lastUrl" -ForegroundColor DarkYellow }
    try {
        Update-FromZip
        Write-Host "[SUCCESS] Files updated via full archive." -ForegroundColor Green
    } catch {
        Stop-KillerJob
        Write-Host "[ERROR] Update failed: $_" -ForegroundColor Red
        Read-Host "Press Enter to exit"
        exit 1
    }
}
Write-Host ""

# STEP 3: Done
Write-Host "[STEP 3/3] Finishing up..." -ForegroundColor Yellow
Stop-KillerJob
Write-Host "[INFO] Stopped continuous watcher." -ForegroundColor Gray

$VersionFile = Join-Path $TargetDir "version.txt"
try {
    $latestSha = Get-LatestCommitSha -RepoOwner $Owner -RepoName $Repo -BranchName $Branch
    Set-Content -Path $VersionFile -Value $latestSha -Encoding ASCII -NoNewline
    Write-Host "[INFO] Saved commit version to version.txt: $latestSha" -ForegroundColor Green
} catch {
    Write-Host "[WARNING] Could not save version.txt: $_" -ForegroundColor DarkYellow
}

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "     UPDATE COMPLETE SUCCESSFULLY!        " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Auto-run the application without prompting
# The server exe lives in the "bin" subfolder; also accept the root folder as a fallback
$ExePath = @(
    (Join-Path $TargetDir "bin\$ProcessName.exe"),
    (Join-Path $TargetDir "$ProcessName.exe")
) | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1

if ($ExePath) {
    Write-Host "[INFO] Automatically starting $ExePath..." -ForegroundColor Yellow
    Start-Process -FilePath $ExePath -WorkingDirectory (Split-Path $ExePath -Parent)
} else {
    Write-Host "[WARNING] Executable not found to auto-launch (looked in bin\ and the root folder)." -ForegroundColor DarkYellow
    Start-Sleep -Seconds 3
}