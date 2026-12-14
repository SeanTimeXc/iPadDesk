#!/bin/bash
# Package a fresh export of a release tag. No installed apps or user preferences are inputs.
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")/.."
tag=${1:?Usage: bash scripts/package-dmg.sh vX.Y.Z}
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo 'Expected vX.Y.Z' >&2; exit 2; }
commit=$(git rev-parse --verify "refs/tags/$tag^{commit}")
git merge-base --is-ancestor "$commit" HEAD
name="iPadDesk-${tag#v}-universal.dmg"
root=$PWD
work=$(mktemp -d)
mount="$work/mounted"
attached=0
cleanup() {
    cd "$root"
    if [[ "$attached" == 1 ]]; then
        hdiutil detach "$mount" -quiet || return 1
    fi
    rm -rf "$work"
}
trap cleanup EXIT
mkdir "$work/source" "$work/image" "$mount" "$work/install"
git archive "$commit" Makefile Resources Sources Tests scripts LICENSE | tar -xf - -C "$work/source"
cd "$work/source"
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Resources/Info.plist)
[[ "v$version" == "$tag" ]] || { echo 'Tag and bundle version disagree' >&2; exit 1; }
printf 'Source %s, version %s\n' "$commit" "$version"
make test
/bin/sh "$root/scripts/check-privacy.sh"
make build CFLAGS='-fobjc-arc -Wall -Wextra -Werror -Wno-unused-parameter -ISources -arch arm64 -arch x86_64 -mmacosx-version-min=13.0'
app=iPadDesk.app
ditto --noextattr --norsrc --noacl "build/$app" "$work/image/$app"
ln -s /Applications "$work/image/Applications"
cat LICENSE > "$work/image/LICENSE.txt"
cat "$root/Resources/Install.txt" > "$work/image/Install.txt"

verify_app() {
    local bundle=$1
    local exe="$bundle/Contents/MacOS/iPadDesk"
    test -x "$exe"
    lipo "$exe" -verify_arch arm64 x86_64
    lipo -archs "$exe"
    codesign --verify --strict --all-architectures --verbose=2 "$bundle"
    cmp Resources/Info.plist "$bundle/Contents/Info.plist"
    for lang in en zh-Hans; do
        cmp "Resources/$lang.lproj/Localizable.strings" "$bundle/Contents/Resources/$lang.lproj/Localizable.strings"
    done
    diff -rq "build/$app" "$bundle"
}
verify_app "$work/image/$app"
python3 "$root/scripts/check-package.py" "$work/image"
if [[ ${2:-} == "--stage-only" ]]; then exit 0; fi
cd "$work"
# Populate a blank HFS+ volume explicitly. Hybrid image creation can add
# FinderInfo to localized strings and invalidate a normally copied bundle.
echo "Creating a blank HFS+ volume"
hdiutil create -size 32m -fs HFS+ -layout SPUD -type UDIF -volname iPadDesk "$work/stage.dmg"
hdiutil attach -nobrowse -noautoopen -mountpoint "$mount" "$work/stage.dmg"
attached=1
ditto --noextattr --norsrc --noacl "$work/image/$app" "$mount/$app"
ln -s /Applications "$mount/Applications"
cat "$work/image/Install.txt" > "$mount/Install.txt"
cat "$work/image/LICENSE.txt" > "$mount/LICENSE.txt"
codesign --verify --strict --all-architectures "$mount/$app"
hdiutil detach "$mount"
attached=0
mkdir -p "$mount"
hdiutil convert "$work/stage.dmg" -format UDZO -o "$work/$name"
hdiutil verify "$work/$name"
echo "Mounting read-only for inspection"
hdiutil attach -readonly -nobrowse -noautoopen -mountpoint "$mount" "$work/$name"
attached=1
python3 "$root/scripts/check-package.py" "$mount"
cmp "$work/image/Install.txt" "$mount/Install.txt"
cmp "$work/image/LICENSE.txt" "$mount/LICENSE.txt"
ditto "$mount/$app" "$work/install/$app"
cd "$work/source"
verify_app "$work/install/$app"
hdiutil detach "$mount"
attached=0
cd "$root"
mkdir -p build/release
cp "$work/$name" "build/release/$name"
cd build/release
shasum -a 256 "$name" > "$name.sha256"
shasum -a 256 -c "$name.sha256"
cat "$name.sha256"
