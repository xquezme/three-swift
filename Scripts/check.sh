#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
swift build -Xswiftc -warnings-as-errors
swift test
swift Scripts/check-package.swift
swift Scripts/check-public-text.swift
swift Scripts/check-docs.swift
swift Scripts/check-skill-coverage.swift
swift Scripts/check-api-parity.swift
echo "ALL CHECKS PASSED"
