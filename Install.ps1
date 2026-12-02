# Installs the Saints Row 2 Juiced Patch v9.3.2 plus this repo's juiced.ini.
# - Downloads SR2_JUICED.zip from the official Kobraworks GitHub release and checks its SHA-256.
# - Backs up DFEngine.dll and juiced.ini, extracts Juiced into the game folder, copies in settings\juiced.ini.
# - Does NOT run JuicedSteamXDel.bat; Steam users double-click it themselves afterwards.
# Usage: double-click Install.bat, or:  powershell -ExecutionPolicy Bypass -File Install.ps1 [-GameDir <path>] [-ZipPath <SR2_JUICED.zip>]
param([string]$GameDir, [string]$ZipPath)
$ErrorActionPreference = 'Stop'

$Version = 'v9.3.2'
$Url     = "https://github.com/kobraworksmodding/Saints-Row-2-Juiced-Patch/releases/download/$Version/SR2_JUICED.zip"
$Sha256  = 'D5B3436122CF7FD602BE7719DDC79BDCD24655A0E4F0E2AD630B196B31D1BC7F'
$IniUrl  = 'https://raw.githubusercontent.com/KnotSoEasy/saints-row-2-juiced-settings/main/settings/juiced.ini'

function Stop-Install($msg) { Write-Host "`n$msg" -ForegroundColor Red; Read-Host 'Press Enter to close'; exit 1 }

function Find-GameDir {
    $roots = @()
    $steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath
    if ($steam) {
        $roots += $steam
        $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
        if (Test-Path $vdf) {
            $roots += Select-String -Path $vdf -Pattern '"path"\s+"([^"]+)"' | ForEach-Object { $_.Matches[0].Groups[1].Value -replace '\\\\', '\' }
        }
    }
    foreach ($r in $roots | Select-Object -Unique) {
        $p = Join-Path $r 'steamapps\common\Saints Row 2'
        if (Test-Path (Join-Path $p 'SR2_pc.exe')) { return $p }
    }
    foreach ($p in 'C:\GOG Games\Saints Row 2', 'C:\Program Files (x86)\GOG Galaxy\Games\Saints Row 2') {
        if (Test-Path (Join-Path $p 'SR2_pc.exe')) { return $p }
    }
    return $null
}

Write-Host "Saints Row 2 Juiced Patch $Version installer`n" -ForegroundColor Cyan

if (-not $GameDir) { $GameDir = Find-GameDir }
if (-not $GameDir) { $GameDir = (Read-Host 'Could not find Saints Row 2. Paste the game folder path (the one with SR2_pc.exe)').Trim('"') }
if (-not (Test-Path (Join-Path $GameDir 'SR2_pc.exe'))) { Stop-Install "SR2_pc.exe not found in '$GameDir'." }
Write-Host "Game folder: $GameDir"

if (Get-Process SR2_pc -ErrorAction SilentlyContinue) { Stop-Install 'Close Saints Row 2 first, then run this again.' }

# Get the official zip and verify it
$tmp = Join-Path $env:TEMP "sr2_juiced_$Version"
New-Item -ItemType Directory -Force $tmp | Out-Null
if (-not $ZipPath) {
    $ZipPath = Join-Path $tmp 'SR2_JUICED.zip'
    Write-Host "Downloading Juiced $Version from the official Kobraworks release..."
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $ProgressPreference = 'SilentlyContinue'   # makes Invoke-WebRequest much faster on PowerShell 5.1
    Invoke-WebRequest -Uri $Url -OutFile $ZipPath -UseBasicParsing
}
$hash = (Get-FileHash $ZipPath -Algorithm SHA256).Hash
if ($hash -ne $Sha256) { Stop-Install "Checksum mismatch - not the official $Version zip. Nothing was installed.`nExpected $Sha256`nGot      $hash" }
Write-Host 'Checksum OK (official release).' -ForegroundColor Green

# Back up the files Juiced and this repo overwrite
$backup = Join-Path $GameDir 'Juiced_install_backup'
if (-not (Test-Path $backup)) {
    New-Item -ItemType Directory $backup | Out-Null
    foreach ($f in 'DFEngine.dll', 'juiced.ini') {
        $src = Join-Path $GameDir $f
        if (Test-Path $src) { Copy-Item $src $backup }
    }
    Write-Host "Backed up originals to $backup"
}

# Install Juiced (everything, including patches\ and JuicedSteamXDel.bat for the user to run)
Write-Host 'Extracting Juiced into the game folder...'
Expand-Archive -LiteralPath $ZipPath -DestinationPath $GameDir -Force

# Install this repo's settings: use the local copy if the repo was downloaded, otherwise fetch it
$ini = Join-Path $PSScriptRoot 'settings\juiced.ini'
if (-not (Test-Path $ini)) {
    $ini = Join-Path $tmp 'juiced.ini'
    Invoke-WebRequest -Uri $IniUrl -OutFile $ini -UseBasicParsing
}
Copy-Item $ini (Join-Path $GameDir 'juiced.ini') -Force
Write-Host 'Installed the max-quality juiced.ini.' -ForegroundColor Green

# Next steps
$patched = Test-Path (Join-Path $GameDir 'sr2_pc_unpatched.exe')
$steam   = $GameDir -match '\\steamapps\\common\\'
Write-Host "`nDone! Juiced files are in place." -ForegroundColor Green
if ($steam -and -not $patched) {
    Write-Host @"

ONE STEP LEFT (Steam version) - you have to do this yourself:
  1. Open the game folder (it will open now).
  2. Double-click JuicedSteamXDel.bat and click Yes on the admin prompt.
     It patches your own SR2_pc.exe (Steam's DRM wrapper stops Juiced from loading) and starts the game.
"@ -ForegroundColor Yellow
    Start-Process explorer.exe $GameDir
} elseif ($patched) {
    Write-Host 'Your SR2_pc.exe is already patched - just start the game from Steam.'
} else {
    Write-Host 'Non-Steam copy: no patch needed - just start the game.'
}
Write-Host @"

In game, Options > Display: your resolution, Windowed (= borderless), MSAA 8x, everything else highest, V-sync off with G-SYNC/FreeSync.
Undo: delete the Juiced files, restore DFEngine.dll from Juiced_install_backup, or use Steam > Verify integrity of game files.
"@
Read-Host 'Press Enter to close'
