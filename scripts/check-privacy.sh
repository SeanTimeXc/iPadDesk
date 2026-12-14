#!/bin/sh
# Print only reason codes and object prefixes, never matching values or paths.
set -eu
cd "$(dirname "$0")/.."
exec python3 -B scripts/privacy.py "$@"
