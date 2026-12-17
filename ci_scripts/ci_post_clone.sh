#!/bin/sh

set -e

echo "========================================="
echo ">>> CI Post Clone Script Started"
echo "========================================="

cd "$(dirname "$0")/.." || exit 1
echo ">>> Project root: $(pwd)"

WORKSPACE="MOSS.xcworkspace"
PACKAGE_RESOLVED="$WORKSPACE/xcshareddata/swiftpm/Package.resolved"

if [ ! -d "$WORKSPACE" ]; then
    echo "ERROR: $WORKSPACE not found"
    exit 1
fi

if [ ! -f "$PACKAGE_RESOLVED" ]; then
    echo "ERROR: $PACKAGE_RESOLVED not found"
    exit 1
fi

if [ "${CI_XCODE_CLOUD:-}" = "TRUE" ]; then
    # Xcode Cloud cannot display the interactive Package Plugin trust prompt.
    # Package.resolved pins the reviewed SwiftLint plugin revision used by the build.
    defaults write com.apple.dt.Xcode IDESkipPackagePluginFingerprintValidatation -bool YES
    echo "Swift Package Plugin validation is configured for unattended Xcode Cloud builds."
fi

echo "Workspace and Swift Package lock file are ready."
echo "========================================="
echo ">>> CI Post Clone Script Completed"
echo "========================================="
