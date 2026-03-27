#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT_PATH="$ROOT_DIR/AuraSnap.xcodeproj"
SCHEME="AuraSnap"
CONFIGURATION="${AURASNAP_CONFIGURATION:-Release}"
DERIVED_DATA_PATH="${AURASNAP_DERIVED_DATA_PATH:-$ROOT_DIR/.build/derived-data}"
OUTPUT_DIR="${AURASNAP_OUTPUT_DIR:-$ROOT_DIR/dist}"
APP_NAME="AuraSnap"
DMG_NAME="${AURASNAP_DMG_NAME:-${APP_NAME}-macOS.dmg}"
VOLUME_NAME="${AURASNAP_VOLUME_NAME:-AuraSnap}"
PRODUCT_APP_PATH="$DERIVED_DATA_PATH/Build/Products/$CONFIGURATION/$APP_NAME.app"
DEVELOPER_DIR_PATH="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
STAGING_ROOT="$ROOT_DIR/.build/dmg-staging"
STAGING_DIR="$STAGING_ROOT/$APP_NAME"

build_args=(
  xcodebuild
  -project "$PROJECT_PATH"
  -scheme "$SCHEME"
  -configuration "$CONFIGURATION"
  -derivedDataPath "$DERIVED_DATA_PATH"
  build
)

if [[ "${AURASNAP_UNSIGNED:-0}" == "1" ]]; then
  build_args+=(
    CODE_SIGNING_ALLOWED=NO
    CODE_SIGNING_REQUIRED=NO
    CODE_SIGN_IDENTITY=
  )
fi

echo "Packaging $APP_NAME ($CONFIGURATION)"
echo "Developer directory: $DEVELOPER_DIR_PATH"
echo "Derived data: $DERIVED_DATA_PATH"

rm -rf "$OUTPUT_DIR"
mkdir -p "$OUTPUT_DIR"
rm -rf "$STAGING_ROOT"
mkdir -p "$STAGING_DIR"

export DEVELOPER_DIR="$DEVELOPER_DIR_PATH"
"${build_args[@]}"

if [[ ! -d "$PRODUCT_APP_PATH" ]]; then
  echo "Expected app bundle not found at $PRODUCT_APP_PATH" >&2
  exit 1
fi

/usr/bin/ditto "$PRODUCT_APP_PATH" "$STAGING_DIR/$APP_NAME.app"
ln -s /Applications "$STAGING_DIR/Applications"

/usr/bin/hdiutil create \
  -volname "$VOLUME_NAME" \
  -srcfolder "$STAGING_DIR" \
  -ov \
  -format UDZO \
  "$OUTPUT_DIR/$DMG_NAME" >/dev/null

rm -rf "$STAGING_ROOT"

echo "Created package:"
echo "  $OUTPUT_DIR/$DMG_NAME"
