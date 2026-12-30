#!/usr/bin/env bash

# Ruinbound macOS/Linux setup script.
# Run from the folder containing Cargo.toml.
#run in terminal to download dependencies and start the game
#chmod +x setup_ruinbound.sh
#./setup_ruinbound.sh
#multiplayer
#./setup_ruinbound.sh --multiplayer

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_ROOT"

MULTIPLAYER=0
SKIP_RUN=0

for argument in "$@"; do
    case "$argument" in
        --multiplayer) MULTIPLAYER=1 ;;
        --skip-run) SKIP_RUN=1 ;;
        *) echo "Unknown option: $argument"; exit 1 ;;
    esac
done

step() {
    printf '\n==> %s\n' "$1"
}

if ! command -v cargo >/dev/null 2>&1; then
    step "Installing Rust and Cargo"
    if ! command -v curl >/dev/null 2>&1; then
        echo "curl is required to install Rust. Install Xcode Command Line Tools, then run this script again."
        exit 1
    fi
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    # shellcheck disable=SC1090
    source "$HOME/.cargo/env"
fi

if ! command -v cargo >/dev/null 2>&1; then
    echo "Cargo is still unavailable. Close and reopen Terminal, then run this script again."
    exit 1
fi

echo "Using $(cargo --version)"

step "Downloading Ruinbound's Rust dependencies"
cargo fetch

step "Checking the Ruinbound source code"
cargo check

if [[ "$SKIP_RUN" -eq 1 ]]; then
    echo
    echo "Setup completed. Start the game later with: cargo run"
    exit 0
fi

step "Starting Ruinbound"
if [[ "$MULTIPLAYER" -eq 1 ]]; then
    cargo run --features multiplayer
else
    cargo run
fi
