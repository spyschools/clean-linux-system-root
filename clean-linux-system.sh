#!/bin/bash
# ==============================================================
#  Script Name : Clean Linux System
#  File Name   : clean-linux-system.sh
#  Author      : Spy Schools / Fariz Azhari
#  Description : Cleans logs, package caches, dev caches, browser
#                data, temp files, and shell history on Linux.
# ==============================================================

# No "set -e" so one failed step does not stop the others
USER_HOME="${HOME}"
ROOT_HOME="/root"
step() { echo -e "\n[$1] $2"; }

echo "=============================================="
echo "  Clean Linux System"
echo "  Author: Spy Schools / Fariz Azhari"
echo "=============================================="
echo "WARNING: This script deletes browser profiles (bookmarks, passwords,"
echo "history), node_modules, package-lock.json, caches, and tmp."
read -rp "Continue? (y/N): " answer
[[ "$answer" =~ ^[Yy]$ ]] || { echo "Cancelled."; exit 0; }

sudo -v || exit 1

step 1 "Remove journal logs older than 5 days"
journalctl --vacuum-time=5d

step 2 "Limit journal size to 1G"
journalctl --vacuum-size=1G

step 3 "Check running apt processes"
ps aux | grep '[a]pt'
if pgrep -f "apt|apt-get|dpkg" >/dev/null 2>&1; then
    echo "!! apt/dpkg processes are still running. Removing locks now may corrupt packages."
    read -rp "Continue anyway? (y/N): " proceed
    [[ "$proceed" =~ ^[Yy]$ ]] || exit 1
fi

step 4 "Remove pkgcache.bin"
rm -f /var/cache/apt/pkgcache.bin

step 5 "Remove srcpkgcache.bin"
rm -f /var/cache/apt/srcpkgcache.bin

step 6 "Remove apt lists lock"
rm -f /var/lib/apt/lists/lock

step 7 "Remove apt archives lock"
rm -f /var/cache/apt/archives/lock

step 8 "Remove dpkg lock-frontend"
rm -f /var/lib/dpkg/lock-frontend

step 9 "Remove dpkg lock"
rm -f /var/lib/dpkg/lock

step 10 "Remove apt package lists"
rm -rf /var/lib/apt/lists/*

step 11 "Reconfigure pending dpkg packages"
dpkg --configure -a

step 12 "Clean Go module cache"
if command -v go >/dev/null 2>&1; then
    go clean -modcache
else
    echo "Go is not installed, skipped."
fi

step 13 "Remove Go pkg/mod"
rm -rf /root/go/pkg/mod

step 14 "Remove Go build cache"
rm -rf /root/.cache/go-build

step 15 "Remove npm cache"
rm -rf /root/.npm

step 16 "Remove __pycache__ in home"
find "$USER_HOME" -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null

step 17 "Remove __pycache__ system-wide"
find / -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null

step 18 "Purge pip cache"
pip3 cache purge

step 19 "Remove Google Chrome data"
rm -rf "$USER_HOME/.cache/google-chrome/" "$USER_HOME/.config/google-chrome/"

step 20 "Remove Firefox data"
rm -rf "$USER_HOME/.cache/mozilla/firefox/" "$USER_HOME/.mozilla/firefox/"

step 21 "Remove Chromium data"
rm -rf "$USER_HOME/.cache/chromium/" "$USER_HOME/.config/chromium/"

step 22 "Empty Trash"
rm -rf "$USER_HOME/.local/share/Trash/"*

step 23 "Remove all of ~/.cache"
rm -rf "$USER_HOME/.cache/"*

step 24 "Remove thumbnails"
rm -rf "$USER_HOME/.cache/thumbnails/"*

step 25 "Remove /tmp contents"
rm -rf /tmp/*

step 26 "Remove /var/tmp contents"
rm -rf /var/tmp/*

step 27 "Remove old logs (.gz and .old)"
rm -f /var/log/*.gz /var/log/*.old

step 28 "Clean apt packages"
apt autoremove --purge -y
apt autoclean
apt clean

echo -e "\nDone. System cleanup completed."
