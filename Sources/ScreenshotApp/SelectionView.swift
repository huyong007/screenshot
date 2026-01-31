import AppKit

final class SelectionView: NSView {
  var onSelection: ((CGRect) -> Void)?
  var onCancel: (() -> Void)?

  private var startPoint: NSPoint?
  private var currentPoint: NSPoint?
  private let minSelectionSize: CGFloat = 4

  static func selectionRect(start: NSPoint, current: NSPoint) -> NSRect {
    let origin = NSPoint(x: min(start.x, current.x), y: min(start.y, current.y))
    let size = NSSize(width: abs(start.x - current.x), height: abs(start.y - current.y))
    return NSRect(origin: origin, size: size)
  }

  var minSelectionSizeForTest: CGFloat { minSelectionSize }

  override var acceptsFirstResponder: Bool { true }

  override func draw(_ dirtyRect: NSRect) {
    super.draw(dirtyRect)

    NSColor.black.withAlphaComponent(0.3).setFill()
    dirtyRect.fill(using: .sourceOver)

    guard let selectionRect = selectionRect else { return }

    NSColor.clear.setFill()
    selectionRect.fill(using: .clear)

    let borderPath = NSBezierPath(rect: selectionRect)
    NSColor.white.setStroke()
    borderPath.lineWidth = 2
    borderPath.stroke()
  }

  override func mouseDown(with event: NSEvent) {
    startPoint = convert(event.locationInWindow, from: nil)
    currentPoint = startPoint
    needsDisplay = true
  }

  override func mouseDragged(with event: NSEvent) {
    currentPoint = convert(event.locationInWindow, from: nil)
    needsDisplay = true
  }

  override func mouseUp(with event: NSEvent) {
    currentPoint = convert(event.locationInWindow, from: nil)
    defer {
      startPoint = nil
      currentPoint = nil
      needsDisplay = true
    }

    guard let rect = selectionRect, rect.width >= minSelectionSize, rect.height >= minSelectionSize else {
      onCancel?()
      return
    }

    guard let window = window else {
      onCancel?()
      return
    }

    let rectInWindow = convert(rect, to: nil)
    let rectInScreen = window.convertToScreen(rectInWindow)
    onSelection?(rectInScreen)
  }

  override func keyDown(with event: NSEvent) {
    if event.keyCode == 53 { // Esc
      onCancel?()
    } else {
      super.keyDown(with: event)
    }
  }

  private var selectionRect: NSRect? {
    guard let start = startPoint, let current = currentPoint else { return nil }
    return Self.selectionRect(start: start, current: current)
  }
}
