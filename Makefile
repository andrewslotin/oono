SIGN_IDENTITY ?= Apple Development
RELEASE_IDENTITY ?= Developer ID Application
NOTARY_PROFILE ?= oono
CODESIGN_FLAGS ?=

VERSION := $(shell plutil -extract CFBundleShortVersionString raw Resources/Info.plist)
SWIFT_BUILD := swift build -c release --arch arm64 --arch x86_64

APP := build/Oono.app
ICON := build/AppIcon.icns
ICONSET := build/AppIcon.iconset
DMG := build/Oono-$(VERSION).dmg
DMG_ROOT := build/dmg

.PHONY: build test app install dmg notarize check-identity check-notary

build:
	$(SWIFT_BUILD)

test:
	swift test

check-identity:
	@test "$(SIGN_IDENTITY)" = "-" \
		|| security find-identity -v -p codesigning | grep -qF "$(SIGN_IDENTITY)" \
		|| { echo "No valid '$(SIGN_IDENTITY)' certificate found. Create one in Xcode > Settings > Accounts > Manage Certificates."; exit 1; }

check-notary:
	@xcrun notarytool history --keychain-profile "$(NOTARY_PROFILE)" > /dev/null \
		|| { echo "Can't use the notary profile '$(NOTARY_PROFILE)'. See Release in README.md."; exit 1; }

$(ICON): Resources/AppIcon.svg
	mkdir -p $(ICONSET)
	for size in 16 32 128 256 512; do \
		sips -s format png -z $$size $$size $< --out $(ICONSET)/icon_$${size}x$${size}.png \
		&& sips -s format png -z $$((size * 2)) $$((size * 2)) $< --out $(ICONSET)/icon_$${size}x$${size}@2x.png \
		|| exit 1; \
	done > /dev/null
	iconutil -c icns $(ICONSET) -o $@

app: check-identity build $(ICON)
	mkdir -p $(APP)/Contents/MacOS $(APP)/Contents/Resources
	cp Resources/Info.plist $(APP)/Contents/Info.plist
	cp $(ICON) $(APP)/Contents/Resources/AppIcon.icns
	cp "$$($(SWIFT_BUILD) --show-bin-path)/Oono" $(APP)/Contents/MacOS/Oono
	codesign --force $(CODESIGN_FLAGS) --sign "$(SIGN_IDENTITY)" $(APP)

install: app
	-pkill -x Oono
	ditto $(APP) /Applications/Oono.app
	open /Applications/Oono.app

dmg:
	$(MAKE) app SIGN_IDENTITY="$(RELEASE_IDENTITY)" CODESIGN_FLAGS="--options runtime --timestamp"
	mkdir -p $(DMG_ROOT)
	ditto $(APP) $(DMG_ROOT)/Oono.app
	ln -sfn /Applications $(DMG_ROOT)/Applications
	hdiutil create -volname Oono -srcfolder $(DMG_ROOT) -format UDZO -ov $(DMG)
	codesign --force --timestamp --sign "$(RELEASE_IDENTITY)" $(DMG)

# Uploads the existing DMG. Run `make dmg` first.
notarize: check-notary
	xcrun notarytool submit $(DMG) --keychain-profile "$(NOTARY_PROFILE)" --wait
	xcrun stapler staple $(DMG)
	xcrun stapler validate $(DMG)
