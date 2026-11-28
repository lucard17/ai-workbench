#!/usr/bin/env bash
# Install keyd and apply the tap Ctrl+Shift → layout switch config.
# Run: bash ai-workbench/keyboard/install-keyd.sh
set -euo pipefail
LOG="$(dirname "$0")/$(basename "$0" .sh).log"
exec > >(tee "$LOG") 2>&1

CONF_SRC="$(dirname "$0")/default.conf"
CONF_DST="/etc/keyd/default.conf"

echo "==> 1. Installing keyd"
if command -v keyd >/dev/null 2>&1; then
  echo "    already installed: $(keyd --version 2>&1 | head -1)"
else
  if apt-cache show keyd >/dev/null 2>&1; then
    echo "    via apt"
    sudo apt-get update
    sudo apt-get install -y keyd
  else
    echo "    not in apt — building from source"
    sudo apt-get install -y git make gcc
    WORK=$(mktemp -d)
    git clone --depth=1 https://github.com/rvaiya/keyd.git "$WORK/keyd"
    make -C "$WORK/keyd"
    sudo make -C "$WORK/keyd" install
    rm -rf "$WORK"
  fi
fi

echo "==> 2. Backing up existing config (if any)"
if [ -f "$CONF_DST" ]; then
  BACKUP="${CONF_DST}.backup-$(date +%Y%m%d-%H%M%S)"
  sudo cp "$CONF_DST" "$BACKUP"
  echo "    saved to $BACKUP"
else
  echo "    no config, skipping"
fi

echo "==> 3. Installing our config"
sudo install -d -m 755 /etc/keyd
sudo install -m 644 "$CONF_SRC" "$CONF_DST"
echo "    $CONF_DST:"
sudo cat "$CONF_DST" | sed 's/^/    | /'

echo "==> 4. Resetting xkb-options (so xkb doesn't duplicate the switch)"
gsettings reset org.gnome.desktop.input-sources xkb-options || true
echo "    current value: $(gsettings get org.gnome.desktop.input-sources xkb-options 2>/dev/null || echo '<gsettings unavailable>')"

echo "==> 5. Checking that Super+Space is still bound to switch-input-source"
echo "    $(gsettings get org.gnome.desktop.wm.keybindings switch-input-source 2>/dev/null || echo '<gsettings unavailable>')"

echo "==> 6. Enabling and starting the keyd service"
sudo systemctl enable --now keyd
sudo systemctl reload keyd 2>/dev/null || sudo systemctl restart keyd
sleep 1
sudo systemctl --no-pager --full status keyd | head -15

echo
echo "==> Done."
echo "    Test: tap leftCtrl+leftShift together — the layout indicator should switch."
echo "    Tuning: edit /etc/keyd/default.conf (chord_timeout) and 'sudo systemctl reload keyd'."
echo "    Rollback: sudo systemctl disable --now keyd && sudo apt remove keyd"
echo "              (or 'sudo make -C <repo> uninstall' if installed from source)"
