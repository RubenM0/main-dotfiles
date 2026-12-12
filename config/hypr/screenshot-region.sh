#!/bin/sh
# Super+S: drag a region, then annotate in Satty and save.
# Satty does not capture by itself. slurp is the drag box; Satty is the tool.
# If satty is missing, hyprshot saves the region with no annotation step.

set -eu

dir="${HOME}/Pictures/Screenshots"
mkdir -p "$dir"

if ! command -v satty >/dev/null 2>&1; then
	exec hyprshot -m region -o "$dir" -f "screenshot-$(date +%Y-%m-%d_%H-%M-%S).png"
fi

# Escape in slurp cancels. A click with no drag is not a region.
geom=$(slurp -d -b '#1a1b2680' -c '#7dcfffee' -w 2) || exit 0
w=${geom##* }
w=${w%%x*}
h=${geom##*x}
if [ "$w" -lt 1 ] || [ "$h" -lt 1 ]; then
	exit 0
fi

grim -g "$geom" -t ppm - | satty \
	--filename - \
	--output-filename "$dir/screenshot-%Y-%m-%d_%H-%M-%S.png" \
	--copy-command wl-copy \
	--actions-on-enter save-to-clipboard \
	--save-after-copy \
	--early-exit copy \
	--initial-tool pointer
