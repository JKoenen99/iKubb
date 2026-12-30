#!/usr/bin/env bash
# Build Kaato for the App Store and send it to TestFlight.
#
#   tool/testflight.sh              check, build, sign, then ask before
#                                   uploading to App Store Connect
#   tool/testflight.sh --check      only check that this Mac is ready
#   tool/testflight.sh --no-upload  build and sign an .ipa, upload nothing
#   tool/testflight.sh --yes        upload without asking
#   tool/testflight.sh --team ID    sign with this team instead of the one in
#                                   the Xcode project
#
# Builds exactly what is checked out, and only when that is a pushed commit,
# so every TestFlight build can be traced back through Settings.
# Needs a paid Apple Developer team in Xcode > Settings > Accounts, and an
# app record in App Store Connect. See docs/TESTFLIGHT.md.
# Written for the macOS default bash 3.2.
set -euo pipefail

cd "$(dirname "$0")/.."

# Same public values as tool/ios.sh and the web build.
SUPABASE_URL="https://cebkosufhtkddecfroij.supabase.co"
SUPABASE_ANON_KEY="sb_publishable_qaavkaafBNirBzeW9k3toA_FOi_Dx-d"

# App Store Connect refuses uploads built with an older Xcode.
MIN_XCODE=26

check_only=0
upload=1
yes=0
team=""
while [ $# -gt 0 ]; do
  case "$1" in
    --check) check_only=1 ;;
    --no-upload) upload=0 ;;
    --yes) yes=1 ;;
    --team) shift; team="${1:-}" ;;
    -h|--help) awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "$0"; exit 0 ;;
    *) echo "Unknown option: $1 (see tool/testflight.sh --help)" >&2; exit 2 ;;
  esac
  shift
done

say() { printf '\n\033[1m%s\033[0m\n' "$*"; }
fail() { printf '\n\033[31m%s\033[0m\n' "$*" >&2; exit 1; }

command -v flutter >/dev/null || fail "flutter is not on your PATH. See docs/IOS_DEVICE_TESTING.md, step 3."
command -v xcodebuild >/dev/null || fail "xcodebuild not found. Install Xcode from the App Store."

xcode="$(xcodebuild -version | sed -n 's/^Xcode \([0-9]*\).*/\1/p')"
[ "${xcode:-0}" -ge "$MIN_XCODE" ] ||
  fail "App Store Connect needs Xcode $MIN_XCODE or later; this Mac uses Xcode ${xcode:-unknown}. Update it in the App Store."

[ -z "$(git status --porcelain)" ] ||
  fail "There are local changes. Commit or stash them first, so the build matches a commit."
git fetch --quiet origin
[ -n "$(git branch -r --contains HEAD)" ] ||
  fail "This commit is not on GitHub yet. Push it first."

project="ios/Runner.xcodeproj/project.pbxproj"
[ -n "$team" ] || team="$(sed -n 's/.*DEVELOPMENT_TEAM = \([A-Z0-9]*\);.*/\1/p' "$project" | head -n 1)"
[ -n "$team" ] || fail "No signing team. Pass one with --team ID."

full="$(sed -n 's/^version: *//p' pubspec.yaml)"
version="${full%+*}"
build="${full#*+}"
sha="$(git rev-parse --short HEAD)"

say "Kaato $version ($build), commit $sha, branch $(git rev-parse --abbrev-ref HEAD), team $team, Xcode $xcode"
if [ "$check_only" -eq 1 ]; then
  echo "This Mac is ready to build. The team is only tested when signing."
  exit 0
fi

out="build/testflight"
archive="$out/Kaato.xcarchive"
rm -rf "$out"
mkdir -p "$out"

flutter pub get >/dev/null
# Writes the version and the dart-defines into the Xcode configuration;
# xcodebuild does the build itself, so the team can be overridden.
flutter build ios --release --config-only \
  "--dart-define=SUPABASE_URL=$SUPABASE_URL" \
  "--dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY" \
  "--dart-define=GIT_SHA=$sha"

say "Building the archive (this takes a few minutes)"
xcodebuild archive -quiet \
  -workspace ios/Runner.xcworkspace -scheme Runner -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$archive" \
  -allowProvisioningUpdates DEVELOPMENT_TEAM="$team" ||
  fail "The archive failed. If the message is about signing, see docs/TESTFLIGHT.md, 'Problemen'."

# $1 is the destination: "export" writes an .ipa, "upload" sends it to Apple.
export_archive() {
  cat > "$out/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>method</key>
	<string>app-store-connect</string>
	<key>destination</key>
	<string>$1</string>
	<key>signingStyle</key>
	<string>automatic</string>
	<key>teamID</key>
	<string>$team</string>
	<key>uploadSymbols</key>
	<true/>
	<key>manageAppVersionAndBuildNumber</key>
	<false/>
</dict>
</plist>
PLIST
  xcodebuild -exportArchive -archivePath "$archive" \
    -exportOptionsPlist "$out/ExportOptions.plist" \
    -exportPath "$out/$1" -allowProvisioningUpdates
}

say "Signing for the App Store"
export_archive export ||
  fail "Signing for the App Store failed. See docs/TESTFLIGHT.md, 'Problemen'."
say "Signed: $(ls "$out"/export/*.ipa)"

if [ "$upload" -eq 0 ]; then
  echo "Nothing was uploaded (--no-upload)."
  exit 0
fi
if [ "$yes" -eq 0 ]; then
  printf 'Upload Kaato %s (%s) to App Store Connect? Build number %s cannot be used again. [y/N] ' "$version" "$build" "$build"
  read -r answer
  case "$answer" in y|Y|j|J) ;; *) echo "Nothing was uploaded."; exit 0 ;; esac
fi

say "Uploading to App Store Connect"
export_archive upload || fail "The upload failed. See docs/TESTFLIGHT.md, 'Problemen'."
say "Uploaded Kaato $version ($build), commit $sha."
echo "Apple processes the build first; it then appears under TestFlight in App Store Connect."
