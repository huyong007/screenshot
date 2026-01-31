# ScreenshotApp

Small macOS screenshot utility with area capture, clipboard copy, and post-capture annotations.

## Quick Start

```bash
cd /Users/yonghu/code/screenshot
swift run ScreenshotApp
```

## Features
- Area selection capture (multi-screen)
- Copies capture to clipboard
- Pin window with arrow/rectangle annotations
- Menu bar control + global hotkey

## Tests
```bash
cd /Users/yonghu/code/screenshot
swift test
```

## Architecture Summary
- AppDelegate coordinates UI, capture, clipboard, and pin window
- OverlayWindowController + SelectionView implement drag selection
- PinWindowController + PinView handle pin display and annotations
- HotKeyManager registers the global shortcut

## Docs Index
- Development guide: `DEV_DOC.md`
- Architecture design: `ARCHITECTURE.md`
- Development plan: `PLAN.md`
