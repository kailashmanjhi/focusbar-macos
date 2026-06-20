#!/bin/bash
set -e

echo "=== Starting FocusBar Build Process via SPM ==="

# Clean any previous builds
echo "Cleaning old build files..."
rm -rf FocusBar.app

# Create app bundle directories
echo "Creating bundle structure..."
mkdir -p FocusBar.app/Contents/MacOS

# Compile using Swift Package Manager
echo "Compiling FocusBar executable..."
DEVELOPER_DIR=/Applications/Xcode-beta.app/Contents/Developer swift build -c release

# Copy the compiled binary
echo "Copying binary to bundle..."
cp .build/release/FocusBar FocusBar.app/Contents/MacOS/FocusBar

# Create Info.plist
echo "Writing Info.plist..."
cat <<EOF > FocusBar.app/Contents/Info.plist
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>FocusBar</string>
    <key>CFBundleIdentifier</key>
    <string>com.focusbar.FocusBar</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>FocusBar</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSBackgroundOnly</key>
    <false/>
</dict>
</plist>
EOF

# Make application executable
chmod +x FocusBar.app/Contents/MacOS/FocusBar

echo "=== Build Completed Successfully! FocusBar.app generated. ==="
