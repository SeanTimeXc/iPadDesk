SHELL := /bin/sh
BUILD := build
APP := $(BUILD)/iPadDesk.app
CFLAGS := -fobjc-arc -Wall -Wextra -Werror -Wno-unused-parameter -ISources
LIBS := -framework Foundation -framework AppKit -framework CoreGraphics -framework IOKit
SOURCES := $(wildcard Sources/*.[hm])
STRINGS := $(wildcard Resources/*.lproj/Localizable.strings)
CC := /usr/bin/clang

.PHONY: all build test check install clean
all: check
check: test build

$(BUILD)/%: Tests/%.m $(SOURCES) Makefile
	mkdir -p "$(@D)"
	$(CC) $(CFLAGS) -Wno-unused-function $(LIBS) "$<" -o "$@"

test: $(BUILD)/Tests $(BUILD)/SessionTests
	./$(BUILD)/Tests
	./$(BUILD)/SessionTests
	/usr/bin/plutil -lint Resources/Info.plist $(STRINGS)
	/bin/sh scripts/check-locales.sh
	/bin/sh scripts/check-privacy.sh
	python3 -B Tests/PrivacyTests.py

build: $(APP)/Contents/_CodeSignature/CodeResources
	/usr/bin/codesign --verify --strict "$(APP)"

$(APP)/Contents/_CodeSignature/CodeResources: $(SOURCES) Resources/Info.plist $(STRINGS) Makefile
	mkdir -p "$(APP)/Contents/MacOS" "$(APP)/Contents/Resources"
	$(CC) $(CFLAGS) -Os $(LIBS) Sources/Desk.m -o "$(APP)/Contents/MacOS/iPadDesk"
	cp Resources/Info.plist "$(APP)/Contents/"
	cp -R Resources/*.lproj "$(APP)/Contents/Resources/"
	/usr/bin/codesign --force --sign - --options runtime --timestamp=none "$(APP)"

install: check
	@mkdir -p "$$HOME/Applications"
	@test ! -e "$$HOME/Applications/iPadDesk.app" && test ! -L "$$HOME/Applications/iPadDesk.app" || { echo "Move the previous iPadDesk.app aside first."; exit 1; }
	/usr/bin/ditto "$(APP)" "$$HOME/Applications/iPadDesk.app"
	/usr/bin/codesign --verify --strict "$$HOME/Applications/iPadDesk.app"

clean:
	rm -rf ./build
