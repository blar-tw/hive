#!/bin/bash
# Takes a picture of a page, as wide as a phone, and prints where it is.
#   bash .claude/hive/look.sh http://localhost:3000/ [width] [height]
url=$1; w=${2:-390}; h=${3:-1400}; [ -z "$url" ] && { sed -n 2,3p "$0"; exit 1; }
for b in "/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe" "/c/Program Files/Google/Chrome/Application/chrome.exe" \
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge" \
  "$(command -v google-chrome || command -v chromium)"; do [ -x "$b" ] && break; done
[ -x "$b" ] || { echo "No Chrome or Edge found here. Ask your person to open $url and tell you what they see."; exit 1; }
dir=$(cd "$(git rev-parse --show-toplevel)" && git rev-parse --absolute-git-dir)/hive; mkdir -p "$dir"; rm -f "$dir/look.png"
# A browser window can't get as narrow as a phone, so the page goes into a frame of that width.
# The picture is taken when loading ends, so that is held up until the page has fetched its data.
printf '<body style="margin:0" onload="for (const t = Date.now(); Date.now() - t < 2500;);"><iframe src="%s" style="width:%spx;height:%spx;border:0"></iframe>' "$url" "$w" "$h" > "$dir/look.html"
"$b" --headless --hide-scrollbars --no-first-run --user-data-dir="$dir/browser" \
  --window-size="$w,$h" --screenshot="$dir/look.png" "file:///${dir#/}/look.html" > "$dir/look.log" 2>&1
[ -s "$dir/look.png" ] && echo "$dir/look.png" || { echo "No picture. Last lines from the browser:"; tail -5 "$dir/look.log"; exit 1; }
