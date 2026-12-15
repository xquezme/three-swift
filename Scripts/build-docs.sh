#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
npm --prefix website ci
npm --prefix website run build
