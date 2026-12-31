APP = Focus Border.app
APPDIR ?= $(HOME)/Applications
BIN = focus-border

.PHONY: build icon test install uninstall clean

build:
	swift build -c release
	rm -rf ".build/$(APP)"
	mkdir -p ".build/$(APP)/Contents/MacOS" ".build/$(APP)/Contents/Resources"
	cp Info.plist ".build/$(APP)/Contents/"
	cp Resources/AppIcon.icns ".build/$(APP)/Contents/Resources/"
	cp "$$(swift build -c release --show-bin-path)/$(BIN)" ".build/$(APP)/Contents/MacOS/"
	codesign --force --sign - ".build/$(APP)"

# Rebuilds AppIcon.icns from AppIcon.svg. The 16 and 32 pixel sizes are left out on purpose: with them,
# macOS puts the icon on a grey plate at small sizes on non-Retina displays.
icon:
	mkdir -p .build/AppIcon.iconset
	set -e; for size in 128 256 512; do \
		sips -s format png -z $$size $$size Resources/AppIcon.svg \
			--out .build/AppIcon.iconset/icon_$${size}x$${size}.png; \
		sips -s format png -z $$((size * 2)) $$((size * 2)) Resources/AppIcon.svg \
			--out .build/AppIcon.iconset/icon_$${size}x$${size}@2x.png; \
	done
	iconutil -c icns .build/AppIcon.iconset -o Resources/AppIcon.icns

test:
	swift test

install: build
	mkdir -p "$(APPDIR)"
	-pkill -x $(BIN)
	rm -rf "$(APPDIR)/$(APP)"
	cp -R ".build/$(APP)" "$(APPDIR)/"
	open "$(APPDIR)/$(APP)"

uninstall:
	-pkill -x $(BIN)
	rm -rf "$(APPDIR)/$(APP)"

clean:
	rm -rf .build
