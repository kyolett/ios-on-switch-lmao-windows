# Checks the files in this folder, then opens the installer with them.
#   -CheckOnly    lists the SD cards Windows sees and the installer's own readiness report; writes nothing to a card
#   -VerifyOnly   checks the files and stops
param([switch]$CheckOnly, [switch]$VerifyOnly)
$ErrorActionPreference = 'Stop'

$root = $PSScriptRoot
$exe = Join-Path $root 'switch-ios-installer.exe'
$assets = Join-Path $root 'assets'
$catalog = Join-Path $assets 'catalog.json'
$sums = Join-Path $root 'SHA256SUMS'

function Stop-WithMessage([string]$message) {
    Write-Host $message -ForegroundColor Red
    exit 1
}

if (-not (Test-Path -LiteralPath $sums)) {
    Stop-WithMessage 'SHA256SUMS is missing. Extract the whole zip into a folder first, then run this from there.'
}

# Reading a card's partition names and writing to it both need administrator rights.
if (-not $VerifyOnly) {
    $identity = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $identity.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Host 'Asking Windows for administrator rights...'
        $arguments = '-NoProfile -NoExit -ExecutionPolicy Bypass -File "{0}"' -f $PSCommandPath
        if ($CheckOnly) { $arguments += ' -CheckOnly' }
        try {
            Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList $arguments
        } catch {
            Stop-WithMessage 'Administrator rights were refused, so the installer cannot use an SD card.'
        }
        exit 0
    }
}

Write-Host 'Checking the files...'
foreach ($line in Get-Content -LiteralPath $sums) {
    if (-not $line.Trim()) { continue }
    $expected, $name = $line -split '  ', 2
    $path = Join-Path $root $name
    if (-not (Test-Path -LiteralPath $path)) {
        Stop-WithMessage "Missing: $name. Extract the zip again."
    }
    if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $expected) {
        Stop-WithMessage "Damaged: $name. Download the zip again."
    }
}
Write-Host 'All files are intact.' -ForegroundColor Green
if ($VerifyOnly) { exit 0 }

if ($CheckOnly) {
    & $exe doctor --catalog $catalog --output human | Out-Host
    & $exe cards list --output human | Out-Host
    exit 0
}

$free = (New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($env:LOCALAPPDATA))).AvailableFreeSpace
if ($free -lt 24GB) {
    Write-Host ('Only {0:N0} GB free on your Windows drive. The installer recommends 24 GB.' -f ($free / 1GB)) `
        -ForegroundColor Yellow
}

Write-Host ''
Write-Host 'Before you go on:' -ForegroundColor Yellow
Write-Host '  - This is for the Switch OLED only, one that already boots hekate.'
Write-Host '  - Copy everything on the SD card to your PC first. A failed run can lose the whole card.'
Write-Host '  - Unplug other USB drives, so the SD card is the only thing you can pick.'
Write-Host ''
if ((Read-Host 'Type YES if the card is backed up') -cne 'YES') {
    Write-Host 'Stopped. Nothing was written.'
    exit 0
}
Start-Process -FilePath $exe -ArgumentList ('gui --catalog "{0}" --assets-dir "{1}"' -f $catalog, $assets)
Write-Host "The installer is open. Its logs go to $env:LOCALAPPDATA\switch-ios\logs"
