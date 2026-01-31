import AppKit

enum AnnotationTool {
  case none
  case arrow
  case rectangle
}

final class PinView: NSView {
  var currentTool: AnnotationTool = .arrow

  private let image: NSImage
  private var startPoint: NSPoint?
  private var currentPoint: NSPoint?

  private var arrows: [(start: NSPoint, end: NSPoint)] = []
  private var rectangles: [NSRect] = []

  private enum Annotation {
    case arrow(start: NSPoint, end: NSPoint)
    case rectangle(NSRect)
  }
  private var history: [Annotation] = []

  var arrowCount: Int { arrows.count }
  var rectangleCount: Int { rectangles.count }
  var historyCount: Int { history.count }

  init(image: NSImage) {
    self.image = image
    super.init(frame: NSRect(origin: .zero, size: image.size))
    wantsLayer = true
  }

  required init?(coder: NSCoder) {
    return nil
  }

  override func draw(_ dirtyRect: NSRect) {
    super.draw(dirtyRect)

    image.draw(in: bounds)

    NSColor.systemRed.setStroke()
    for arrow in arrows {
      drawArrow(from: arrow.start, to: arrow.end)
    }

    NSColor.systemBlue.setStroke()
    for rect in rectangles {
      let path = NSBezierPath(rect: rect)
      path.lineWidth = 2
      path.stroke()
    }

    if let preview = previewShape {
      switch currentTool {
      case .arrow:
        NSColor.systemRed.setStroke()
        drawArrow(from: preview.start, to: preview.end)
      case .rectangle:
        NSColor.systemBlue.setStroke()
        let path = NSBezierPath(rect: preview.rect)
        path.lineWidth = 2
        path.stroke()
      case .none:
        break
      }
    }
  }

  override func mouseDown(with event: NSEvent) {
    guard currentTool != .none else { return }
    startPoint = convert(event.locationInWindow, from: nil)
    currentPoint = startPoint
    needsDisplay = true
  }

  override func mouseDragged(with event: NSEvent) {
    guard currentTool != .none else { return }
    currentPoint = convert(event.locationInWindow, from: nil)
    needsDisplay = true
  }

  override func mouseUp(with event: NSEvent) {
    guard currentTool != .none else { return }
    currentPoint = convert(event.locationInWindow, from: nil)
    defer {
      startPoint = nil
      currentPoint = nil
      needsDisplay = true
    }

    guard let preview = previewShape else { return }

    switch currentTool {
    case .arrow:
      arrows.append((start: preview.start, end: preview.end))
      history.append(.arrow(start: preview.start, end: preview.end))
    case .rectangle:
      rectangles.append(preview.rect)
      history.append(.rectangle(preview.rect))
    case .none:
      break
    }
  }

  func undoLastAnnotation() {
    guard let last = history.popLast() else { return }
    switch last {
    case .arrow:
      if !arrows.isEmpty { arrows.removeLast() }
    case .rectangle:
      if !rectangles.isEmpty { rectangles.removeLast() }
    }
    needsDisplay = true
  }

  func clearAnnotations() {
    arrows.removeAll()
    rectangles.removeAll()
    history.removeAll()
    needsDisplay = true
  }

  func copyAnnotatedImage() {
    guard let rep = bitmapImageRepForCachingDisplay(in: bounds) else { return }
    cacheDisplay(in: bounds, to: rep)
    let image = NSImage(size: bounds.size)
    image.addRepresentation(rep)
    let pasteboard = NSPasteboard.general
    pasteboard.clearContents()
    pasteboard.writeObjects([image])
  }

  private var previewShape: (start: NSPoint, end: NSPoint, rect: NSRect)? {
    guard let start = startPoint, let current = currentPoint else { return nil }
    let rect = NSRect(
      x: min(start.x, current.x),
      y: min(start.y, current.y),
      width: abs(start.x - current.x),
      height: abs(start.y - current.y)
    )
    return (start: start, end: current, rect: rect)
  }

  private func drawArrow(from start: NSPoint, to end: NSPoint) {
    let path = NSBezierPath()
    path.lineWidth = 2
    path.move(to: start)
    path.line(to: end)

    let arrowLength: CGFloat = 10
    let arrowAngle: CGFloat = .pi / 6
    let dx = end.x - start.x
    let dy = end.y - start.y
    let angle = atan2(dy, dx)

    let left = NSPoint(
      x: end.x - arrowLength * cos(angle - arrowAngle),
      y: end.y - arrowLength * sin(angle - arrowAngle)
    )
    let right = NSPoint(
      x: end.x - arrowLength * cos(angle + arrowAngle),
      y: end.y - arrowLength * sin(angle + arrowAngle)
    )

    path.move(to: end)
    path.line(to: left)
    path.move(to: end)
    path.line(to: right)
    path.stroke()
  }
}
