import AppKit
import XCTest
@testable import ScreenshotApp

final class PinViewTests: XCTestCase {
  @MainActor
  func testArrowAnnotationAddsHistory() {
    let image = NSImage(size: NSSize(width: 120, height: 120))
    let view = PinView(image: image)
    let window = makeTestWindow(size: NSSize(width: 120, height: 120))
    window.contentView = view

    view.currentTool = .arrow
    view.mouseDown(with: makeMouseEvent(type: .leftMouseDown, point: NSPoint(x: 10, y: 10), window: window))
    view.mouseDragged(with: makeMouseEvent(type: .leftMouseDragged, point: NSPoint(x: 60, y: 60), window: window))
    view.mouseUp(with: makeMouseEvent(type: .leftMouseUp, point: NSPoint(x: 60, y: 60), window: window))

    XCTAssertEqual(view.arrowCount, 1)
    XCTAssertEqual(view.historyCount, 1)
  }

  @MainActor
  func testRectangleAnnotationAddsHistory() {
    let image = NSImage(size: NSSize(width: 120, height: 120))
    let view = PinView(image: image)
    let window = makeTestWindow(size: NSSize(width: 120, height: 120))
    window.contentView = view

    view.currentTool = .rectangle
    view.mouseDown(with: makeMouseEvent(type: .leftMouseDown, point: NSPoint(x: 20, y: 20), window: window))
    view.mouseDragged(with: makeMouseEvent(type: .leftMouseDragged, point: NSPoint(x: 80, y: 70), window: window))
    view.mouseUp(with: makeMouseEvent(type: .leftMouseUp, point: NSPoint(x: 80, y: 70), window: window))

    XCTAssertEqual(view.rectangleCount, 1)
    XCTAssertEqual(view.historyCount, 1)
  }

  @MainActor
  func testUndoRemovesLastAnnotation() {
    let image = NSImage(size: NSSize(width: 120, height: 120))
    let view = PinView(image: image)
    let window = makeTestWindow(size: NSSize(width: 120, height: 120))
    window.contentView = view

    view.currentTool = .arrow
    view.mouseDown(with: makeMouseEvent(type: .leftMouseDown, point: NSPoint(x: 10, y: 10), window: window))
    view.mouseDragged(with: makeMouseEvent(type: .leftMouseDragged, point: NSPoint(x: 60, y: 60), window: window))
    view.mouseUp(with: makeMouseEvent(type: .leftMouseUp, point: NSPoint(x: 60, y: 60), window: window))

    view.currentTool = .rectangle
    view.mouseDown(with: makeMouseEvent(type: .leftMouseDown, point: NSPoint(x: 20, y: 20), window: window))
    view.mouseDragged(with: makeMouseEvent(type: .leftMouseDragged, point: NSPoint(x: 80, y: 70), window: window))
    view.mouseUp(with: makeMouseEvent(type: .leftMouseUp, point: NSPoint(x: 80, y: 70), window: window))

    XCTAssertEqual(view.historyCount, 2)
    view.undoLastAnnotation()
    XCTAssertEqual(view.historyCount, 1)
    XCTAssertEqual(view.rectangleCount, 0)
    XCTAssertEqual(view.arrowCount, 1)
  }

  @MainActor
  func testClearAnnotations() {
    let image = NSImage(size: NSSize(width: 120, height: 120))
    let view = PinView(image: image)
    let window = makeTestWindow(size: NSSize(width: 120, height: 120))
    window.contentView = view

    view.currentTool = .arrow
    view.mouseDown(with: makeMouseEvent(type: .leftMouseDown, point: NSPoint(x: 10, y: 10), window: window))
    view.mouseDragged(with: makeMouseEvent(type: .leftMouseDragged, point: NSPoint(x: 60, y: 60), window: window))
    view.mouseUp(with: makeMouseEvent(type: .leftMouseUp, point: NSPoint(x: 60, y: 60), window: window))

    view.clearAnnotations()
    XCTAssertEqual(view.historyCount, 0)
    XCTAssertEqual(view.arrowCount, 0)
    XCTAssertEqual(view.rectangleCount, 0)
  }

  @MainActor
  func testCopyAnnotatedImageWritesPasteboard() {
    let image = NSImage(size: NSSize(width: 120, height: 120))
    let view = PinView(image: image)
    let window = makeTestWindow(size: NSSize(width: 120, height: 120))
    window.contentView = view

    view.currentTool = .arrow
    view.mouseDown(with: makeMouseEvent(type: .leftMouseDown, point: NSPoint(x: 10, y: 10), window: window))
    view.mouseDragged(with: makeMouseEvent(type: .leftMouseDragged, point: NSPoint(x: 60, y: 60), window: window))
    view.mouseUp(with: makeMouseEvent(type: .leftMouseUp, point: NSPoint(x: 60, y: 60), window: window))

    let pasteboard = NSPasteboard.general
    pasteboard.clearContents()

    view.copyAnnotatedImage()

    let canRead = pasteboard.canReadObject(forClasses: [NSImage.self], options: nil)
    XCTAssertTrue(canRead)
  }
}

