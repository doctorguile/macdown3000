# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**MacDown 3000** is an open source Markdown editor for macOS, released under the MIT License. It's a continuation of the original MacDown project, built using Objective-C and Cocoa frameworks.

- **Language:** Objective-C
- **Platform:** macOS 11.0+ (Big Sur and later)
- **Build System:** Xcode, CocoaPods (managed via Bundler)

## Build Commands

### Initial Setup
```bash
./setup.sh
```
Or manually:
```bash
git submodule update --init --recursive
bundle install
bundle exec pod install
make -C Dependency/peg-markdown-highlight
```

Open `MacDown 3000.xcworkspace` (not the `.xcodeproj`) in Xcode.

### Building
```bash
xcodebuild -workspace "MacDown 3000.xcworkspace" -scheme MacDown -configuration Debug
```

### Running Tests
```bash
xcodebuild test -workspace "MacDown 3000.xcworkspace" -scheme MacDown
```

Tests only run on macOS. CI uses GitHub Actions with macOS runners.

### Regenerating Golden Test Files
When markdown rendering behavior changes intentionally:
```bash
./scripts/regenerate-golden-files.sh
```
This enables `REGENERATE_GOLDEN_FILES` in test files, runs tests to regenerate expected HTML outputs, copies them to `MacDownTests/Fixtures/`, then runs tests again to verify.

## Architecture

### Source Code Structure (`MacDown/Code/`)

| Directory | Purpose |
|-----------|---------|
| `Application/` | App delegate (`MPMainController`), toolbar, export panel |
| `Document/` | Core document model - `MPDocument` (NSDocument subclass), `MPRenderer` (Markdown→HTML), `MPAsset` |
| `Preferences/` | Preferences system - `MPPreferences` (PAPreferences subclass), preference view controllers |
| `View/` | Custom views - `MPEditorView`, `MPDocumentSplitView` |
| `Extension/` | Category extensions for NSString, NSColor, NSTextView, WebView, hoedown patches |
| `Utility/` | Helpers - `MPMathJaxListener`, `FileURLInlining`, `MPAutosaving` |

### Key Classes

- **MPDocument** (`Document/MPDocument.h`): Main document class. Holds markdown source, manages editor/preview visibility, produces HTML output.
- **MPRenderer** (`Document/MPRenderer.h`): Converts Markdown to HTML using Hoedown. Supports syntax highlighting (Prism), MathJax, Mermaid, Graphviz. Uses delegate pattern for rendering options.
- **MPPreferences** (`Preferences/MPPreferences.h`): Centralized preferences using PAPreferences. Exposes all editor, markdown extension, and HTML rendering options as properties.
- **MPMainController** (`Application/MPMainController.h`): App delegate. Holds shared preferences instance.

### Dependencies

**CocoaPods (in `Podfile`):**
- `hoedown` - Markdown→HTML rendering
- `MASPreferences` - Preferences window
- `PAPreferences` - Preferences storage
- `handlebars-objc` - HTML templating
- `LibYAML` - Jekyll front-matter parsing

**Submodules (in `Dependency/`):**
- `peg-markdown-highlight` - Editor syntax highlighting (requires `make` to build)
- `prism` - Code block syntax highlighting in preview

## Testing

Tests are in `MacDownTests/`. Key test classes:
- `MPMarkdownRenderingTests` - Markdown→HTML rendering with golden file comparisons
- `MPSyntaxHighlightingTests` - Prism code highlighting
- `MPMathJaxRenderingTests` - LaTeX math rendering
- `MPDocumentLifecycleTests` - Document open/save/close
- `MPScrollSyncTests` - Editor↔preview scroll synchronization

Fixtures are in `MacDownTests/Fixtures/` - `.md` source files with corresponding `.html` expected outputs.

## Coding Style

- **80-column rule** for all code
- **Allman brace style** (braces on separate lines)
- **4 spaces** for indentation (no tabs)
- Prefer implicit boolean conversion (`if (str.length)` not `if (str.length != 0)`)
- Multi-line conditions: logical operators at start of line

## Git Conventions

- **DO NOT** add "Co-authored-by:" trailers
- Use "Related to #123" (not "Fixes #123" or "Closes #123") in commit messages
- Branch names: `claude/<description>-<session-id>`
- Commit message first line max 72 characters

## GitHub CLI

On macOS, use `gh` directly. On Linux CI, use `/tmp/gh/bin/gh`.

```bash
# View issue
gh issue view 123 --repo schuyler/macdown3000

# Create PR
gh pr create --repo schuyler/macdown3000 --base main --title "Title" --body "Description"

# Monitor CI
gh run list --repo schuyler/macdown3000 --branch my-branch
gh run watch $RUN_ID --repo schuyler/macdown3000
```

## Network Retry Policy

For git and GitHub API calls: retry up to 4 times with exponential backoff (2s, 4s, 8s, 16s).
