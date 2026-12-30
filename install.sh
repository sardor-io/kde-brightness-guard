#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 sardor-io
# Usage: bash install.sh [percent]   (default 5, without sudo)
set -e
[ "$(id -u)" = 0 ] && { echo "Run without sudo: bash $0"; exit 1; }
MIN=${1:-5}
case "$MIN" in ''|*[!0-9]*) echo "Percent must be a whole number from 1 to 100"; exit 2 ;; esac
if [ "$MIN" -lt 1 ] || [ "$MIN" -gt 100 ]; then echo "Percent must be a whole number from 1 to 100"; exit 2; fi
command -v qdbus6 >/dev/null || command -v qdbus-qt6 >/dev/null || { echo "qdbus6 not found. See Requirements in README.md"; exit 1; }
D=$(dirname "$(readlink -f "$0")")

mkdir -p "$HOME/.local/bin" "$HOME/.config/systemd/user"
install -m755 "$D/brightness-guard.sh" "$HOME/.local/bin/brightness-guard.sh"
sed "s/@MIN@/$MIN/" "$D/brightness-guard.service" > "$HOME/.config/systemd/user/brightness-guard.service"
systemctl --user daemon-reload
systemctl --user enable brightness-guard.service
systemctl --user restart brightness-guard.service
sleep 2
if systemctl --user is-active --quiet brightness-guard.service; then
  echo "Done. The brightness will not go below $MIN%."
else
  echo "The service did not start. Check: journalctl --user -u brightness-guard"; exit 1
fi
