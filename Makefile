SIGN_IDENTITY ?= Apple Development
APP := build/Uno.app
ICON := build/AppIcon.icns
ICONSET := build/AppIcon.iconset

.PHONY: build test app install check-identity

build:
	swift build -c release

test:
	swift test

check-identity:
	@test "$(SIGN_IDENTITY)" = "-" \
		|| security find-identity -v -p codesigning | grep -qF "$(SIGN_IDENTITY)" \
		|| { echo "No '$(SIGN_IDENTITY)' certificate found. Create one in Xcode > Settings > Accounts > Manage Certificates."; exit 1; }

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
	cp "$$(swift build -c release --show-bin-path)/Uno" $(APP)/Contents/MacOS/Uno
	codesign --force --sign "$(SIGN_IDENTITY)" $(APP)

install: app
	-pkill -x Uno
	ditto $(APP) /Applications/Uno.app
	open /Applications/Uno.app
