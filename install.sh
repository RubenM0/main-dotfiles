#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
mkdir -p "$HOME/.config" "$HOME/.icons" "$HOME/Pictures/Wallpapers"
cp -a "$root/config/." "$HOME/.config/"
cp -a "$root/gtkrc-2.0" "$HOME/.gtkrc-2.0"
cp -a "$root/icons/." "$HOME/.icons/"
cp -a "$root/wallpapers/." "$HOME/Pictures/Wallpapers/"
