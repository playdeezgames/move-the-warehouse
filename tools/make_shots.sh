#!/usr/bin/env bash
# Renders the real build to assets/screenshots/*.png (960 by 720) with headless Chrome and tools/shot.html,
# then draws assets/cover.png (tools/make_cover.py). Needs google-chrome and python3 with PIL.
set -euo pipefail
cd "$(dirname "$0")/.."
tools/build.sh >/dev/null
tmp="$(mktemp -d)"
mkdir "$tmp/web"
trap 'kill $srv 2>/dev/null || true; rm -rf "$tmp"' EXIT
cp -r build/web/. "$tmp/web/"
cp tools/shot.html "$tmp/web/shot.html"
port=8796
python3 -m http.server -d "$tmp/web" $port >/dev/null 2>&1 &
srv=$!
sleep 1
mkdir -p assets/screenshots
n=1
jobs=()
for scene in menu start turned almost win; do
	google-chrome --headless=new --disable-gpu --hide-scrollbars --window-size=960,720 --user-data-dir="$tmp/profile$n" \
		--virtual-time-budget=3000 --screenshot="$PWD/assets/screenshots/0$n-$scene.png" \
		"http://localhost:$port/shot.html?scene=$scene" >/dev/null 2>&1 &
	jobs+=($!)
	n=$((n + 1))
	if [ ${#jobs[@]} -eq 3 ]; then wait "${jobs[@]}"; jobs=(); fi # three at a time
done
wait ${jobs[@]+"${jobs[@]}"}
ls assets/screenshots
python3 tools/make_cover.py
