SIGN_IDENTITY ?= Apple Development
APP := build/Uno.app

.PHONY: build test app install check-identity

build:
	swift build -c release

test:
	swift test

check-identity:
	@test "$(SIGN_IDENTITY)" = "-" \
		|| security find-identity -v -p codesigning | grep -qF "$(SIGN_IDENTITY)" \
		|| { echo "No '$(SIGN_IDENTITY)' certificate found. Create one in Xcode > Settings > Accounts > Manage Certificates."; exit 1; }

app: check-identity build
	mkdir -p $(APP)/Contents/MacOS
	cp Resources/Info.plist $(APP)/Contents/Info.plist
	cp "$$(swift build -c release --show-bin-path)/Uno" $(APP)/Contents/MacOS/Uno
	codesign --force --sign "$(SIGN_IDENTITY)" $(APP)

install: app
	-pkill -x Uno
	ditto $(APP) /Applications/Uno.app
	open /Applications/Uno.app
