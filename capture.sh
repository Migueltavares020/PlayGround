#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?CAPTURE_URL is required}"
: "${CAPTURE_DIR:?CAPTURE_DIR is required}"
: "${RUNTIME_DIR:?RUNTIME_DIR is required}"

run() { /usr/bin/time -p "$@"; }

run env PROJECT_DIR="$PROJECT_DIR" CAPTURE_URL="$CAPTURE_URL" CAPTURE_DIR="$CAPTURE_DIR" \
  node -e 'const path=require("node:path");const project=path.resolve(process.env.PROJECT_DIR),output=path.resolve(process.env.CAPTURE_DIR);if(!/^https?:\/\//i.test(process.env.CAPTURE_URL))throw Error("CAPTURE_URL must be an HTTP(S) URL");if(output===project||output.startsWith(project+path.sep))throw Error("CAPTURE_DIR must be outside the project source tree");'
run mkdir -p "$CAPTURE_DIR"

# The runtime capture runner opens the supplied URL verbatim, waits for rendered
# content, saves desktop/mobile evidence, and always closes its own Chromium.
export CAPTURE_STRICT=1
run node "$RUNTIME_DIR/scripts/default-capture.mjs"
