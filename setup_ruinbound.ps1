# Ruinbound Windows setup script
# Run this file from PowerShell in the Ruinbound project folder.
# It installs Rust when necessary, downloads the project's Rust dependencies,
# checks the source, and starts the game.

[CmdletBinding()]
param(
    [switch]$Multiplayer,
    [switch]$SkipRun
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ProjectRoot

function Write-Step([string]$Message) {
    Write-Host "`n==> $Message" -ForegroundColor Cyan
}

function Refresh-CargoPath {
    $CargoBin = Join-Path $env:USERPROFILE ".cargo\bin"
    if (Test-Path $CargoBin) {
        $env:Path = "$CargoBin;$env:Path"
    }
}

Write-Step "Checking for Rust and Cargo"
Refresh-CargoPath

$Cargo = Get-Command cargo -ErrorAction SilentlyContinue
if (-not $Cargo) {
    Write-Host "Rust is not installed. Downloading the official Rust installer..." -ForegroundColor Yellow
    $Installer = Join-Path $env:TEMP "rustup-init.exe"
    Invoke-WebRequest -Uri "https://win.rustup.rs/x86_64" -OutFile $Installer

    Write-Host "Starting Rust installation. Accept the default installation option if prompted." -ForegroundColor Yellow
    Start-Process -FilePath $Installer -ArgumentList "-y" -Wait -NoNewWindow
    Remove-Item $Installer -Force -ErrorAction SilentlyContinue
    Refresh-CargoPath
    $Cargo = Get-Command cargo -ErrorAction SilentlyContinue
}

if (-not $Cargo) {
    throw "Cargo is still unavailable. Close and reopen PowerShell, then run this script again."
}

Write-Host "Using $(& cargo --version)" -ForegroundColor Green

Write-Step "Checking the Windows C++ linker"
$Linker = Get-Command link.exe -ErrorAction SilentlyContinue
if (-not $Linker) {
    Write-Warning "Microsoft C++ Build Tools were not found in this terminal. If compilation fails with a linker error, install 'Build Tools for Visual Studio' with the Desktop development with C++ workload, then reopen PowerShell."
}

Write-Step "Downloading Ruinbound's Rust dependencies"
& cargo fetch
if ($LASTEXITCODE -ne 0) { throw "cargo fetch failed." }

Write-Step "Checking the Ruinbound source code"
& cargo check
if ($LASTEXITCODE -ne 0) { throw "cargo check failed. Read the compiler error above." }

if ($SkipRun) {
    Write-Host "`nSetup completed. Start the game later with: cargo run" -ForegroundColor Green
    exit 0
}

Write-Step "Starting Ruinbound"
if ($Multiplayer) {
    & cargo run --features multiplayer
} else {
    & cargo run
}

if ($LASTEXITCODE -ne 0) { throw "Ruinbound stopped with an error." }
