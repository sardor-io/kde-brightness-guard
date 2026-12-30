#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 sardor-io
systemctl --user disable --now brightness-guard.service 2>/dev/null
rm -f "$HOME/.local/bin/brightness-guard.sh" "$HOME/.config/systemd/user/brightness-guard.service"
systemctl --user daemon-reload
echo "Removed. Avoid 0% brightness if your screen goes black at that level."
