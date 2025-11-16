#!/bin/bash

set -euo pipefail
cd frontend
if [ -f package-lock.json ]; then npm ci; else npm install --no-audit --no-fund; fi
npm run build
test -f dist/frontend/index.html
