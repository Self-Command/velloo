#!/bin/sh
set -eu

PROJECT_DIR="${VELLOO_PROJECT_DIR:-/data}"
CANVAS_PORT="${VELLOO_PORT:-4400}"

mkdir -p "$PROJECT_DIR"

if [ ! -f "$PROJECT_DIR/velloo.json" ]; then
  echo "velloo: initializing project in $PROJECT_DIR"
  velloo init "$PROJECT_DIR" \
    --nonInteractive \
    --no-connect \
    --start=sample \
    --library=none \
    --name=Velloo
fi

export VELLOO_KEEP_ALIVE="${VELLOO_KEEP_ALIVE:-1}"
export VELLOO_DISABLE_UPDATE_CHECK="${VELLOO_DISABLE_UPDATE_CHECK:-1}"

exec velloo __daemon "$PROJECT_DIR/velloo" --port "$CANVAS_PORT" --host 127.0.0.1

