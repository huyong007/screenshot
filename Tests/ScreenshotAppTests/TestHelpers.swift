import AppKit
import XCTest

@MainActor
func makeTestWindow(size: NSSize = NSSize(width: 200, height: 200), origin: NSPoint = NSPoint(x: 200, y: 200)) -> NSWindow {
  let window = NSWindow(
    contentRect: NSRect(origin: origin, size: size),
    styleMask: [.titled, .closable],
    backing: .buffered,
    defer: false
  )
  window.makeKeyAndOrderFront(nil)
  return window
}

@MainActor
func makeMouseEvent(type: NSEvent.EventType, point: NSPoint, window: NSWindow) -> NSEvent {
  return NSEvent.mouseEvent(
    with: type,
    location: point,
    modifierFlags: [],
    timestamp: ProcessInfo.processInfo.systemUptime,
    windowNumber: window.windowNumber,
    context: nil,
    eventNumber: 0,
    clickCount: 1,
    pressure: 1
  )!
}

