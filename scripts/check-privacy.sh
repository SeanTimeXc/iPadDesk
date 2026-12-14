#!/bin/sh
# Guard against committing local pairing data and common credential formats.
# Print only file names. This is a small regression check, not a full secret scanner.
set -eu
export LC_ALL=C
cd "$(dirname "$0")/.."
if grep -Eq '<key>(TargetName|USBKey|DisplayDigest|Pair|Paused)</key>' Resources/Info.plist; then
    echo "The application manifest must not contain user preferences." >&2
    exit 1
fi
markers='(/Users/|/private/var/folders/|-{5}BEGIN [A-Z ]*PRIVATE KEY-{5}|github_pat_|gh[pousr]_[[:alnum:]]{30,}|[[:xdigit:]]{8}-[[:xdigit:]]{16}|[[:xdigit:]]{8}-([[:xdigit:]]{4}-){3}[[:xdigit:]]{12}|[[:alnum:]+/]{43}=)'
if grep -Erl "$markers" Sources Tests Resources; then
    echo "Inspect possible local identifiers or credentials before publishing." >&2
    exit 1
else
    result=$?
    [ "$result" -eq 1 ] || exit "$result"
fi
