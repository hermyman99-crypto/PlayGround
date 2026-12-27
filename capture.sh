#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to an evidence directory outside the project}"
RUNTIME_DIR="${RUNTIME_DIR:-/home/runner/work/_temp/omgithub-runtime}"
export RUNTIME_DIR

/usr/bin/time -p node - "$PROJECT_DIR" "$CAPTURE_URL" "$CAPTURE_DIR" <<'NODE'
const path = require('node:path');
const [projectArg, urlArg, outputArg] = process.argv.slice(2);
const project = path.resolve(projectArg), output = path.resolve(outputArg);
let parsed;
try { parsed = new URL(urlArg); } catch { throw new Error('CAPTURE_URL must be an absolute URL.'); }
if (!['http:', 'https:'].includes(parsed.protocol)) throw new Error('CAPTURE_URL must use HTTP or HTTPS.');
if (output === project || output.startsWith(project + path.sep)) throw new Error('CAPTURE_DIR must be outside the project source.');
NODE

# default-capture opens CAPTURE_URL verbatim, waits for #game and loaded fonts,
# saves desktop/mobile PNGs, and closes only the browser it launched.
/usr/bin/time -p env CAPTURE_READY_SELECTOR='#game' CAPTURE_STRICT=1 \
  node "$RUNTIME_DIR/scripts/default-capture.mjs"
