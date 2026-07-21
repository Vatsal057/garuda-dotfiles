#!/usr/bin/env bash
# Regenerate authoritative package lists FROM YOUR LIVE MACHINE.
# Run this on the system you want to capture, then commit the results.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo "Writing native (repo) packages -> pacman-full.txt"
pacman -Qqen > "$here/pacman-full.txt"
echo "Writing foreign (AUR) packages -> aur-full.txt"
pacman -Qqem > "$here/aur-full.txt"
echo "Done. Review and, if desired, replace pacman.txt / aur.txt with these."
