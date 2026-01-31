# Architecture Design

## Goals
- Small, native macOS screenshot utility
- Only two core capabilities: area capture + clipboard copy
- Post-capture pin window for annotation (arrow, rectangle)
- Works on Apple Silicon and Intel

## High-Level Flow
1. User triggers capture (menu bar or hotkey)
2. Overlay windows are created per screen
3. User drags to select area
4. App captures the selected rect via CoreGraphics
5. Image is copied to clipboard
6. Image is shown in a floating pin window for annotation

## Components
- AppDelegate
  - App entry point
  - Sets up menu bar, hotkey, and capture flow
  - Tracks last capture and pin window
- OverlayWindowController
  - Borderless transparent window per screen
  - Hosts SelectionView
- SelectionView
  - Handles mouse drag selection
  - Draws selection rectangle
- PinWindowController
  - Floating window showing captured image
  - Provides annotation actions
- PinView
  - Renders image and annotation layers
  - Stores annotation history for undo/clear
- HotKeyManager
  - Global hotkey registration via Carbon

## Data Flow (simplified)
- SelectionView -> AppDelegate: selected rect
- AppDelegate -> CoreGraphics: capture image
- AppDelegate -> Pasteboard: copy image
- AppDelegate -> PinWindowController -> PinView: show image & annotations

## Key Decisions
- Use AppKit for input and window control
- Use CoreGraphics for screen capture (fast, native)
- Use Carbon hotkey API for global shortcuts
- Keep annotation model minimal for simplicity

