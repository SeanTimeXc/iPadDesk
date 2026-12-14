#!/bin/sh
# Keys in the controller and both translations must be identical, including duplicates in the strings files.
set -eu
export LC_ALL=C
scratch=$(mktemp -d)
trap 'rm -f "$scratch/required" "$scratch/supplied"; rmdir "$scratch"' EXIT
grep -Eo 'L\(@"[a-z.]+"\)' Sources/Desk.m | cut -d '"' -f 2 | sort -u > "$scratch/required"
test -s "$scratch/required"
for language in en zh-Hans; do
    file="Resources/$language.lproj/Localizable.strings"
    cut -d '"' -f 2 "$file" | sort > "$scratch/supplied"
    diff -u "$scratch/required" "$scratch/supplied"
    grep -Eq '^"pair.details" = "[^%]*%@[^%]*";$' "$file"
done
