#!/usr/bin/env bash
# Install Ghostty terminal from the Ubuntu archive (apt). Run: bash tmp/ghostty-install.sh
# Rollback: sudo apt remove ghostty
set -euo pipefail
LOG="$(dirname "$0")/$(basename "$0" .sh).log"
exec > >(tee "$LOG") 2>&1
sudo apt-get update -qq
sudo apt-get install -y ghostty
ghostty --version | head -3
echo "OK — запускай из меню приложений «Ghostty» или командой ghostty"
