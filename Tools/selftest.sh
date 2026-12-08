#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
OUT="$(mktemp -d)/selftest"
swiftc -O ChessTutor/Engine/*.swift ChessTutor/Content/*.swift Tools/SelfTest/main.swift -o "$OUT"
"$OUT"
