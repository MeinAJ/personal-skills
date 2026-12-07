#!/bin/zsh
# Launches a Mac app with environment variables, sizes its window to 1280x800 points,
# and captures only that window (no other windows on screen).
#
# Usage: shot.sh <executable> <output.png> <wait seconds> [KEY=VALUE ...]
# Example: shot.sh build/Debug/MyApp.app/Contents/MacOS/MyApp /tmp/zh-1.png 5 APP_SCREEN=home APP_LANG=zh-Hans
#
# Needs /tmp/winid (swiftc -O winid.swift -o /tmp/winid) and Accessibility permission for the terminal
# (System Events sets the window size).
set -u
EXE=$1; OUT=$2; WAIT=$3; shift 3
NAME=$(basename "$EXE")
pkill -f "$EXE" 2>/dev/null; sleep 1
(env "$@" nohup "$EXE" >/dev/null 2>&1 &)
sleep 3
P=$(pgrep -f "$EXE" | head -1)
[[ -z $P ]] && { echo "$NAME did not start"; exit 1; }
timeout 15 osascript \
  -e "tell application \"System Events\" to tell (first process whose unix id is $P) to set position of window 1 to {40, 60}" \
  -e "tell application \"System Events\" to tell (first process whose unix id is $P) to set size of window 1 to {1280, 800}" >/dev/null 2>&1
sleep "$WAIT"
W=$(timeout 10 /tmp/winid "$P")
[[ -z $W ]] && { echo "no window for $NAME"; exit 1; }
timeout 15 screencapture -x -o -l "${W%% *}" "$OUT"
echo "$OUT window=$W -> $(sips -g pixelWidth -g pixelHeight "$OUT" | tail -2 | awk '{print $2}' | paste -sd x -)"
