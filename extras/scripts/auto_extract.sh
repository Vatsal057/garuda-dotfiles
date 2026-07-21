#!/bin/bash

inotifywait -m -e close_write --format '%w%f' "$HOME/Downloads" | while read NEWFILE
do
    sleep 1

    case "$NEWFILE" in
        *.zip)
            # Test the zip file first
            if unzip -t "$NEWFILE" >/dev/null 2>&1; then
                unzip -o "$NEWFILE" -d "$HOME/Downloads"
            else
                echo "Zip file '$NEWFILE' is corrupted or incomplete. Retrying..."
            fi
            ;;
        *.tar.gz)
            if tar -tzf "$NEWFILE" >/dev/null 2>&1; then
                tar -xzf "$NEWFILE" -C "$HOME/Downloads"
            else
                echo "Tar.gz file '$NEWFILE' is corrupted or incomplete. Retrying..."
            fi
            ;;
        *.tar.xz)
            if tar -tJf "$NEWFILE" >/dev/null 2>&1; then
                tar -xJf "$NEWFILE" -C "$HOME/Downloads"
            else
                echo "Tar.xz file '$NEWFILE' is corrupted or incomplete. Retrying..."
            fi
            ;;
        *.rar)
            if unrar t "$NEWFILE" >/dev/null 2>&1; then
                unrar x "$NEWFILE" "$HOME/Downloads"
            else
                echo "Rar file '$NEWFILE' is corrupted or incomplete. Retrying..."
            fi
            ;;
    esac
done
