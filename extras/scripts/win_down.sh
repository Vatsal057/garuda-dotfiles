#!/bin/bash

STATE_FILE="$HOME/.win_state"
NOW=$(date +%s)

# Initialize if needed
if [ ! -f "$STATE_FILE" ]; then
    echo "restored|none|0" > "$STATE_FILE"
fi

IFS='|' read -r CURRENT_STATE LAST_ACTION LAST_TIME < "$STATE_FILE"

# Debounce
if [ $((NOW - LAST_TIME)) -lt 1 ]; then
    exit 0
fi

if [[ "$CURRENT_STATE" == "maximized" ]]; then
    qdbus org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut "Window Maximize"
    echo "restored|down|$NOW" > "$STATE_FILE"

elif [[ "$CURRENT_STATE" == "restored" ]]; then
    qdbus org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut "Window Minimize"
    echo "minimized|down|$NOW" > "$STATE_FILE"

else
    # Already minimized or unknown
    echo "minimized|down|$NOW" > "$STATE_FILE"
fi
