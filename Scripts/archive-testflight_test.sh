#!/bin/sh
# Tests of Scripts/archive-testflight.sh over a stub `xcodebuild`: with both variables set it runs
# one ad hoc signed Release archive of the app with the build number, from the repository root; a
# missing archive path or a build number that is not a whole number exits 64 without xcodebuild.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0
usage_exit=64

fail() {
    echo "FAIL: $1" >&2
    failures=$((failures + 1))
}

# The stub `xcodebuild`, first on PATH: writes its working directory and arguments, one per line.
mkdir -p "$work/bin"
cat > "$work/bin/xcodebuild" <<'STUB'
#!/bin/sh
pwd > "$STUB_CALL"
printf '%s\n' "$@" >> "$STUB_CALL"
STUB
chmod +x "$work/bin/xcodebuild"
export PATH="$work/bin:$PATH" STUB_CALL="$work/call"

expected() {
    printf '%s\n' "$root" archive -quiet -project Solitaire.xcodeproj -scheme Solitaire \
        -configuration Release -destination 'generic/platform=iOS' \
        -derivedDataPath "$root/build/DerivedData" -archivePath "$work/Solitaire.xcarchive" \
        CURRENT_PROJECT_VERSION=10042 CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual \
        AD_HOC_CODE_SIGNING_ALLOWED=YES DEVELOPMENT_TEAM= PROVISIONING_PROFILE_SPECIFIER=
}

# Run from another directory, so the test sees the script move to the repository root.
rm -f "$work/call"
status=0
(cd "$work" && MACTEST_ARCHIVE_PATH="$work/Solitaire.xcarchive" MACTEST_BUILD_NUMBER=10042 \
    "$here/archive-testflight.sh") || status=$?
if [ "$status" -ne 0 ]; then
    fail "the archive exits $status"
elif [ "$(cat "$work/call")" != "$(expected)" ]; then
    fail "the archive runs with: $(cat "$work/call")"
fi

# refused <case> <expected message> <env assignments...>: exits 64 with the message, no xcodebuild.
refused() {
    name=$1
    message=$2
    shift 2
    rm -f "$work/call"
    status=0
    out=$(env -u MACTEST_ARCHIVE_PATH -u MACTEST_BUILD_NUMBER "$@" "$here/archive-testflight.sh" 2>&1) ||
        status=$?
    [ "$status" -eq "$usage_exit" ] || fail "$name: exits $status"
    [ "$out" = "$message" ] || fail "$name: says '$out'"
    [ ! -e "$work/call" ] || fail "$name: ran xcodebuild"
}

refused "no archive path" "MACTEST_ARCHIVE_PATH is not set (mactest run testflight sets it)" \
    MACTEST_BUILD_NUMBER=10042
refused "an empty archive path" "MACTEST_ARCHIVE_PATH is not set (mactest run testflight sets it)" \
    MACTEST_ARCHIVE_PATH= MACTEST_BUILD_NUMBER=10042
refused "no build number" "MACTEST_BUILD_NUMBER is not a whole number: ''" \
    MACTEST_ARCHIVE_PATH="$work/Solitaire.xcarchive"
refused "a build number with a dot" "MACTEST_BUILD_NUMBER is not a whole number: '4.2'" \
    MACTEST_ARCHIVE_PATH="$work/Solitaire.xcarchive" MACTEST_BUILD_NUMBER=4.2
refused "a negative build number" "MACTEST_BUILD_NUMBER is not a whole number: '-1'" \
    MACTEST_ARCHIVE_PATH="$work/Solitaire.xcarchive" MACTEST_BUILD_NUMBER=-1

if [ "$failures" -gt 0 ]; then
    echo "$failures failure(s)" >&2
    exit 1
fi
echo "archive-testflight: all tests passed"
