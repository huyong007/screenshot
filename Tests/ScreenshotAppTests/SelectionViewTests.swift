import AppKit
import XCTest
@testable import ScreenshotApp

final class SelectionViewTests: XCTestCase {
  @MainActor
  func testSelectionRectHelper() {
    let rect = SelectionView.selectionRect(start: NSPoint(x: 10, y: 5), current: NSPoint(x: 30, y: 25))
    XCTAssertEqual(rect.origin.x, 10)
    XCTAssertEqual(rect.origin.y, 5)
    XCTAssertEqual(rect.size.width, 20)
    XCTAssertEqual(rect.size.height, 20)
  }

  @MainActor
  func testMouseUpTooSmallCancels() {
    let view = SelectionView(frame: NSRect(x: 0, y: 0, width: 200, height: 200))
    let window = makeTestWindow()
    window.contentView = view

    var didCancel = false
    view.onCancel = { didCancel = true }

    view.mouseDown(with: makeMouseEvent(type: .leftMouseDown, point: NSPoint(x: 10, y: 10), window: window))
    view.mouseDragged(with: makeMouseEvent(type: .leftMouseDragged, point: NSPoint(x: 12, y: 12), window: window))
    view.mouseUp(with: makeMouseEvent(type: .leftMouseUp, point: NSPoint(x: 12, y: 12), window: window))

    XCTAssertTrue(didCancel)
  }

  @MainActor
  func testMouseUpSelectionCallsOnSelection() {
    let view = SelectionView(frame: NSRect(x: 0, y: 0, width: 200, height: 200))
    let window = makeTestWindow(origin: NSPoint(x: 100, y: 100))
    window.contentView = view

    var selected: CGRect?
    view.onSelection = { rect in
      selected = rect
    }

    view.mouseDown(with: makeMouseEvent(type: .leftMouseDown, point: NSPoint(x: 10, y: 10), window: window))
    view.mouseDragged(with: makeMouseEvent(type: .leftMouseDragged, point: NSPoint(x: 50, y: 40), window: window))
    view.mouseUp(with: makeMouseEvent(type: .leftMouseUp, point: NSPoint(x: 50, y: 40), window: window))

    XCTAssertNotNil(selected)
    if let rect = selected {
      XCTAssertEqual(rect.size.width, 40, accuracy: 0.5)
      XCTAssertEqual(rect.size.height, 30, accuracy: 0.5)
      XCTAssertEqual(rect.origin.x, 110, accuracy: 1.0)
      XCTAssertEqual(rect.origin.y, 110, accuracy: 1.0)
    }
  }
}

