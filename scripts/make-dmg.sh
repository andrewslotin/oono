#!/bin/sh
# Creates a DMG with a styled Finder window.
# Usage: make-dmg.sh <app> <output.dmg>
set -eu

APP=$1
DMG=$2
VOLUME=Oono
BACKGROUND=Resources/DMGBackground.svg
WORK=build/dmg-work
ROOT=build/dmg

if [ -e "/Volumes/$VOLUME" ]; then
	echo "Eject the '$VOLUME' disk image first." >&2
	exit 1
fi

mkdir -p "$WORK" "$ROOT/.background"

# One image with both the standard and Retina resolutions.
sips -s format png -z 440 600 "$BACKGROUND" --out "$WORK/background.png" > /dev/null
sips -s format png -z 880 1200 "$BACKGROUND" --out "$WORK/background@2x.png" > /dev/null
sips -s dpiWidth 144 -s dpiHeight 144 "$WORK/background@2x.png" > /dev/null
tiffutil -cathidpicheck "$WORK/background.png" "$WORK/background@2x.png" \
	-out "$ROOT/.background/background.tiff"

ditto "$APP" "$ROOT/$(basename "$APP")"
ln -sfn /Applications "$ROOT/Applications"

# Finder saves the window layout to the volume, so it needs a writable image first.
hdiutil create -volname "$VOLUME" -srcfolder "$ROOT" -fs HFS+ -format UDRW -size 20m \
	-ov "$WORK/writable.dmg"
hdiutil attach "$WORK/writable.dmg" -noautoopen
trap 'hdiutil detach "/Volumes/$VOLUME"' EXIT

osascript - "$VOLUME" "$(basename "$APP")" <<'EOF'
on run {volumeName, appName}
	tell application "Finder"
		tell disk volumeName
			open
			set theWindow to container window
			set current view of theWindow to icon view
			set toolbar visible of theWindow to false
			set statusbar visible of theWindow to false
			set bounds of theWindow to {200, 120, 800, 520}
			set theOptions to icon view options of theWindow
			set arrangement of theOptions to not arranged
			set icon size of theOptions to 128
			set text size of theOptions to 13
			set background picture of theOptions to file ".background:background.tiff"
			set position of item appName to {150, 180}
			set position of item "Applications" to {450, 180}
			update without registering applications
			delay 2
			close
		end tell
	end tell
end run
EOF

sync
trap - EXIT
hdiutil detach "/Volumes/$VOLUME"
hdiutil convert "$WORK/writable.dmg" -format UDZO -ov -o "$DMG"
