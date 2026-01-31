import AppKit

final class OverlayWindowController {
  private let window: NSWindow
  private let selectionView: SelectionView

  var onSelection: ((CGRect) -> Void)?
  var onCancel: (() -> Void)?

  init(screen: NSScreen) {
    let contentRect = screen.frame
    window = NSWindow(
      contentRect: contentRect,
      styleMask: [.borderless],
      backing: .buffered,
      defer: false,
      screen: screen
    )

    window.isOpaque = false
    window.backgroundColor = .clear
    window.level = .screenSaver
    window.ignoresMouseEvents = false
    window.hasShadow = false
    window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

    selectionView = SelectionView(frame: NSRect(origin: .zero, size: contentRect.size))
    selectionView.onSelection = { [weak self] rectInScreen in
      self?.onSelection?(rectInScreen)
    }
    selectionView.onCancel = { [weak self] in
      self?.onCancel?()
    }

    window.contentView = selectionView
  }

  func show() {
    window.makeKeyAndOrderFront(nil)
    window.makeFirstResponder(selectionView)
  }

  func close() {
    window.orderOut(nil)
  }
}

