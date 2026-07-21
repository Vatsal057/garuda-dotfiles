#!/bin/bash

STATE_FILE="$HOME/.win_state"
NOW=$(date +%s)

# If file doesn't exist, initialize it
if [ ! -f "$STATE_FILE" ]; then
    echo "restored|none|0" > "$STATE_FILE"
fi

IFS='|' read -r CURRENT_STATE LAST_ACTION LAST_TIME < "$STATE_FILE"

# Debounce: prevent triggering if last swipe was <0.3s ago
if [ $((NOW - LAST_TIME)) -lt 1 ]; then
    exit 0
fi

if [[ "$CURRENT_STATE" == "minimized" && "$LAST_ACTION" == "down" ]]; then
    qdbus org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut "Minimize Window"
    echo "restored|up|$NOW" > "$STATE_FILE"

elif [[ "$CURRENT_STATE" == "restored" ]]; then
    qdbus org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut "Window Maximize"
    echo "maximized|up|$NOW" > "$STATE_FILE"

elif [[ "$CURRENT_STATE" == "maximized" ]]; then
    # Already maximized; no action
    echo "maximized|up|$NOW" > "$STATE_FILE"

else
    # Default action
    qdbus org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut "Window Maximize"
    echo "maximized|up|$NOW" > "$STATE_FILE"
fi
