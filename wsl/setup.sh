#!/usr/bin/env bash

set -euo pipefail

# Output configuration helpers
LOG_INFO="\e[32m[INFO]\e[0m"
LOG_WARN="\e[33m[WARN]\e[0m"
LOG_ERROR="\e[31m[ERROR]\e[0m"

log() {
    echo -e "$(date +'%Y-%m-%d %H:%M:%S') $1 $2"
}

log "$LOG_INFO" "Initializing WSL Guest provisioning engine..."

# 1. System Package Synchronization
log "$LOG_INFO" "Synchronizing and upgrading apt package repositories..."
sudo apt-get update -y
sudo DEBIAN_FRONTEND=noninteractive apt-get upgrade -y

# Read manifest and install packages
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST="$SCRIPT_DIR/packages.txt"

if [ -f "$MANIFEST" ]; then
    log "$LOG_INFO" "Installing runtime dependencies listed in manifest..."
    while IFS= read -r package || [ -n "$package" ]; do
        [[ "$package" =~ ^#.*$ || -z "$package" ]] && continue
        log "$LOG_INFO" "Installing package node: $package"
        sudo DEBIAN_FRONTEND=noninteractive apt-get install -y "$package"
    done < "$MANIFEST"
else
    log "$LOG_ERROR" "Dependency manifest not found at target path: $MANIFEST"
    exit 1
fi

# 2. Workspace Tree Staging
WORKSPACE_DIR="$HOME/dev"
if [ ! -d "$WORKSPACE_DIR" ]; then
    log "$LOG_INFO" "Creating developer workspace tracking path at $WORKSPACE_DIR"
    mkdir -p "$WORKSPACE_DIR"
fi

# 3. Zsh and Oh-My-Zsh Installation
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    log "$LOG_INFO" "Downloading and configuring Oh My Zsh ecosystem..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
    log "$LOG_INFO" "Oh My Zsh ecosystem path matches existing installation. Skipping download layer."
fi

# 4. Powerlevel10k Interface Installation
P10K_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
if [ ! -d "$P10K_DIR" ]; then
    log "$LOG_INFO" "Cloning Powerlevel10k skin engine..."
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
fi

# 5. Idempotent Dotfile Symlink Execution
DOTFILES_SOURCE="$(cd "$SCRIPT_DIR/../dotfiles" && pwd)"
TARGET_CONFIGS=(".zshrc" ".p10k.zsh")

log "$LOG_INFO" "Linking local configuration state files..."
for config in "${TARGET_CONFIGS[@]}"; do
    SourcePath="$DOTFILES_SOURCE/$config"
    TargetPath="$HOME/$config"
    
    if [ -f "$SourcePath" ]; then
        if [ -f "$TargetPath" ] && [ ! -L "$TargetPath" ]; then
            log "$LOG_WARN" "Legacy configuration conflict tracking file at $TargetPath. Creating safety backup..."
            mv "$TargetPath" "${TargetPath}.bak_$(date +%s)"
        fi
        ln -sf "$SourcePath" "$TargetPath"
        log "$LOG_INFO" "Symlink established: $config -> $TargetPath"
    else
        log "$LOG_ERROR" "Configuration manifest source file asset missing: $SourcePath"
    fi
done

# 6. Default Shell Target Migration
if [ "$SHELL" != "$(which zsh)" ]; then
    log "$LOG_INFO" "Updating user system login context shell definition to target Zsh..."
    sudo chsh -s "$(which zsh)" "$USER"
fi

log "$LOG_INFO" "=============================================================="
log "$LOG_INFO" "WSL environment provisioning completely processed."
log "$LOG_INFO" "Please run 'exec zsh' or launch a clean terminal interface shell instance."
log "$LOG_INFO" "=============================================================="