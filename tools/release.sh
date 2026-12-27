#!/bin/bash
# Builds and signs for TestFlight: tools/release.sh build   ->  build/export/Kilat.ipa
# Then sends it:                  tools/release.sh upload  (ASC_KEY_ID and ASC_ISSUER_ID set)
# The App Store profiles named below must be installed.
set -e
cd "$(dirname "$0")/.."
if [ "$1" = upload ]; then
  exec xcrun altool --upload-app -f build/export/Kilat.ipa -t ios --apiKey "$ASC_KEY_ID" --apiIssuer "$ASC_ISSUER_ID"
fi
N=$(date -u +%Y%m%d%H%M)
mkdir -p build
xcodegen -q
xcodebuild archive -project Kilat.xcodeproj -scheme Kilat -configuration Release -destination generic/platform=iOS \
  -derivedDataPath build/dev -archivePath build/Kilat.xcarchive CURRENT_PROJECT_VERSION="$N" CODE_SIGNING_ALLOWED=NO -quiet
cat > build/export.plist <<P
<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict>
<key>method</key><string>app-store-connect</string><key>teamID</key><string>F6Q6UFUK69</string>
<key>signingStyle</key><string>manual</string><key>signingCertificate</key><string>Apple Distribution</string>
<key>provisioningProfiles</key><dict>
<key>com.joyodigitama.kilat</key><string>com.joyodigitama.kilat appstore 3QRYPCWHBM</string>
<key>com.joyodigitama.kilat.widget</key><string>com.joyodigitama.kilat.widget appstore 3QRYPCWHBM</string></dict>
<key>manageAppVersionAndBuildNumber</key><false/></dict></plist>
P
rm -rf build/export
xcodebuild -exportArchive -archivePath build/Kilat.xcarchive -exportOptionsPlist build/export.plist -exportPath build/export -quiet
echo "build $N"
