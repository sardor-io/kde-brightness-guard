#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 sardor-io
# Keeps the built-in display from going below a minimum brightness on KDE Plasma 6.
# Usage: brightness-guard.sh [percent]   (1-100, default 5)
MIN=${1:-5}
S=org.kde.ScreenBrightness
ROOT=/org/kde/ScreenBrightness

case "$MIN" in ''|*[!0-9]*) echo "Percent must be a whole number from 1 to 100" >&2; exit 2 ;; esac
if [ "$MIN" -lt 1 ] || [ "$MIN" -gt 100 ]; then
  echo "Percent must be a whole number from 1 to 100" >&2; exit 2
fi
QDBUS=$(command -v qdbus6 || command -v qdbus-qt6) || { echo "qdbus6 not found" >&2; exit 1; }

# Raises the brightness if it is too low. Returns 1 if Plasma cannot be reached.
check() {
  local displays d path max now floor
  displays=$("$QDBUS" $S $ROOT $S.DisplaysDBusNames 2>/dev/null) || return 1
  for d in $displays; do
    path=$ROOT/$d
    [ "$("$QDBUS" $S "$path" $S.Display.IsInternal 2>/dev/null)" = true ] || continue
    max=$("$QDBUS" $S "$path" $S.Display.MaxBrightness 2>/dev/null) || return 1
    now=$("$QDBUS" $S "$path" $S.Display.Brightness 2>/dev/null) || return 1
    case "$max" in ''|*[!0-9]*) return 1 ;; esac
    case "$now" in ''|*[!0-9]*) return 1 ;; esac
    floor=$((max * MIN / 100))
    if [ "$now" -lt "$floor" ]; then
      "$QDBUS" $S "$path" $S.Display.SetBrightness "$floor" 0 >/dev/null 2>&1 || return 1
    fi
  done
}

# Fallback: checks every 5 seconds. If Plasma cannot be reached for a minute,
# shows a warning, at most once an hour.
poll() {
  local fails=0 last=0
  while sleep 5; do
    if check; then fails=0; else fails=$((fails + 1)); fi
    if [ $fails -ge 12 ] && [ $(($(date +%s) - last)) -ge 3600 ]; then
      notify-send -u critical -a "Brightness Guard" "Brightness Guard is not working" \
        "Do not set the brightness to 0%: the screen may go black. If it does, press the brightness up key."
      last=$(date +%s)
    fi
  done
}

check
poll &
POLL=$!
trap 'kill $POLL 2>/dev/null' EXIT

# Main path: react as soon as the brightness changes
if command -v dbus-monitor >/dev/null; then
  dbus-monitor --session "type='signal',interface='$S',member='BrightnessChanged'" 2>/dev/null |
  while read -r line; do
    case "$line" in *member=BrightnessChanged*) check ;; esac
  done
else
  wait
fi
