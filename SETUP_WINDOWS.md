# Ruinbound Windows Setup

The project includes `setup_ruinbound.ps1`, which prepares a Windows computer for Ruinbound.

## First-time setup

Open PowerShell in the folder containing `Cargo.toml` and run:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\setup_ruinbound.ps1
```

The script will:

1. Install Rust and Cargo if they are missing.
2. Download all Rust/Bevy dependencies declared in `Cargo.toml`.
3. Check that the project compiles.
4. Start Ruinbound.

To prepare the project without starting the game:

```powershell
.\setup_ruinbound.ps1 -SkipRun
```

To compile and start the multiplayer build:

```powershell
.\setup_ruinbound.ps1 -Multiplayer
```

## If compilation reports a linker error

Install **Build Tools for Visual Studio** and select the **Desktop development with C++** workload. Then close and reopen PowerShell and run the setup script again.

After setup, the normal command for offline play is:

```powershell
cargo run
```
