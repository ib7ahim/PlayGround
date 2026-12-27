#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
PROJECT_DIR="$(pwd -P)"
DIST_DIR="$PROJECT_DIR/dist"
PORT="${PORT:-3000}"

mkdir -p "$DIST_DIR"
cp -f "$PROJECT_DIR/index.html" "$DIST_DIR/index.html"

METADATA_DIR="${RUNNER_TEMP:-/home/runner/work/_temp}/omgithub-web"
mkdir -p "$METADATA_DIR"
printf '{"project":"%s","directory":"%s"}\n' "$PROJECT_DIR" "$DIST_DIR" > "$METADATA_DIR/deployment-output.json"

exec /usr/bin/time -p python3 -m http.server "$PORT" --bind 0.0.0.0 --directory "$DIST_DIR"
