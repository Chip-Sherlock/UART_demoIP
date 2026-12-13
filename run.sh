#!/usr/bin/env bash
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if command -v python3 &>/dev/null; then
    exec python3 "$DIR/check_mutant.py" "$@"
elif command -v python &>/dev/null; then
    exec python "$DIR/check_mutant.py" "$@"
else
    echo "Error: Python is not installed or not in PATH." >&2
    exit 1
fi
