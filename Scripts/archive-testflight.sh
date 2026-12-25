#!/bin/sh
# Archives the app (scheme Solitaire, Release, any iOS device) for mactest's TestFlight upload, at
# $MACTEST_ARCHIVE_PATH with build number $MACTEST_BUILD_NUMBER: `mactest run testflight` sets both,
# then uploads the archive (internal testers only) from a second VM that holds the App Store Connect
# key. Signed ad hoc, without the project's team: this VM has no Apple credentials, and the ad hoc
# signature keeps the entitlements the upload VM re-signs with cloud-managed signing. Xcode refuses
# ad hoc signing for an iOS SDK ("Ad Hoc code signing is not allowed with SDK 'iOS ...'") unless
# AD_HOC_CODE_SIGNING_ALLOWED=YES is passed. The upload refuses an archive whose CFBundleVersion is
# not the build number.
#
#   MACTEST_ARCHIVE_PATH=<dir>.xcarchive MACTEST_BUILD_NUMBER=<n> Scripts/archive-testflight.sh
set -eu

# What a missing or malformed variable exits with (sysexits' EX_USAGE).
usage_exit=64

root=$(cd "$(dirname "$0")/.." && pwd)

[ -n "${MACTEST_ARCHIVE_PATH:-}" ] || {
    echo "MACTEST_ARCHIVE_PATH is not set (mactest run testflight sets it)" >&2
    exit "$usage_exit"
}
case ${MACTEST_BUILD_NUMBER:-} in
    '' | *[!0-9]*)
        echo "MACTEST_BUILD_NUMBER is not a whole number: '${MACTEST_BUILD_NUMBER:-}'" >&2
        exit "$usage_exit"
        ;;
esac

cd "$root"
exec xcodebuild archive -quiet -project Solitaire.xcodeproj -scheme Solitaire -configuration Release \
    -destination 'generic/platform=iOS' -derivedDataPath "$root/build/DerivedData" \
    -archivePath "$MACTEST_ARCHIVE_PATH" \
    CURRENT_PROJECT_VERSION="$MACTEST_BUILD_NUMBER" \
    CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual AD_HOC_CODE_SIGNING_ALLOWED=YES DEVELOPMENT_TEAM= \
    PROVISIONING_PROFILE_SPECIFIER=
