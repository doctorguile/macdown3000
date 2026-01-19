# MacDown 3000 Makefile
# Targets for building and developing on Apple Silicon (M1/M2/M3) Macs

WORKSPACE = MacDown 3000.xcworkspace
SCHEME = MacDown
DERIVED_DATA = $(HOME)/Library/Developer/Xcode/DerivedData

.PHONY: all setup build build-release build-debug test clean help

all: build

# Setup development environment (requires nix)
setup:
	@echo "Setting up MacDown 3000 development environment..."
	nix develop --command bash -c "./setup.sh"

# Setup without nix (requires Ruby 3.2+ and bundler already installed)
setup-native:
	@echo "Setting up MacDown 3000 development environment..."
	./setup.sh

# Build for release (Apple Silicon)
build: build-release

build-release:
	@echo "Building MacDown 3000 (Release)..."
	xcodebuild -workspace "$(WORKSPACE)" -scheme $(SCHEME) \
		-configuration Release \
		-arch arm64 \
		build

# Build for debug (Apple Silicon)
build-debug:
	@echo "Building MacDown 3000 (Debug)..."
	xcodebuild -workspace "$(WORKSPACE)" -scheme $(SCHEME) \
		-configuration Debug \
		-arch arm64 \
		build

# Build universal binary (Apple Silicon + Intel)
build-universal:
	@echo "Building MacDown 3000 (Universal)..."
	xcodebuild -workspace "$(WORKSPACE)" -scheme $(SCHEME) \
		-configuration Release \
		-arch arm64 -arch x86_64 \
		build

# Run tests
test:
	@echo "Running tests..."
	xcodebuild test -workspace "$(WORKSPACE)" -scheme $(SCHEME)

# Clean build artifacts
clean:
	@echo "Cleaning build artifacts..."
	xcodebuild -workspace "$(WORKSPACE)" -scheme $(SCHEME) clean
	rm -rf $(DERIVED_DATA)/MacDown_3000-*

# Open the built app (Release)
run:
	@echo "Opening MacDown 3000..."
	@open "$$(find $(DERIVED_DATA) -name 'MacDown 3000.app' -path '*/Release/*' -type d | head -1)"

# Open the built app (Debug)
run-debug:
	@echo "Opening MacDown 3000 (Debug)..."
	@open "$$(find $(DERIVED_DATA) -name 'MacDown 3000.app' -path '*/Debug/*' -type d | head -1)"

# Enter nix development shell
shell:
	nix develop

help:
	@echo "MacDown 3000 Build Targets"
	@echo ""
	@echo "  make setup          - Setup dev environment (requires nix)"
	@echo "  make setup-native   - Setup dev environment (requires Ruby 3.2+)"
	@echo "  make build          - Build release for Apple Silicon"
	@echo "  make build-debug    - Build debug for Apple Silicon"
	@echo "  make build-universal- Build universal binary (ARM64 + x86_64)"
	@echo "  make test           - Run unit tests"
	@echo "  make clean          - Clean build artifacts"
	@echo "  make run            - Open the release build"
	@echo "  make run-debug      - Open the debug build"
	@echo "  make shell          - Enter nix development shell"
	@echo "  make help           - Show this help"
